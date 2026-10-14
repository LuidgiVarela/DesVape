import 'package:desvape/features/progress/domain/puff_trend.dart';
import 'package:test/test.dart';

import '../support/fixtures.dart';

void main() {
  test('compares completed days and excludes today', () {
    final data = snapshot(
      days: [
        progressDay(start, puffs: 999),
        for (var i = 1; i <= 6; i++)
          progressDay(start.subtract(Duration(days: i)), puffs: i <= 3 ? 2 : 4),
      ],
    );
    expect(recentPuffTrend(data, start), PuffTrend.less);
  });
  test('missing and unconfirmed days do not invent a trend', () {
    expect(recentPuffTrend(snapshot(), start), isNull);
    expect(
      recentPuffTrend(
        snapshot(
          days: [
            for (var i = 1; i <= 6; i++)
              progressDay(start.subtract(Duration(days: i)), recorded: i != 3),
          ],
        ),
        start,
      ),
      isNull,
    );
  });
  test('confirmed zero is a valid steady trend', () {
    expect(
      recentPuffTrend(
        snapshot(
          days: [
            for (var i = 1; i <= 6; i++)
              progressDay(start.subtract(Duration(days: i))),
          ],
        ),
        start,
      ),
      PuffTrend.steady,
    );
  });
}
