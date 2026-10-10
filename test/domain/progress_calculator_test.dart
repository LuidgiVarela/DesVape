import 'package:desvape/features/journey/domain/models.dart';
import 'package:desvape/features/journey/domain/progress_calculator.dart';
import 'package:test/test.dart';

import '../support/fixtures.dart';

void main() {
  test('suggestion is moderate and handles small positive baselines', () {
    expect(ProgressCalculator.suggestedTarget(200), 160);
    expect(ProgressCalculator.suggestedTarget(1), 1);
    expect(ProgressCalculator.suggestedTarget(3), 2);
  });
  test('daily progress clamps the bar, but preserves the actual count', () {
    expect(ProgressCalculator.remaining(87, 120), 33);
    expect(ProgressCalculator.usedFraction(87, 120), closeTo(.725, .001));
    expect(ProgressCalculator.remaining(130, 120), 0);
    expect(ProgressCalculator.usedFraction(130, 120), 1);
    expect(ProgressCalculator.baselinePercent(100, 200), 50);
    expect(ProgressCalculator.baselinePercent(300, 200), 150);
  });
  test('today and unknown days never count as completed goals', () {
    final data = snapshot(
      days: [
        progressDay(DateTime(2026, 10, 7), puffs: 90),
        progressDay(DateTime(2026, 10, 8), recorded: false, cravings: 1),
        progressDay(DateTime(2026, 10, 9), puffs: 230),
        progressDay(start),
      ],
    );
    expect(ProgressCalculator.daysWithinTarget(data, start), 1);
    expect(ProgressCalculator.bestReductionStreak(data, start), 1);
    expect(
      ProgressCalculator.reductionPercent(data, start),
      closeTo(20, .0001),
    );
  });
  test('a missing calendar day breaks a streak without erasing the best', () {
    final data = snapshot(
      days: [
        for (final n in [2, 3, 4, 6, 7]) progressDay(DateTime(2026, 10, n)),
      ],
    );
    expect(ProgressCalculator.bestReductionStreak(data, start), 3);
    expect(ProgressCalculator.daysWithinTarget(data, start), 5);
    expect(
      ProgressCalculator.achievements(data, start),
      containsAll(['first_day', 'three_days']),
    );
    expect(
      ProgressCalculator.achievements(data, start),
      isNot(contains('seven_days')),
    );
  });
  test('future starts have zero duration and zero estimated money', () {
    final data = snapshot(
      goal: GoalType.quit,
      sessions: [
        QuitSession(id: 1, startedAt: start.add(const Duration(days: 2))),
      ],
    );
    expect(ProgressCalculator.quitTime(data, start), Duration.zero);
    expect(ProgressCalculator.estimatedAvoided(data, start), 0);
  });
  test('quit duration, total, best and milestones preserve old sessions', () {
    final resumed = start.add(const Duration(days: 3, hours: 2));
    final now = resumed.add(const Duration(hours: 5, minutes: 15));
    final data = snapshot(
      goal: GoalType.quit,
      sessions: [
        QuitSession(id: 1, startedAt: start, endedAt: resumed),
        QuitSession(id: 2, startedAt: resumed),
      ],
    );
    expect(
      ProgressCalculator.quitTime(data, now),
      const Duration(hours: 5, minutes: 15),
    );
    expect(
      ProgressCalculator.longestQuitTime(data, now),
      const Duration(days: 3, hours: 2),
    );
    expect(
      ProgressCalculator.totalQuitTime(data, now),
      const Duration(days: 3, hours: 7, minutes: 15),
    );
    expect(
      ProgressCalculator.estimatedAvoided(data, now),
      closeTo(3 * (3 + 7.25 / 24), .0001),
    );
    expect(
      ProgressCalculator.achievements(data, now),
      containsAll(['quit_1', 'quit_3']),
    );
    expect(
      ProgressCalculator.achievements(data, now),
      isNot(contains('quit_7')),
    );
  });
  test('10 completed pauses unlock personal achievements across days', () {
    final data = snapshot(
      days: [progressDay(start, recorded: false, cravings: 10)],
    );
    expect(
      ProgressCalculator.achievements(data, start),
      containsAll(['first_craving', 'ten_cravings']),
    );
    expect(
      ProgressCalculator.achievements(data, start),
      isNot(contains('first_day')),
    );
  });
  test('invalid onboarding is rejected by domain rules', () {
    expect(
      () => const OnboardingInput(
        goal: GoalType.reduce,
        puffs: 200,
        spendCents: 1000,
        period: SpendPeriod.weekly,
        reduceTarget: 201,
      ).validate(start),
      throwsArgumentError,
    );
    expect(
      () => OnboardingInput(
        goal: GoalType.quit,
        puffs: 200,
        spendCents: 1000,
        period: SpendPeriod.weekly,
        quitDate: start.subtract(const Duration(minutes: 1)),
      ).validate(start),
      throwsArgumentError,
    );
    expect(
      () => const OnboardingInput(
        goal: GoalType.quit,
        puffs: 0,
        spendCents: 1000,
        period: SpendPeriod.weekly,
      ).validate(start),
      throwsArgumentError,
    );
  });
}
