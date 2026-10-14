import 'package:desvape/features/recap/domain/monthly_recap.dart';
import 'package:desvape/features/journey/domain/models.dart';
import 'package:desvape/features/progress/domain/puff_distribution.dart';
import 'package:test/test.dart';

import '../support/fixtures.dart';

void main() {
  test('monthly totals include confirmed days, cravings and boundaries', () {
    final data = snapshot(
      days: [
        progressDay(DateTime(2026, 9, 1), puffs: 4, cravings: 2),
        progressDay(DateTime(2026, 9, 30), puffs: 6),
        progressDay(DateTime(2026, 10, 1), puffs: 50),
      ],
    );
    final result = MonthlyRecap.calculate(data, DateTime(2026, 9));
    expect(result.puffs, 10);
    expect(result.cravings, 2);
    expect(result.recordedDays, 2);
    expect(result.changePercent, isNull);
    expect(result.dominant, isNull);
  });
  test(
    'comparison requires complete months and normalizes different lengths',
    () {
      final data = snapshot(
        days: [
          for (var i = 1; i <= 31; i++)
            progressDay(DateTime(2026, 8, i), puffs: 10),
          for (var i = 1; i <= 30; i++)
            progressDay(DateTime(2026, 9, i), puffs: 5),
        ],
      );
      expect(
        MonthlyRecap.calculate(data, DateTime(2026, 9)).changePercent,
        -50,
      );
      expect(
        MonthlyRecap.calculate(
          snapshot(days: data.days.skip(1).toList()),
          DateTime(2026, 9),
        ).changePercent,
        isNull,
      );
    },
  );
  test(
    'unknown days are not zeros and zero comparison denominator is omitted',
    () {
      final data = snapshot(
        days: [
          for (var i = 1; i <= 31; i++) progressDay(DateTime(2026, 8, i)),
          for (var i = 1; i <= 30; i++) progressDay(DateTime(2026, 9, i)),
        ],
      );
      expect(
        MonthlyRecap.calculate(data, DateTime(2026, 9)).changePercent,
        isNull,
      );
      expect(
        MonthlyRecap.calculate(snapshot(), DateTime(2026, 9)).hasData,
        isFalse,
      );
    },
  );
  test('quit duration clipped to month and best sequence retained', () {
    final data = snapshot(
      goal: GoalType.quit,
      sessions: [
        QuitSession(
          id: 1,
          startedAt: DateTime(2026, 8, 30),
          endedAt: DateTime(2026, 9, 3),
        ),
        QuitSession(id: 2, startedAt: DateTime(2026, 9, 29)),
      ],
    );
    final result = MonthlyRecap.calculate(data, DateTime(2026, 9));
    expect(result.totalQuit, const Duration(days: 4));
    expect(result.bestQuit, const Duration(days: 2));
    expect(result.bestReductionDays, 0);
  });
  test('reduce streak does not cross missing days', () {
    final data = snapshot(
      days: [
        progressDay(DateTime(2026, 9, 1)),
        progressDay(DateTime(2026, 9, 2)),
        progressDay(DateTime(2026, 9, 4)),
      ],
    );
    expect(
      MonthlyRecap.calculate(data, DateTime(2026, 9)).bestReductionDays,
      2,
    );
  });
  test('dominant period requires matching timestamp coverage', () {
    final base = snapshot(days: [progressDay(DateTime(2026, 9, 1), puffs: 6)]);
    JourneySnapshot withTimes(int count) => JourneySnapshot(
      profile: base.profile,
      days: base.days,
      sessions: base.sessions,
      settings: base.settings,
      puffTimes: List.filled(count, DateTime(2026, 9, 1, 20)),
    );
    expect(
      MonthlyRecap.calculate(withTimes(6), DateTime(2026, 9)).dominant,
      PuffPeriod.evening,
    );
    expect(
      MonthlyRecap.calculate(withTimes(5), DateTime(2026, 9)).dominant,
      isNull,
    );
  });
  test('history survives missing day 1 and excludes current month', () {
    final data = snapshot(
      days: [
        progressDay(DateTime(2026, 8, 5)),
        progressDay(DateTime(2026, 9, 3)),
        progressDay(DateTime(2026, 10, 1)),
      ],
    );
    expect(
      MonthlyRecap.history(
        data,
        DateTime(2026, 9, 30),
      ).map((r) => r.month.month),
      [8],
    );
    expect(
      MonthlyRecap.history(
        data,
        DateTime(2026, 10, 3),
      ).map((r) => r.month.month),
      [9, 8],
    );
  });
}
