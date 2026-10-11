import '../../journey/domain/models.dart';

/// A read-only projection for charts; never creates daily records or awards.
class HistoryPoint {
  const HistoryPoint({required this.date, required this.value, this.target});
  final DateTime date;

  /// Null means unknown, not zero. Units: puffs (reduce) / hours (quit).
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
    if (data.profile?.goalType != GoalType.quit) {
      final day = data.day(date);
      return HistoryPoint(
        date: date,
        value: day?.consumptionRecorded == true
            ? day!.puffCount.toDouble()
            : null,
        target: day?.target,
      );
    }
    final nextDay = DateTime(date.year, date.month, date.day + 1);
    final endOfDay = nextDay.isAfter(now) ? now : nextDay;
    var microseconds = 0;
    for (final session in data.sessions) {
      final start = session.startedAt.isAfter(date) ? session.startedAt : date;
      final sessionEnd = session.endedAt ?? now;
      final end = sessionEnd.isBefore(endOfDay) ? sessionEnd : endOfDay;
      if (end.isAfter(start)) {
        microseconds += end.difference(start).inMicroseconds;
      }
    }
    return HistoryPoint(
      date: date,
      value: microseconds > 0
          ? microseconds / Duration.microsecondsPerHour
          : null,
    );
  });
}
