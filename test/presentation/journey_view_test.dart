import 'package:desvape/features/journey/domain/models.dart';
import 'package:desvape/features/journey/presentation/journey_controller.dart';
import 'package:desvape/shared/widgets/journey_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fixtures.dart';

class _Journey extends JourneyController {
  _Journey(this.goal);
  final GoalType goal;

  @override
  Future<JourneySnapshot> build() async => snapshot(goal: goal);
}

void main() {
  for (final goal in [GoalType.reduce, GoalType.quit]) {
    testWidgets('journey clock updates only while visible ($goal)', (
      tester,
    ) async {
      var now = start;
      final container = ProviderContainer(
        overrides: [
          clockProvider.overrideWithValue(() => now),
          journeyProvider.overrideWith(() => _Journey(goal)),
        ],
      );
      addTearDown(container.dispose);
      await container.read(journeyProvider.future);
      final builds = <DateTime>[];
      final view = JourneyView(
        builder: (_, _, time) {
          builds.add(time);
          return const SizedBox();
        },
      );
      Future<void> show(bool visible) => tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: TickerMode(enabled: visible, child: view),
        ),
      );
      Future<void> tick(Duration elapsed) async {
        now = now.add(elapsed);
        await tester.pump(elapsed);
      }

      await show(true);
      await tick(const Duration(seconds: 1));
      expect(builds.length, goal == GoalType.quit ? 2 : 1);
      await tick(const Duration(seconds: 59));
      expect(builds.last, now);
      await show(false);
      final hidden = builds.length;
      await tick(const Duration(minutes: 1));
      expect(builds.length, hidden);
      await show(true);
      expect(builds.last, now);
      await tester.pumpWidget(const SizedBox());
    });
  }
}
