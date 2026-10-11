/// Formatting only; elapsed-time rules stay in ProgressCalculator.
class DurationParts {
  DurationParts(Duration duration)
    : minutes = duration.inMinutes.clamp(0, 1 << 52);
  final int minutes;
  int get days => minutes ~/ 1440;
  String get remainder {
    final hours = (minutes ~/ 60) % 24;
    final rest = minutes % 60;
    return hours == 0
        ? '$rest min'
        : rest == 0
        ? '${hours}h'
        : '${hours}h ${rest}min';
  }
}
