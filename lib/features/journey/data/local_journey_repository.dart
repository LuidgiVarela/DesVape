import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../domain/journey_repository.dart';
import '../domain/models.dart';
import 'row_mapping.dart';
import 'journey_changes.dart';

class LocalJourneyRepository implements JourneyRepository {
  LocalJourneyRepository(this.db);
  final AppDatabase db;

  @override
  Future<JourneySnapshot> load() => db.transaction(() async {
    final profile = await db
        .customSelect('SELECT * FROM user_profile')
        .getSingleOrNull();
    final days = await db
        .customSelect('SELECT * FROM daily_progress ORDER BY date')
        .get();
    final sessions = await db
        .customSelect('SELECT * FROM quit_sessions ORDER BY id')
        .get();
    final settings = await db
        .customSelect('SELECT * FROM app_settings WHERE id = 1')
        .getSingle();
    final events = await db
        .customSelect('SELECT recorded_at FROM puff_events ORDER BY id')
        .get();
    return JourneySnapshot(
      profile: profile == null ? null : profileFromRow(profile),
      days: days.map(dayFromRow).toList(),
      sessions: sessions.map(sessionFromRow).toList(),
      puffTimes: events
          .map((row) => instant(row.read<int>('recorded_at')))
          .toList(),
      settings: AppSettings(
        notificationsEnabled: settings.read<int>('notifications_enabled') == 1,
        locale: settings.read<String>('locale'),
        displayName: settings.read<String>('display_name'),
        avatarIndex: settings.read<int>('avatar_index'),
        appearance: AppAppearance.values.byName(
          settings.read<String>('appearance'),
        ),
      ),
    );
  });

  @override
  Future<void> savePersonalDetails(
    String name,
    int avatarIndex,
  ) => db.transaction(() async {
    final clean = AppSettings.validatePersonalDetails(name, avatarIndex);
    await db.customStatement(
      'UPDATE app_settings SET display_name = ?, avatar_index = ? WHERE id = 1',
      [clean, avatarIndex],
    );
    await db.appendJourney('avatar', {'avatar': avatarIndex});
  });

  @override
  Future<void> saveAppearance(AppAppearance appearance) =>
      db.transaction(() async {
        await db.customStatement(
          'UPDATE app_settings SET appearance = ? WHERE id = 1',
          [appearance.name],
        );
        await db.appendJourney('appearance', {'appearance': appearance.name});
      });

  @override
  Future<void> completeOnboarding(OnboardingInput input, DateTime now) =>
      db.transaction(() async {
        input.validate(now);
        if (await db
                .customSelect('SELECT id FROM user_profile')
                .getSingleOrNull() !=
            null) {
          return;
        }
        final stamp = now.microsecondsSinceEpoch;
        final start = (input.quitDate ?? now).microsecondsSinceEpoch;
        await db.customStatement(
          '''INSERT INTO user_profile
      (id, goal_type, onboarding_completed, estimated_puffs, spend_cents, spend_period,
       quit_start, reduce_target, created_at, updated_at) VALUES ('local',?,1,?,?,?,?,?,?,?)''',
          [
            input.goal.name,
            input.puffs,
            input.spendCents,
            input.period.name,
            input.goal == GoalType.quit ? start : null,
            input.goal == GoalType.reduce ? input.reduceTarget : null,
            stamp,
            stamp,
          ],
        );
        await db.appendGoal();
        if (input.goal == GoalType.quit) {
          await db.customStatement(
            'INSERT INTO quit_sessions (started_at) VALUES (?)',
            [start],
          );
        }
      });

  Future<UserProfile> _profile() async => profileFromRow(
    await db
        .customSelect(
          'SELECT * FROM user_profile WHERE onboarding_completed = 1',
        )
        .getSingle(),
  );

  Future<void> _ensureDay(DateTime now, UserProfile profile) =>
      db.customStatement(
        'INSERT OR IGNORE INTO daily_progress (date, target, created_at, updated_at) VALUES (?,?,?,?)',
        [
          dayKey(now),
          profile.reduceTargetPerDay ?? 0,
          now.microsecondsSinceEpoch,
          now.microsecondsSinceEpoch,
        ],
      );

  @override
  Future<void> recordPuff(DateTime now) => db.transaction(() async {
    final profile = await _profile();
    await _ensureDay(now, profile);
    final stamp = now.microsecondsSinceEpoch;
    // A single persistent undo slot, always referring to the most recent tap.
    final event = await db.customInsert(
      'INSERT INTO puff_events (recorded_at) VALUES (?)',
      variables: [Variable(stamp)],
    );
    await db.appendJourney('puff', {
      'day': dayKey(now),
      'target': profile.reduceTargetPerDay ?? 0,
      'at': stamp,
      'sample': 1,
    }, puffId: event);
    await db.customStatement('UPDATE daily_progress SET last_puff_at = NULL');
    await db.customStatement(
      '''UPDATE daily_progress SET
      recorded_before_last_puff = consumption_recorded,
      puff_count = puff_count + 1, consumption_recorded = 1,
      completed_goal = (puff_count + 1 <= target),
      last_puff_at = ?, updated_at = ? WHERE date = ?''',
      [stamp, stamp, dayKey(now)],
    );
    if (profile.goalType == GoalType.quit) {
      final active = sessionFromRow(
        await db
            .customSelect('SELECT * FROM quit_sessions WHERE ended_at IS NULL')
            .getSingle(),
      );
      // A pre-start registration must not move a future commitment to today.
      if (!now.isBefore(active.startedAt)) {
        await db.customStatement(
          'UPDATE quit_sessions SET ended_at = ? WHERE id = ?',
          [stamp, active.id],
        );
        await db.customStatement(
          'INSERT INTO quit_sessions (started_at) VALUES (?)',
          [stamp],
        );
      }
    }
  });

  @override
  Future<void> undoLastPuff(DateTime now) => db.transaction(() async {
    final row = await db
        .customSelect(
          'SELECT * FROM daily_progress WHERE last_puff_at IS NOT NULL ORDER BY last_puff_at DESC LIMIT 1',
        )
        .getSingleOrNull();
    if (row == null) return;
    final day = dayFromRow(row);
    final stamp = day.lastPuffAt!.microsecondsSinceEpoch;
    // Match only the single undoable event, including equal-clock rapid taps.
    // Old v4 undo slots have no event; deleting zero rows is intentional.
    final op = await db.customSelect(
      '''SELECT op_id,local_puff_id FROM journey_changes
      JOIN journey_sync_state ON undo_id=op_id''',
    ).getSingleOrNull();
    if (op != null) {
      await db.appendJourney('undo', {
        'ref': op.data['op_id'],
        'day': day.date,
        'at': now.microsecondsSinceEpoch,
      });
      await db.customStatement('DELETE FROM puff_events WHERE id=?', [
        op.data['local_puff_id'],
      ]);
    } else {
      await db.customStatement(
        '''DELETE FROM puff_events WHERE id =
        (SELECT id FROM puff_events WHERE recorded_at = ? ORDER BY id DESC LIMIT 1)''',
        [stamp],
      );
    }
    await db.customStatement(
      '''UPDATE daily_progress SET puff_count = MAX(0, puff_count - 1),
      consumption_recorded = recorded_before_last_puff,
      completed_goal = (recorded_before_last_puff = 1 AND MAX(0, puff_count - 1) <= target),
      last_puff_at = NULL, updated_at = ? WHERE date = ?''',
      [now.microsecondsSinceEpoch, day.date],
    );
    final restarted = await db
        .customSelect(
          'SELECT id FROM quit_sessions WHERE started_at = ? AND ended_at IS NULL',
          variables: [Variable<int>(stamp)],
        )
        .getSingleOrNull();
    final previous = await db
        .customSelect(
          'SELECT id FROM quit_sessions WHERE ended_at = ? ORDER BY id DESC LIMIT 1',
          variables: [Variable<int>(stamp)],
        )
        .getSingleOrNull();
    if (restarted != null && previous != null) {
      await db.customStatement('DELETE FROM quit_sessions WHERE id = ?', [
        restarted.read<int>('id'),
      ]);
      await db.customStatement(
        'UPDATE quit_sessions SET ended_at = NULL WHERE id = ?',
        [previous.read<int>('id')],
      );
    }
  });

  @override
  Future<void> confirmToday(DateTime now) => db.transaction(() async {
    final profile = await _profile();
    await _ensureDay(now, profile);
    await db.appendJourney('confirm', {
      'day': dayKey(now),
      'target': profile.reduceTargetPerDay ?? 0,
      'at': now.microsecondsSinceEpoch,
    });
    await db.customStatement(
      '''UPDATE daily_progress SET consumption_recorded = 1,
      completed_goal = (puff_count <= target), last_puff_at = NULL,
      updated_at = ? WHERE date = ?''',
      [now.microsecondsSinceEpoch, dayKey(now)],
    );
  });

  @override
  Future<void> completeCraving(DateTime now, String completionId) =>
      db.transaction(() async {
        final profile = await _profile();
        if (completionId.isEmpty) throw ArgumentError('Empty completion id');
        final existing = await db
            .customSelect(
              'SELECT id FROM craving_completions WHERE id IN (?,?) LIMIT 1',
              variables: [
                Variable(completionId),
                Variable(opaqueId(completionId)),
              ],
            )
            .getSingleOrNull();
        if (existing != null) return;
        await _ensureDay(now, profile);
        await db.appendJourney('completion', {
          'day': dayKey(now),
          'target': profile.reduceTargetPerDay ?? 0,
          'at': now.microsecondsSinceEpoch,
          'session': opaqueId(completionId),
        }, localKey: completionId);
        await db.customStatement(
          'INSERT INTO craving_completions (id, completed_at) VALUES (?,?)',
          [completionId, now.microsecondsSinceEpoch],
        );
        await db.customStatement(
          'UPDATE craving_context SET handled=1 WHERE id=?',
          [completionId],
        );
        await db.customStatement(
          'UPDATE daily_progress SET cravings_handled = cravings_handled + 1, updated_at = ? WHERE date = ?',
          [now.microsecondsSinceEpoch, dayKey(now)],
        );
      });
}
