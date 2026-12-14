import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../../core/database/app_database.dart';

typedef Payload = Map<String, dynamic>;

String opaqueId(String id) =>
    const Uuid().v5('b7750cb1-ad86-4e31-91c8-0272c1cd6031', id);

/// Always called inside the same transaction as the domain write. A paused
/// account retains its outbox. No journal is created before the first opt-in.
extension JourneyChanges on AppDatabase {
  Future<void> appendJourney(
    String kind,
    Payload data, {
    int? puffId,
    String? localKey,
  }) async {
    if (schemaVersion < 10) return;
    if (accountErased) throw StateError('Account erased');
    final id = const Uuid().v4();
    final inserted = await customUpdate(
      '''INSERT INTO journey_changes
      (op_id,kind,data,day,stamp,local_puff_id,local_key,reference)
      SELECT ?,?,?,?,?,?,?,? WHERE EXISTS(SELECT 1 FROM journey_sync_state)''',
      variables: [
        Variable(id),
        Variable(kind),
        Variable(jsonEncode(data)),
        Variable<String>(data['day'] as String?),
        Variable<int>(data['at'] as int?),
        Variable<int>(puffId),
        Variable<String>(localKey),
        Variable<String>((data['ref'] ?? data['session']) as String?),
      ],
    );
    if (inserted == 0) return;
    if (kind == 'puff' || kind == 'undo') {
      await customStatement('UPDATE journey_sync_state SET undo_id=?', [
        kind == 'puff' ? id : null,
      ]);
    } else if (kind == 'confirm') {
      await customStatement(
        '''UPDATE journey_sync_state SET undo_id=NULL
        WHERE undo_id IN (SELECT op_id FROM journey_changes WHERE day=?)''',
        [data['day']],
      );
    }
    notifyUpdates({const TableUpdate('journey_changes')});
  }

  Future<void> appendGoal() async {
    final row = await customSelect(
      'SELECT * FROM user_profile WHERE onboarding_completed=1',
    ).getSingleOrNull();
    if (row == null) return;
    final p = row.data;
    await appendJourney('goal', {
      'mode': p['goal_type'],
      'puffs': p['estimated_puffs'],
      'spend': p['spend_cents'],
      'period': p['spend_period'],
      'start': p['quit_start'] ?? 0,
      'target': p['reduce_target'] ?? 0,
      'created': p['created_at'],
      'at': p['updated_at'],
    });
  }

  Future<void> appendGame(String game, {int? completed}) async {
    final p = (await customSelect(
      'SELECT * FROM activity_progress WHERE game=?',
      variables: [Variable(game)],
    ).getSingle()).data;
    await appendJourney('game', {
      'game': game,
      'current': p['current_level'],
      'unlocked': p['unlocked_level'],
      'completed': (completed ?? -1) + 1,
    });
  }

  Future<void> appendSession(String key) async {
    final row = await customSelect(
      'SELECT * FROM activity_sessions WHERE id=?',
      variables: [Variable(key)],
    ).getSingleOrNull();
    if (row == null) return;
    final p = row.data;
    await appendJourney('session', {
      'session': opaqueId(key),
      'started': p['started_at'],
      'result': p['result'] ?? 'open',
      'answered': p['answered_at'] ?? 0,
    }, localKey: key);
  }

  Future<void> seedJourney() async {
    await appendGoal();
    // Old counters predate event timestamps. Preserve aggregates and the one
    // reversible tap separately, without fabricating samples for the charts.
    int? linked;
    int? restart;
    for (final row in await customSelect(
      'SELECT * FROM daily_progress ORDER BY date',
    ).get()) {
      final p = row.data;
      final undo = row.readNullable<int>('last_puff_at');
      await appendJourney('baseline', {
        'day': p['date'],
        'target': p['target'],
        'handled': p['cravings_handled'],
        'puffs': row.read<int>('puff_count') - (undo == null ? 0 : 1),
        'recorded': undo == null
            ? p['consumption_recorded']
            : p['recorded_before_last_puff'],
        'created': p['created_at'],
        'at': p['updated_at'],
      });
      if (undo != null) {
        linked = (await customSelect(
          'SELECT MAX(id) AS id FROM puff_events WHERE recorded_at=?',
          variables: [Variable(undo)],
        ).getSingle()).readNullable<int>('id');
        restart = undo;
        await appendJourney('puff', {
          'day': p['date'],
          'target': p['target'],
          'at': undo,
          'sample': linked == null ? 0 : 1,
        }, puffId: linked);
      }
    }
    for (final row in await customSelect(
      'SELECT * FROM puff_events ORDER BY id',
    ).get()) {
      final id = row.read<int>('id');
      if (id != linked) {
        await appendJourney('sample', {
          'at': row.data['recorded_at'],
        }, puffId: id);
      }
    }
    for (final row in await customSelect(
      'SELECT ended_at FROM quit_sessions WHERE ended_at IS NOT NULL',
    ).get()) {
      final at = row.read<int>('ended_at');
      if (at == restart) {
        restart = null;
      } else {
        await appendJourney('boundary', {'at': at});
      }
    }
    for (final row in await customSelect(
      'SELECT * FROM craving_completions',
    ).get()) {
      final id = row.read<String>('id');
      await appendJourney('receipt', {
        'session': opaqueId(id),
        'at': row.data['completed_at'],
      }, localKey: id);
    }
    for (final row in await customSelect(
      'SELECT id FROM activity_sessions',
    ).get()) {
      await appendSession(row.read<String>('id'));
    }
    for (final row in await customSelect(
      '''SELECT p.game, c.level FROM activity_progress p
        LEFT JOIN activity_completed c ON p.game=c.game''',
    ).get()) {
      await appendGame(
        row.read<String>('game'),
        completed: row.readNullable<int>('level'),
      );
    }
    final settings = (await customSelect(
      'SELECT * FROM app_settings',
    ).getSingle()).data;
    if (settings['avatar_index'] != 0) {
      await appendJourney('avatar', {'avatar': settings['avatar_index']});
    }
    if (settings['appearance'] != 'system') {
      await appendJourney('appearance', {'appearance': settings['appearance']});
    }
    if ((await customSelect(
          'SELECT mascot_sound FROM support_preferences',
        ).getSingle()).data['mascot_sound'] ==
        0) {
      await appendJourney('sound', {'sound': 0});
    }
  }
}
