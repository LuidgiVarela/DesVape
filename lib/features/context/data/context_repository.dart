import 'dart:convert';

import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../domain/quick_context.dart';

class ContextRepository {
  const ContextRepository(this.db);
  final AppDatabase db;
  Future<void> start(String id, DateTime now, UrgeIntensity? before) =>
      db.customStatement(
        'INSERT OR IGNORE INTO craving_context (id,started_at,intensity_before) VALUES (?,?,?)',
        [
          id,
          now.microsecondsSinceEpoch,
          before == null ? null : before.index + 1,
        ],
      );
  Future<CravingContext?> find(String id) async {
    final row = await db
        .customSelect(
          'SELECT * FROM craving_context WHERE id=?',
          variables: [Variable(id)],
        )
        .getSingleOrNull();
    return row == null ? null : _read(row);
  }

  Future<void> activity(String id, String activity, DateTime now) =>
      db.transaction(() async {
        await start(id, now, null);
        final record = (await find(id))!;
        final activities = {...record.activities, activity}.toList();
        await db.customStatement(
          'UPDATE craving_context SET activities=? WHERE id=? AND finished_at IS NULL',
          [jsonEncode(activities), id],
        );
      });
  Future<void> finish(String id, DateTime now, UrgeIntensity? after) =>
      db.customStatement(
        'UPDATE craving_context SET intensity_after=?,finished_at=? WHERE id=? AND finished_at IS NULL',
        [
          after == null ? null : after.index + 1,
          now.microsecondsSinceEpoch,
          id,
        ],
      );
  Future<int?> latestPuffId() async =>
      (await db
              .customSelect(
                'SELECT id FROM puff_events ORDER BY id DESC LIMIT 1',
              )
              .getSingleOrNull())
          ?.read<int>('id');
  Future<void> trigger(int puffId, PuffTrigger? trigger) => db.customStatement(
    'UPDATE puff_events SET trigger=? WHERE id=?',
    [trigger?.name, puffId],
  );
  Future<ContextData> load() async {
    final puffs = await db
        .customSelect(
          'SELECT recorded_at,trigger FROM puff_events WHERE trigger IS NOT NULL',
        )
        .get();
    final pauses = await db.customSelect('SELECT * FROM craving_context').get();
    return ContextData([
      for (final row in puffs)
        if (PuffTrigger.values.any(
          (t) => t.name == row.read<String>('trigger'),
        ))
          TriggerRecord(
            DateTime.fromMicrosecondsSinceEpoch(row.read<int>('recorded_at')),
            PuffTrigger.values.byName(row.read<String>('trigger')),
          ),
    ], pauses.map(_read).toList());
  }

  CravingContext _read(QueryRow row) => CravingContext(
    id: row.read<String>('id'),
    startedAt: DateTime.fromMicrosecondsSinceEpoch(row.read<int>('started_at')),
    before: row.readNullable<int>('intensity_before') == null
        ? null
        : UrgeIntensity.values[row.read<int>('intensity_before') - 1],
    after: row.readNullable<int>('intensity_after') == null
        ? null
        : UrgeIntensity.values[row.read<int>('intensity_after') - 1],
    finishedAt: row.readNullable<int>('finished_at') == null
        ? null
        : DateTime.fromMicrosecondsSinceEpoch(row.read<int>('finished_at')),
    handled: row.read<int>('handled') == 1,
    activities: (jsonDecode(row.read<String>('activities')) as List)
        .cast<String>(),
  );
}
