import 'package:desvape/features/journey/domain/models.dart';
import 'package:desvape/features/progress/presentation/history_series.dart';
import 'package:test/test.dart';

import '../support/fixtures.dart';

void main() {
  test(
    '28 civil days are chronological and end today across month boundaries',
    () {
      final now = DateTime(2026, 11, 2, 12);
      final points = historySeries(snapshot(), now);
      expect(points, hasLength(28));
      expect(dayKey(points.first.date), '2026-10-06');
      expect(dayKey(points.last.date), '2026-11-02');
      expect(points.every((point) => point.value == null), isTrue);
    },
  );

  test(
    'missing and craving-only days remain unknown; confirmed zero is visible',
    () {
      final data = snapshot(
        days: [
          progressDay(start, recorded: false, cravings: 1),
          progressDay(DateTime(2026, 10, 9)),
        ],
      );
      final points = historySeries(data, start);
      expect(points.last.value, isNull);
      expect(points[26].value, 0);
      expect(points[26].target, 160);
      expect(data.days, hasLength(2));
    },
  );

  test(
    'puff values above target are never clamped or relabeled as savings',
    () {
      final points = historySeries(
        snapshot(days: [progressDay(start, puffs: 250)]),
        start,
      );
      expect(points.last.value, 250);
      expect(points.last.target, 160);
    },
  );

  test('quit uses recorded puffs, not the length of quit intervals', () {
    final data = snapshot(
      goal: GoalType.quit,
      days: [progressDay(start, puffs: 2), progressDay(DateTime(2026, 10, 9))],
      sessions: [
        QuitSession(
          id: 1,
          startedAt: DateTime(2026, 10, 9, 18),
          endedAt: DateTime(2026, 10, 10, 2),
        ),
        QuitSession(id: 2, startedAt: DateTime(2026, 10, 10, 4)),
      ],
    );
    final points = historySeries(data, start);
    expect(points[25].value, isNull);
    expect(points[26].value, 0);
    expect(points.last.value, 2);
    expect(points.last.target, isNull);
  });

  test('future quit start does not invent recorded hours', () {
    final data = snapshot(
      goal: GoalType.quit,
      sessions: [
        QuitSession(id: 1, startedAt: start.add(const Duration(days: 1))),
      ],
    );
    expect(
      historySeries(data, start).every((point) => point.value == null),
      isTrue,
    );
  });
}
