import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../../journey/data/journey_changes.dart';
import '../domain/activity_session.dart';
import '../domain/game_progress.dart';

class LocalActivityRepository implements ActivityRepository {
  LocalActivityRepository(this.db);
  final AppDatabase db;
  @override
  Future<Map<ActivityGame, GameProgress>> load() async {
    final rows = await db.customSelect('SELECT * FROM activity_progress').get();
    final completed = await db
        .customSelect('SELECT * FROM activity_completed')
        .get();
    return {
      for (final game in ActivityGame.values)
        game: (() {
          final row = rows
              .where((r) => r.read<String>('game') == game.name)
              .firstOrNull;
          return GameProgress(
            current: row?.read<int>('current_level') ?? 0,
            unlocked: row?.read<int>('unlocked_level') ?? 0,
            started: row != null,
            completed: {
              for (final r in completed)
                if (r.read<String>('game') == game.name) r.read<int>('level'),
            },
          );
        })(),
    };
  }

  void _validate(int level, int count) {
    if (count < 1 || level < 0 || level >= count) {
      throw ArgumentError('Invalid level');
    }
  }

  @override
  Future<void> visit(ActivityGame game, int level, int count) =>
      db.transaction(() async {
        await _visit(game, level, count);
        await db.appendGame(game.name);
      });

  Future<void> _visit(ActivityGame game, int level, int count) async {
    _validate(level, count);
    final rows = await db
        .customSelect(
          'SELECT unlocked_level FROM activity_progress WHERE game = ?',
          variables: [Variable(game.name)],
        )
        .get();
    final unlocked = rows.isEmpty ? 0 : rows.first.read<int>('unlocked_level');
    if (level > unlocked) throw StateError('Level is locked');
    await db.customStatement(
      '''INSERT INTO activity_progress(game,current_level,unlocked_level) VALUES(?,?,?)
        ON CONFLICT(game) DO UPDATE SET current_level=excluded.current_level''',
      [game.name, level, unlocked],
    );
  }

  @override
  Future<void> advance(
    ActivityGame game,
    int level,
    int count, {
    required bool completed,
  }) async {
    _validate(level, count);
    await db.transaction(() async {
      await _visit(game, level, count);
      if (completed) {
        await db.customStatement(
          'INSERT OR IGNORE INTO activity_completed(game,level) VALUES(?,?)',
          [game.name, level],
        );
      }
      final next = (level + 1).clamp(0, count - 1);
      await db.customStatement(
        'UPDATE activity_progress SET current_level=?,unlocked_level=MAX(unlocked_level,?) WHERE game=?',
        [next, next, game.name],
      );
      await db.appendGame(game.name, completed: completed ? level : null);
    });
  }

  @override
  Future<void> startSession(String id, DateTime at) => db.transaction(() async {
    await db.customStatement(
      'INSERT OR IGNORE INTO activity_sessions(id,started_at) VALUES(?,?)',
      [id, at.millisecondsSinceEpoch],
    );
    await db.appendSession(id);
  });
  @override
  Future<void> saveResult(String id, UrgeResult result, DateTime at) =>
      db.transaction(() async {
        await db.customStatement(
          "UPDATE activity_sessions SET result=?,answered_at=? WHERE id=? AND (result IS NULL OR result != 'passed')",
          [result.name, at.millisecondsSinceEpoch, id],
        );
        await db.appendSession(id);
      });
}
