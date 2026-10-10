import 'package:drift/drift.dart';

/// A small, versioned SQL schema managed by Drift. No generated ORM is needed:
/// SQL stays in data repositories, typed domain models never depend on Drift.
class AppDatabase extends GeneratedDatabase {
  AppDatabase(super.executor);

  @override
  int get schemaVersion => 1;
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
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );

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
