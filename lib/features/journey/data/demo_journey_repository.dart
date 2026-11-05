import '../domain/models.dart';
import 'local_journey_repository.dart';

/// Ephemeral screenshot fixtures. Only wired into the debug guest database.
class DemoJourneyRepository extends LocalJourneyRepository {
  DemoJourneyRepository(super.db);
  Future<void>? _seed;

  @override
  Future<JourneySnapshot> load() async {
    await (_seed ??= _populate(DateTime.now()));
    return super.load();
  }

  Future<void> _populate(DateTime now) => db.transaction(() async {
    final began = DateTime(now.year, now.month, now.day - 28, 8);
    final lastUse = DateTime(now.year, now.month, now.day - 3, 21, 45);
    int stamp(DateTime date) => date.microsecondsSinceEpoch;
    await db.customStatement(
      '''INSERT INTO user_profile
      (id, goal_type, onboarding_completed, estimated_puffs, spend_cents,
       spend_period, quit_start, reduce_target, created_at, updated_at)
      VALUES ('local','quit',1,120,9000,'monthly',?,NULL,?,?)''',
      [stamp(began), stamp(began), stamp(now)],
    );
    await db.customStatement(
      'INSERT INTO quit_sessions (started_at) VALUES (?)',
      [stamp(lastUse)],
    );
    for (var ago = 27; ago >= 0; ago--) {
      final date = DateTime(now.year, now.month, now.day - ago);
      final count = ago < 3
          ? 0
          : ago < 7
          ? [0, 0, 0, 4, 8, 15, 24][ago]
          : 24 + (ago - 6) * 3;
      final cravings = ago < 7 ? 3 : ago % 3 + 1;
      await db.customStatement(
        '''INSERT INTO daily_progress
        (date,puff_count,target,completed_goal,consumption_recorded,
         cravings_handled,created_at,updated_at)
        VALUES (?,?,0,?,1,?,?,?)''',
        [
          dayKey(date),
          count,
          count == 0 ? 1 : 0,
          cravings,
          stamp(date),
          stamp(date),
        ],
      );
      for (var p = 0; p < count; p++) {
        final hour = [2, 9, 15, 19, 20, 21][p % 6];
        final at = ago == 3 && p == count - 1
            ? lastUse
            : DateTime(date.year, date.month, date.day, hour, p % 45);
        await db.customStatement(
          'INSERT INTO puff_events (recorded_at) VALUES (?)',
          [stamp(at)],
        );
      }
      for (var c = 0; c < cravings; c++) {
        final at = ago == 0
            ? now.subtract(Duration(minutes: 30 + c * 20))
            : date.add(Duration(hours: 10 + c));
        await db.customStatement(
          'INSERT INTO craving_completions (id,completed_at) VALUES (?,?)',
          ['demo-$ago-$c', stamp(at)],
        );
      }
    }
    await db.customStatement(
      "UPDATE app_settings SET display_name = 'Alex' WHERE id = 1",
    );
    await db.customStatement(
      "INSERT OR IGNORE INTO account_profile_cache (id,display_name) VALUES (1,'Alex')",
    );
    await db.customStatement(
      "UPDATE account_profile_cache SET display_name = 'Alex' WHERE id = 1",
    );
    await db.customStatement(
      'UPDATE support_preferences SET reasons = ? WHERE id = 1',
      [
        '["Ter mais liberdade no meu dia","Estar presente nos momentos que importam","Dar espaço a novos hábitos"]',
      ],
    );
  });
}
