import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/observability/product_events.dart';

import '../../journey/presentation/journey_controller.dart';
import '../data/local_activity_repository.dart';
import '../domain/activity_session.dart';
import '../domain/game_progress.dart';

final activityRepositoryProvider = Provider<ActivityRepository>(
  (ref) => LocalActivityRepository(ref.watch(localDatabaseProvider)),
);
final activityProgressProvider =
    AsyncNotifierProvider<
      ActivityProgressController,
      Map<ActivityGame, GameProgress>
    >(ActivityProgressController.new);

class ActivityProgressController
    extends AsyncNotifier<Map<ActivityGame, GameProgress>> {
  @override
  Future<Map<ActivityGame, GameProgress>> build() =>
      ref.watch(activityRepositoryProvider).load();
  Future<void> visit(ActivityGame game, int level, int count) async {
    final repo = ref.read(activityRepositoryProvider);
    await repo.visit(game, level, count);
    final data = await repo.load();
    if (ref.mounted && identical(repo, ref.read(activityRepositoryProvider))) {
      state = AsyncData(data);
    }
  }

  Future<void> advance(
    ActivityGame game,
    int level,
    int count, {
    required bool completed,
  }) async {
    final repo = ref.read(activityRepositoryProvider);
    await repo.advance(game, level, count, completed: completed);
    final data = await repo.load();
    if (ref.mounted && identical(repo, ref.read(activityRepositoryProvider))) {
      state = AsyncData(data);
    }
  }
}

final activitySessionProvider =
    NotifierProvider<ActivitySessionController, ActivitySession?>(
      ActivitySessionController.new,
    );

class ActivitySessionController extends Notifier<ActivitySession?> {
  Future<ActivitySession>? _starting;
  bool _answering = false;
  int _epoch = 0;
  @override
  ActivitySession? build() {
    ref.watch(activityRepositoryProvider);
    _epoch++;
    _starting = null;
    return null;
  }

  Future<ActivitySession> ensure() {
    final current = state;
    if (current != null) return Future.value(current);
    return _starting ??= _start();
  }

  Future<ActivitySession> _start() async {
    final epoch = _epoch;
    try {
      final now = ref.read(clockProvider)();
      final session = ActivitySession(
        'activity-${DateTime.now().microsecondsSinceEpoch}',
        now,
      );
      await ref.read(activityRepositoryProvider).startSession(session.id, now);
      if (!ref.mounted || epoch != _epoch) {
        throw StateError('Session scope changed');
      }
      state = session;
      productTelemetry.event(ProductEvent.cravingStarted);
      return session;
    } finally {
      if (epoch == _epoch) _starting = null;
    }
  }

  bool boundary(String attempt) =>
      state!.boundary(attempt, ref.read(clockProvider)());
  void extend({bool onePhase = false}) =>
      state?.extend(ref.read(clockProvider)(), onePhase: onePhase);
  void abandon() {
    _epoch++;
    _starting = null;
    state = null;
  }

  Future<bool> answer(UrgeResult result) async {
    if (_answering || state == null) return false;
    _answering = true;
    final epoch = _epoch;
    try {
      final session = state!;
      final repo = ref.read(activityRepositoryProvider);
      if (ActivitySession.recordsCraving(result)) {
        final recorded = await ref
            .read(journeyProvider.notifier)
            .completeCraving(session.id);
        if (!recorded) return false;
      }
      if (!ref.mounted || epoch != _epoch) return false;
      await repo.saveResult(session.id, result, ref.read(clockProvider)());
      if (!ref.mounted || epoch != _epoch) return false;
      if (result == UrgeResult.passed) state = null;
      return true;
    } finally {
      _answering = false;
    }
  }
}
