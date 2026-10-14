import 'package:desvape/features/progress/presentation/history_series.dart';
import 'package:test/test.dart';

void main() {
  test('calendar columns advance horizontally, weekdays vertically', () {
    for (var start = 1; start <= 7; start++) {
      final points = List.generate(
        28,
        (i) => HistoryPoint(
          date: DateTime(2026, 10, start + i),
          value: i.toDouble(),
        ),
      );
      final weeks = historyWeeks(points);
      expect(weeks.every((w) => w.length == 7), isTrue);
      expect(weeks.expand((w) => w).whereType<HistoryPoint>().toList(), points);
      for (final week in weeks) {
        for (var row = 0; row < 7; row++) {
          if (week[row] != null) expect(week[row]!.date.weekday, row + 1);
        }
      }
      expect(weeks.length, points.first.date.weekday == 1 ? 4 : 5);
      expect(weeks.expand((w) => w).whereType<HistoryPoint>().length, 28);
    }
  });
  test('unknown records remain real dates; outside slots stay null', () {
    final point = HistoryPoint(date: DateTime(2026, 10, 14), value: null);
    final weeks = historyWeeks([point]);
    expect(weeks.single[2], same(point));
    expect(weeks.single[0], isNull);
    expect(historyWeeks([]), isEmpty);
  });
}
