import '../../journey/domain/models.dart';

/// Calendar weeks, Monday first. Null slots are outside the requested interval,
/// not days with zero consumption or missing records.
List<List<HistoryPoint?>> historyWeeks(List<HistoryPoint> points) {
  if (points.isEmpty) return [];
  final offset = points.first.date.weekday - DateTime.monday;
  final columns = List.generate(
    ((offset + points.length) / 7).ceil(),
    (_) => List<HistoryPoint?>.filled(7, null),
  );
  for (var i = 0; i < points.length; i++) {
    columns[(offset + i) ~/ 7][(offset + i) % 7] = points[i];
  }
  return columns;
}

/// A read-only projection for charts; never creates daily records or awards.
class HistoryPoint {
  const HistoryPoint({required this.date, required this.value, this.target});
  final DateTime date;

  /// Null means unknown, not zero. Units: recorded puffs for both goals.
  final double? value;
  final int? target;
}

List<HistoryPoint> historySeries(
  JourneySnapshot data,
  DateTime now, {
  int length = 28,
}) {
  final local = now.toLocal();
  return List.generate(length, (index) {
    final date = DateTime(
      local.year,
      local.month,
      local.day - length + 1 + index,
    );
    final day = data.day(date);
    return HistoryPoint(
      date: date,
      value: day?.consumptionRecorded == true
          ? day!.puffCount.toDouble()
          : null,
      target: data.profile?.goalType == GoalType.reduce ? day?.target : null,
    );
  });
}
