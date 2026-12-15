import 'package:drift/drift.dart';

/// A small, versioned SQL schema managed by Drift. No generated ORM is needed:
/// SQL stays in data repositories, typed domain models never depend on Drift.
class AppDatabase extends GeneratedDatabase {
  AppDatabase(super.executor);

  /// Terminal for this open connection after confirmed remote account deletion.
  /// Prevents late profile downloads from restoring erased cached content.
  bool accountErased = false;

  @override
  int get schemaVersion => 11;
  @override
  Iterable<TableInfo<Table, Object?>> get allTables => const [];
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => const [];

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      for (final statement in schema) {
        await customStatement(statement);
      }
      await _addPersonalSettings();
      await _addAccountProfile();
      await _addActivities();
      await _addPuffEvents();
      await _addSupportPreferences();
      await _addNotificationPreferences();
      await _addQuickContext();
      await _addGamification();
      await _addJourneySync();
      await _addOnboardingDraft();
    },
    onUpgrade: (m, from, to) async {
      if (from < 2) await _addPersonalSettings();
      if (from < 3) await _addAccountProfile();
      if (from < 4) await _addActivities();
      if (from < 5) await _addPuffEvents();
      if (from < 6) await _addSupportPreferences();
      if (from < 7) await _addNotificationPreferences();
      if (from < 8) await _addQuickContext();
      if (from < 9) await _addGamification();
      if (from < 10) await _addJourneySync();
      if (from < 11) await _addOnboardingDraft();
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );

  Future<void> _addOnboardingDraft() async {
    await customStatement('''CREATE TABLE IF NOT EXISTS onboarding_draft (
      id INTEGER PRIMARY KEY CHECK(id=1), answers TEXT NOT NULL
    )''');
    // Both local completion and restoration insert the profile in a transaction.
    await customStatement('''CREATE TRIGGER IF NOT EXISTS finish_onboarding
      AFTER INSERT ON user_profile WHEN NEW.onboarding_completed = 1
      BEGIN DELETE FROM onboarding_draft; END''');
  }

  Future<void> _addJourneySync() async {
    await customStatement('''CREATE TABLE IF NOT EXISTS journey_sync_state (
      id INTEGER PRIMARY KEY CHECK(id=1), owner TEXT NOT NULL,
      enabled INTEGER NOT NULL CHECK(enabled IN (0,1)),
      cursor INTEGER NOT NULL DEFAULT 0, applied INTEGER NOT NULL DEFAULT 0,
      undo_id TEXT
    )''');
    await customStatement('''CREATE TABLE IF NOT EXISTS journey_changes (
      seq INTEGER PRIMARY KEY AUTOINCREMENT, op_id TEXT UNIQUE NOT NULL,
      revision INTEGER UNIQUE, kind TEXT NOT NULL, data TEXT NOT NULL,
      day TEXT, stamp INTEGER, local_puff_id INTEGER, local_key TEXT,
      imported INTEGER NOT NULL DEFAULT 0, reference TEXT
    )''');
    await customStatement(
      'CREATE INDEX IF NOT EXISTS journey_day ON journey_changes(day,revision)',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS journey_kind ON journey_changes(kind,stamp)',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS journey_reference ON journey_changes(reference,kind)',
    );
  }

  Future<void> _addGamification() async {
    await customStatement('''CREATE TABLE IF NOT EXISTS gamification_cache (
      owner TEXT PRIMARY KEY NOT NULL,
      snapshot TEXT,
      min_revision INTEGER NOT NULL DEFAULT 0 CHECK(min_revision >= 0)
    )''');
    await customStatement('''CREATE TABLE IF NOT EXISTS pending_rewards (
      owner TEXT NOT NULL,
      request_id TEXT NOT NULL,
      arguments TEXT NOT NULL,
      PRIMARY KEY(owner, request_id)
    )''');
  }

  Future<void> _addQuickContext() async {
    await customStatement('ALTER TABLE puff_events ADD COLUMN trigger TEXT');
    await customStatement('ALTER TABLE puff_events ADD COLUMN context TEXT');
    await customStatement('''CREATE TABLE craving_context (
      id TEXT PRIMARY KEY,
      started_at INTEGER NOT NULL,
      intensity_before INTEGER CHECK(intensity_before BETWEEN 1 AND 3),
      intensity_after INTEGER CHECK(intensity_after BETWEEN 1 AND 3),
      activities TEXT NOT NULL DEFAULT '[]',
      finished_at INTEGER,
      handled INTEGER NOT NULL DEFAULT 0 CHECK(handled IN (0,1))
    )''');
  }

  Future<void> _addNotificationPreferences() => customStatement(
    'ALTER TABLE support_preferences ADD COLUMN notification_frequency INTEGER NOT NULL DEFAULT 0 CHECK(notification_frequency BETWEEN 0 AND 3)',
  );

  Future<void> _addPuffEvents() => customStatement('''CREATE TABLE puff_events (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    recorded_at INTEGER NOT NULL
  )''');

  Future<void> _addSupportPreferences() async {
    await customStatement('''CREATE TABLE support_preferences (
      id INTEGER PRIMARY KEY CHECK(id = 1),
      reasons TEXT NOT NULL DEFAULT '[]',
      mascot_sound INTEGER NOT NULL DEFAULT 1 CHECK(mascot_sound IN (0,1))
    )''');
    await customStatement('INSERT INTO support_preferences (id) VALUES (1)');
  }

  Future<void> _addActivities() async {
    await customStatement('''CREATE TABLE activity_progress (
      game TEXT PRIMARY KEY,
      current_level INTEGER NOT NULL DEFAULT 0 CHECK(current_level >= 0),
      unlocked_level INTEGER NOT NULL DEFAULT 0 CHECK(unlocked_level >= 0)
    )''');
    await customStatement('''CREATE TABLE activity_completed (
      game TEXT NOT NULL, level INTEGER NOT NULL CHECK(level >= 0),
      PRIMARY KEY(game, level)
    )''');
    await customStatement('''CREATE TABLE activity_sessions (
      id TEXT PRIMARY KEY, started_at INTEGER NOT NULL,
      result TEXT CHECK(result IN ('passed','reduced','strong')), answered_at INTEGER
    )''');
  }

  Future<void> _addAccountProfile() =>
      customStatement('''CREATE TABLE account_profile_cache (
    id INTEGER PRIMARY KEY CHECK(id = 1),
    display_name TEXT NOT NULL DEFAULT '',
    avatar_path TEXT,
    photo BLOB,
    pending_name INTEGER NOT NULL DEFAULT 0 CHECK(pending_name IN (0,1))
  )''');

  Future<void> _addPersonalSettings() async {
    await customStatement(
      "ALTER TABLE app_settings ADD COLUMN display_name TEXT NOT NULL DEFAULT ''",
    );
    await customStatement(
      'ALTER TABLE app_settings ADD COLUMN avatar_index INTEGER NOT NULL DEFAULT 0 CHECK(avatar_index BETWEEN 0 AND 3)',
    );
    await customStatement(
      "ALTER TABLE app_settings ADD COLUMN appearance TEXT NOT NULL DEFAULT 'system' CHECK(appearance IN ('system','light','dark'))",
    );
  }

  static const schema = [
    '''CREATE TABLE user_profile (
      id TEXT PRIMARY KEY CHECK (id = 'local'),
      goal_type TEXT NOT NULL CHECK(goal_type IN ('quit','reduce')),
      onboarding_completed INTEGER NOT NULL CHECK(onboarding_completed IN (0,1)),
      estimated_puffs INTEGER NOT NULL CHECK(estimated_puffs > 0),
      spend_cents INTEGER NOT NULL CHECK(spend_cents >= 0),
      spend_period TEXT NOT NULL CHECK(spend_period IN ('weekly','fortnightly','monthly')),
      quit_start INTEGER, reduce_target INTEGER,
      created_at INTEGER NOT NULL, updated_at INTEGER NOT NULL,
      CHECK((goal_type = 'quit' AND quit_start IS NOT NULL AND reduce_target IS NULL)
        OR (goal_type = 'reduce' AND quit_start IS NULL AND reduce_target > 0 AND reduce_target <= estimated_puffs))
    )''',
    '''CREATE TABLE daily_progress (
      date TEXT PRIMARY KEY,
      puff_count INTEGER NOT NULL DEFAULT 0 CHECK(puff_count >= 0),
      target INTEGER NOT NULL CHECK(target >= 0),
      completed_goal INTEGER NOT NULL DEFAULT 0 CHECK(completed_goal IN (0,1)),
      consumption_recorded INTEGER NOT NULL DEFAULT 0 CHECK(consumption_recorded IN (0,1)),
      cravings_handled INTEGER NOT NULL DEFAULT 0 CHECK(cravings_handled >= 0),
      last_puff_at INTEGER, recorded_before_last_puff INTEGER NOT NULL DEFAULT 0,
      created_at INTEGER NOT NULL, updated_at INTEGER NOT NULL
    )''',
    '''CREATE TABLE quit_sessions (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      started_at INTEGER NOT NULL, ended_at INTEGER,
      CHECK(ended_at IS NULL OR ended_at >= started_at)
    )''',
    'CREATE UNIQUE INDEX single_active_session ON quit_sessions ((1)) WHERE ended_at IS NULL',
    '''CREATE TABLE app_settings (
      id INTEGER PRIMARY KEY CHECK(id = 1),
      notifications_enabled INTEGER NOT NULL DEFAULT 0 CHECK(notifications_enabled IN (0,1)),
      locale TEXT NOT NULL DEFAULT 'pt_BR'
    )''',
    'INSERT INTO app_settings (id) VALUES (1)',
    // An idempotency receipt prevents a repeated completion from counting twice.
    '''CREATE TABLE craving_completions (
      id TEXT PRIMARY KEY, completed_at INTEGER NOT NULL
    )''',
  ];
}
