import 'package:desvape/features/progress/domain/puff_distribution.dart';
import 'package:test/test.dart';

void main() {
  test('all hour boundaries use local clock', () {
    for (var h = 0; h < 24; h++) {
      final time = DateTime(2026, 10, 12, h, 59, 59);
      expect(puffPeriod(time), PuffPeriod.values[h ~/ 6]);
      expect(puffPeriod(time.toUtc()), puffPeriod(time));
    }
  });
  test('percentages and dominant period', () {
    final data = PuffDistribution([
      for (var i = 0; i < 3; i++) DateTime(2026, 10, 12, 20),
      DateTime(2026, 10, 12, 6),
      DateTime(2026, 10, 12, 12),
    ]);
    expect(data.hasEnoughData, isTrue);
    expect(data.fraction(PuffPeriod.evening), .6);
    expect(data.fraction(PuffPeriod.morning), .2);
    expect(data.fraction(PuffPeriod.overnight), 0);
    expect(data.dominant, PuffPeriod.evening);
  });
  test('zero through four events are insufficient', () {
    for (var n = 0; n < 5; n++) {
      final data = PuffDistribution(List.filled(n, DateTime(2026, 10, 12)));
      expect(data.hasEnoughData, isFalse);
      expect(data.dominant, isNull);
    }
  });
  test('ties and near-balanced distributions have no dominant period', () {
    for (final counts in [
      [2, 2, 2, 2],
      [3, 3, 0, 0],
      [10, 10, 10, 11],
    ]) {
      final data = PuffDistribution([
        for (var p = 0; p < 4; p++)
          for (var n = 0; n < counts[p]; n++) DateTime(2026, 10, 12, p * 6),
      ]);
      expect(data.dominant, isNull);
    }
  });
}
