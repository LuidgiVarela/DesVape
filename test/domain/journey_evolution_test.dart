import 'package:desvape/features/progress/domain/journey_evolution.dart';
import 'package:desvape/features/journey/domain/models.dart';
import 'package:test/test.dart';

import '../support/fixtures.dart';

void main() {
  final now = DateTime(2026, 10, 18, 12);
  List<DailyProgress> days(int puffs) => [
    for (var i = 11; i <= 17; i++)
      progressDay(DateTime(2026, 10, i), puffs: puffs),
  ];
  test('missing and partial days never imply progress', () {
    expect(JourneyEvolution.calculate(snapshot(), now).ready, isFalse);
    final result = JourneyEvolution.calculate(
      snapshot(
        days: [
          progressDay(DateTime(2026, 10, 17)),
          progressDay(DateTime(2026, 10, 18)),
          progressDay(DateTime(2026, 10, 16), recorded: false),
        ],
      ),
      now,
    );
    expect(result.observedDays, 1);
    expect(result.ready, isFalse);
  });
  test(
    'baseline, intermediate reduction and daily goal define bounded stages',
    () {
      final baseline = JourneyEvolution.calculate(
        snapshot(days: days(200)),
        now,
      );
      final improving = JourneyEvolution.calculate(
        snapshot(days: days(180)),
        now,
      );
      final target = JourneyEvolution.calculate(snapshot(days: days(160)), now);
      expect(baseline.value, 0);
      expect(improving.value, closeTo(.35, .0001));
      expect(target.value, 1);
      expect(target.stage, 3);
      expect(
        JourneyEvolution.calculate(snapshot(days: days(500)), now).value,
        0,
      );
    },
  );
  test('one puff today cannot move the completed-day indicator', () {
    final base = days(160);
    expect(
      JourneyEvolution.calculate(
        snapshot(days: [...base, progressDay(now, puffs: 201)]),
        now,
      ).value,
      JourneyEvolution.calculate(snapshot(days: base), now).value,
    );
  });
  test(
    'quit sessions provide time evidence without fabricating puff records',
    () {
      final result = JourneyEvolution.calculate(
        snapshot(
          goal: GoalType.quit,
          sessions: [QuitSession(id: 1, startedAt: start)],
        ),
        now,
      );
      expect(result.observedDays, 7);
      expect(result.value, 1);
    },
  );
  test(
    'immediate restart preserves elapsed time but not a full uninterrupted day',
    () {
      final relapse = DateTime(2026, 10, 17, 12);
      final result = JourneyEvolution.calculate(
        snapshot(
          goal: GoalType.quit,
          sessions: [
            QuitSession(id: 1, startedAt: start, endedAt: relapse),
            QuitSession(id: 2, startedAt: relapse),
          ],
        ),
        now,
      );
      expect(result.value, closeTo((6 + .7) / 7, .0001));
    },
  );
  test('overlapping sessions are counted only once', () {
    final result = JourneyEvolution.calculate(
      snapshot(
        goal: GoalType.quit,
        sessions: [
          QuitSession(id: 1, startedAt: start),
          QuitSession(id: 2, startedAt: start),
        ],
      ),
      now,
    );
    expect(result.value, 1);
  });
}
