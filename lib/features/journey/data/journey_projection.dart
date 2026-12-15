import 'dart:convert';
import 'dart:math';

import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import 'journey_changes.dart';

Payload changeData(QueryRow row) =>
    jsonDecode(row.read<String>('data')) as Payload;

/// Runs inside the cursor transaction, at a complete server prefix. Local
/// writes have already updated these tables, so a pure acknowledgement is free.
class JourneyProjection {
  JourneyProjection(this.db);
  final AppDatabase db;

  Future<bool> apply(int after) async {
    final foreign = await db
        .customSelect(
          'SELECT 1 FROM journey_changes WHERE revision>? AND imported=1 LIMIT 1',
          variables: [Variable(after)],
        )
        .getSingleOrNull();
    if (foreign == null) return false;
    final days = <String>{};
    var sessions = false;
    var undoSlot = false;
    final rows = await db
        .customSelect(
          'SELECT * FROM journey_changes WHERE revision>? ORDER BY revision',
          variables: [Variable(after)],
        )
        .get();
    for (final row in rows) {
      final d = changeData(row);
      final kind = row.read<String>('kind');
      final imported = row.read<int>('imported') == 1;
      if (d['day'] != null) days.add(d['day'] as String);
      if (kind == 'puff' || kind == 'undo' || kind == 'confirm') {
        undoSlot = true;
      }
      if (kind == 'puff' ||
          kind == 'undo' ||
          kind == 'goal' ||
          kind == 'boundary') {
        sessions = true;
      }
      switch (kind) {
        case 'goal':
          // Onboarding is immutable. The first accepted goal wins even if
          // this device completed a different onboarding while offline.
          if (imported) await _goal();
        case 'puff':
        case 'sample':
          if (imported && d['sample'] != 0) {
            final event = await db.customInsert(
              'INSERT INTO puff_events(recorded_at) VALUES(?)',
              variables: [Variable(d['at'] as int)],
            );
            await db.customStatement(
              'UPDATE journey_changes SET local_puff_id=? WHERE op_id=?',
              [event, row.data['op_id']],
            );
          }
        case 'undo':
          await db.customStatement(
            '''DELETE FROM puff_events WHERE id=(
            SELECT local_puff_id FROM journey_changes WHERE op_id=?)''',
            [d['ref']],
          );
        case 'receipt':
        case 'completion':
          if (imported) {
            await db.customStatement(
              'INSERT OR IGNORE INTO craving_completions(id,completed_at) VALUES(?,?)',
              [d['session'], d['at']],
            );
          }
        case 'session':
          await db.customStatement(
            '''INSERT INTO activity_sessions(id,started_at,result,answered_at)
            VALUES(COALESCE((SELECT local_key FROM journey_changes WHERE reference=? AND kind='session'
              AND local_key IS NOT NULL LIMIT 1),?),?,?,?)
            ON CONFLICT(id) DO UPDATE SET result=excluded.result,answered_at=excluded.answered_at
            WHERE excluded.result IS NOT NULL AND (activity_sessions.result IS NULL OR activity_sessions.result!='passed')''',
            [
              d['session'],
              d['session'],
              d['started'],
              d['result'] == 'open' ? null : d['result'],
              d['result'] == 'open' ? null : d['answered'],
            ],
          );
        case 'game':
          await db.customStatement(
            '''INSERT INTO activity_progress(game,current_level,unlocked_level)
            VALUES(?,?,?) ON CONFLICT(game) DO UPDATE SET current_level=CASE WHEN EXISTS (
              SELECT 1 FROM journey_changes WHERE revision IS NULL AND kind='game'
              AND json_extract(data,'\$.game')=excluded.game
            ) THEN current_level ELSE excluded.current_level END,
            unlocked_level=MAX(unlocked_level,excluded.unlocked_level)''',
            [d['game'], d['current'], d['unlocked']],
          );
          final completed = d['completed'] as int;
          if (completed > 0) {
            await db.customStatement(
              'INSERT OR IGNORE INTO activity_completed(game,level) VALUES(?,?)',
              [d['game'], completed - 1],
            );
          }
        case 'avatar':
          await db.customStatement('UPDATE app_settings SET avatar_index=?', [
            d['avatar'],
          ]);
        case 'appearance':
          await db.customStatement('UPDATE app_settings SET appearance=?', [
            d['appearance'],
          ]);
        case 'sound':
          await db.customStatement(
            'UPDATE support_preferences SET mascot_sound=?',
            [d['sound']],
          );
        case 'baseline':
        case 'boundary':
        case 'confirm':
          break;
        default:
          throw const FormatException('Unsupported journey change');
      }
    }
    if (undoSlot) {
      await db.customStatement(
        'UPDATE daily_progress SET last_puff_at=NULL WHERE last_puff_at IS NOT NULL',
      );
      await db.customStatement(
        '''UPDATE journey_sync_state SET undo_id=(
        SELECT p.op_id FROM journey_changes p WHERE p.kind='puff' AND p.revision=(
          SELECT MAX(revision) FROM journey_changes WHERE kind='puff')
        AND NOT EXISTS(SELECT 1 FROM journey_changes c WHERE c.kind='confirm'
          AND c.day=p.day AND c.revision>p.revision)
        AND NOT EXISTS(SELECT 1 FROM journey_changes u WHERE u.kind='undo' AND u.reference=p.op_id))''',
      );
      final latest = await db
          .customSelect(
            'SELECT day FROM journey_changes JOIN journey_sync_state ON undo_id=op_id',
          )
          .getSingleOrNull();
      if (latest != null) days.add(latest.read<String>('day'));
    }
    for (final day in days) {
      await _day(day);
    }
    if (sessions) await _timeline();
    return true;
  }

  Future<void> _goal() async {
    final d = changeData(
      await db
          .customSelect(
            "SELECT data FROM journey_changes WHERE kind='goal' ORDER BY revision LIMIT 1",
          )
          .getSingle(),
    );
    await db.customStatement(
      '''INSERT OR REPLACE INTO user_profile
      (id,goal_type,onboarding_completed,estimated_puffs,spend_cents,spend_period,
      quit_start,reduce_target,created_at,updated_at) VALUES('local',?,1,?,?,?,?,?,?,?)''',
      [
        d['mode'],
        d['puffs'],
        d['spend'],
        d['period'],
        d['mode'] == 'quit' ? d['start'] : null,
        d['mode'] == 'reduce' ? d['target'] : null,
        d['created'],
        d['at'],
      ],
    );
  }

  Future<void> _day(String day) async {
    final rows = await db
        .customSelect(
          '''SELECT j.*,s.undo_id FROM journey_changes j
      CROSS JOIN journey_sync_state s WHERE j.day=? ORDER BY revision''',
          variables: [Variable(day)],
        )
        .get();
    final removed = {
      for (final r in rows)
        if (r.data['kind'] == 'undo') r.data['reference'],
    };
    var puffs = 0, handled = 0, updated = 0;
    int? last, target, created;
    var recorded = false;
    for (final row in rows) {
      final d = changeData(row);
      final at = d['at'] as int;
      target ??= d['target'] as int?;
      created ??= (d['created'] as int?) ?? at;
      updated = max(updated, at);
      switch (row.data['kind']) {
        case 'baseline':
          puffs += d['puffs'] as int;
          handled += d['handled'] as int;
          recorded |= d['recorded'] == 1;
        case 'confirm':
          recorded = true;
        case 'puff':
          if (!removed.contains(row.data['op_id'])) {
            puffs++;
            if (row.data['op_id'] == row.data['undo_id']) last = at;
          }
        case 'completion':
          // Two devices can submit the same completion under different op IDs.
          final first = await db
              .customSelect(
                """SELECT op_id FROM journey_changes
            WHERE reference=? AND kind IN ('completion','receipt') ORDER BY revision LIMIT 1""",
                variables: [Variable(d['session'] as String)],
              )
              .getSingle();
          if (first.data['op_id'] == row.data['op_id']) handled++;
      }
    }
    final hasRecord = recorded || puffs > 0;
    await db.customStatement(
      '''INSERT OR REPLACE INTO daily_progress
      (date,puff_count,target,completed_goal,consumption_recorded,cravings_handled,
       last_puff_at,recorded_before_last_puff,created_at,updated_at) VALUES(?,?,?,?,?,?,?,?,?,?)''',
      [
        day,
        puffs,
        target,
        hasRecord && puffs <= target! ? 1 : 0,
        hasRecord ? 1 : 0,
        handled,
        last,
        recorded || puffs > 1 ? 1 : 0,
        created,
        updated,
      ],
    );
  }

  Future<void> _timeline() async {
    // Rebuild the ordered intervals only when a remote edit can move a
    // boundary. Equal timestamps are distinct taps; a future start is fixed.
    await db.customStatement('DELETE FROM quit_sessions');
    await db.customStatement(
      '''WITH starts(stamp) AS (
      SELECT quit_start FROM user_profile WHERE goal_type='quit'
      UNION ALL
      SELECT p.stamp FROM journey_changes p JOIN user_profile g ON p.stamp>=g.quit_start
        WHERE p.kind IN ('boundary','puff') AND NOT EXISTS(
          SELECT 1 FROM journey_changes u WHERE u.kind='undo' AND u.reference=p.op_id)
    ) INSERT INTO quit_sessions(started_at,ended_at)
      SELECT stamp,LEAD(stamp) OVER (ORDER BY stamp) FROM starts ORDER BY stamp''',
    );
  }
}
