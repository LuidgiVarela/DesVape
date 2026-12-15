import 'dart:async';

import 'package:desvape/app/app_router.dart';
import 'package:desvape/features/distractions/domain/activity_session.dart';
import 'package:desvape/features/distractions/presentation/activity_providers.dart';
import 'package:desvape/features/distractions/presentation/paths_puzzle.dart';
import 'package:desvape/features/gamification/domain/gamification.dart';
import 'package:desvape/features/gamification/presentation/recovery_rewards.dart';
import 'package:desvape/features/journey/presentation/journey_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../app_test.dart' show startApp, tapVisible, waitForControl;
import '../support/fixtures.dart';

void main() {
  test('each live attempt maps to one UUID and retains its UTC date', () async {
    var now = DateTime.utc(2026, 12, 13, 23, 59);
    final requests = <RewardRequest>[];
    final rewards = RecoveryRewards(() => now, (r) async => requests.add(r));
    for (final game in ActivityGame.values) {
      final completed = rewards.puzzle(game);
      await completed();
      await completed();
    }
    final pause = rewards.pause();
    await pause();
    now = now.add(const Duration(minutes: 1));
    await pause();
    await rewards.pause()();
    expect(requests.map((r) => r.game?.name), [
      'paths',
      'shapes',
      'garden',
      'details',
      null,
      null,
    ]);
    expect(requests.map((r) => r.requestId).toSet(), hasLength(6));
    expect(requests[4].day, '2026-12-13');
    expect(requests.last.day, '2026-12-14');
  });

  testWidgets('real solve rewards once, skip and old callbacks never reward', (
    tester,
  ) async {
    final pending = Completer<void>();
    final requests = <RewardRequest>[];
    final h = await startApp(
      tester,
      profile: reduceInput,
      rewards: RecoveryRewards(() => start, (request) {
        requests.add(request);
        return pending.future;
      }),
    );
    h.container.read(appRouterProvider).push('/vontade/caminhos');
    final cell = find.byKey(const Key('path-cell-4'));
    await waitForControl(tester, cell);
    final old = tester.widget<PathsPuzzle>(find.byType(PathsPuzzle)).onSolved;
    expect(requests, isEmpty);
    await tapVisible(tester, cell);
    await tester.pump(const Duration(milliseconds: 600));
    final next = find.byKey(const Key('nextLevel'));
    await waitForControl(tester, next);
    expect(requests.single.game, PuzzleGame.paths);
    await tapVisible(tester, next);
    old();
    await tapVisible(tester, find.byKey(const Key('gameSkip')));
    expect(requests, hasLength(1));
    expect(h.container.read(journeyProvider).requireValue.days, isEmpty);
    pending.complete();
    await tester.pump();
  });

  testWidgets(
    'generated puzzles continue past check-in without duplicate rewards',
    (tester) async {
      final requests = <RewardRequest>[];
      final h = await startApp(
        tester,
        profile: reduceInput,
        rewards: RecoveryRewards(() => start, (r) async => requests.add(r)),
      );
      await tester.runAsync(() async {
        final repo = h.container.read(activityRepositoryProvider);
        for (var i = 0; i < 12; i++) {
          await repo.advance(ActivityGame.paths, i, completed: true);
        }
      });
      h.container.invalidate(activityProgressProvider);
      h.container.read(appRouterProvider).push('/vontade/caminhos');
      final board = find.byType(PathsPuzzle);
      final next = find.byKey(const Key('nextLevel'));
      await waitForControl(tester, board);
      final puzzle = tester.widget<PathsPuzzle>(board);
      expect(puzzle.level, 12);
      expect(requests, isEmpty);
      puzzle.onSolved();
      puzzle.onSolved();
      await waitForControl(tester, next);
      await tapVisible(tester, next);
      puzzle.onSolved();
      await tapVisible(tester, find.byKey(const Key('gameSkip')));
      await waitForControl(tester, next);
      await tapVisible(tester, next);
      await waitForControl(tester, board);
      expect(tester.widget<PathsPuzzle>(board).level, 14);
      expect(requests.single.game, PuzzleGame.paths);
      final progress = h.container
          .read(activityProgressProvider)
          .requireValue[ActivityGame.paths]!;
      expect(progress.completed, contains(12));
      expect(progress.completed, isNot(contains(13)));
      expect(h.container.read(journeyProvider).requireValue.days, isEmpty);
    },
  );

  for (final result in ['light', 'medium', 'strong']) {
    testWidgets(
      'breathing rewards at 60s before answer $result even when unavailable',
      (tester) async {
        final requests = <RewardRequest>[];
        final h = await startApp(
          tester,
          profile: reduceInput,
          rewards: RecoveryRewards(() => start, (r) async {
            requests.add(r);
            throw TimeoutException('offline');
          }),
        );
        h.container.read(appRouterProvider).push('/vontade/respirar');
        await tester.pumpAndSettle();
        h.now.value = start.add(const Duration(seconds: 59));
        await tester.pump(const Duration(seconds: 1));
        expect(requests, isEmpty);
        h.now.value = start.add(const Duration(seconds: 60));
        await tester.pump(const Duration(seconds: 1));
        await tester.pumpAndSettle();
        expect(requests.single.arguments['mission'], 'pause_completed');
        expect(h.container.read(journeyProvider).requireValue.days, isEmpty);
        tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
        tester.binding.handleAppLifecycleStateChanged(
          AppLifecycleState.resumed,
        );
        // Only the explicit "passed" control affects journey accounting.
        if (result == 'light') {
          await tapVisible(tester, find.byKey(const Key('cravingPassed')));
        }
        final button = find.byKey(Key('after-$result'));
        await waitForControl(tester, button);
        await tapVisible(tester, button);
        expect(requests, hasLength(1));
        final day = h.container
            .read(journeyProvider)
            .requireValue
            .day(h.now.value);
        expect(day?.cravingsHandled ?? 0, result == 'light' ? 1 : 0);
        expect(tester.takeException(), isNull);
      },
    );
  }
}
