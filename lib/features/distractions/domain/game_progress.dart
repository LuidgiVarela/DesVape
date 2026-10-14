import 'activity_session.dart';

class GameProgress {
  const GameProgress({
    this.current = 0,
    this.unlocked = 0,
    this.completed = const {},
    this.started = false,
  });
  final int current, unlocked;
  final Set<int> completed;
  final bool started;
}

abstract interface class ActivityRepository {
  Future<Map<ActivityGame, GameProgress>> load();
  Future<void> visit(ActivityGame game, int level, int count);
  Future<void> advance(
    ActivityGame game,
    int level,
    int count, {
    required bool completed,
  });
  Future<void> startSession(String id, DateTime at);
  Future<void> saveResult(String id, UrgeResult result, DateTime at);
}
