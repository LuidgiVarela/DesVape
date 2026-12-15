import '../../../core/database/app_database.dart';

Future<void> eraseLocalAccount(AppDatabase db) async {
  await db.customStatement('PRAGMA secure_delete = ON');
  db.accountErased = true;
  await db.transaction(() async {
    // Explicit allowlist: only the database of the authenticated account.
    for (final table in const [
      'onboarding_draft',
      'journey_changes',
      'journey_sync_state',
      'pending_rewards',
      'gamification_cache',
      'craving_context',
      'craving_completions',
      'puff_events',
      'activity_completed',
      'activity_sessions',
      'activity_progress',
      'daily_progress',
      'quit_sessions',
      'account_profile_cache',
      'user_profile',
      'support_preferences',
      'app_settings',
    ]) {
      await db.customStatement('DELETE FROM $table');
    }
    await db.customStatement('INSERT INTO app_settings (id) VALUES (1)');
    await db.customStatement('INSERT INTO support_preferences (id) VALUES (1)');
  });
  await db.customStatement('PRAGMA wal_checkpoint(TRUNCATE)');
}
