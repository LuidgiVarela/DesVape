import '../../journey/domain/models.dart';

/// A presentation index, not a health score or a new achievement/streak rule.
/// Today is excluded. Unknown days never count as successful zero-use days.
class JourneyEvolution {
  const JourneyEvolution(this.value, this.observedDays);
  final double value;
  final int observedDays;
  bool get ready => observedDays >= 3;
  int get stage => !ready
      ? 0
      : value < .35
      ? 0
      : value < .65
      ? 1
      : value < .85
      ? 2
      : 3;
  static const names = [
    'Primeiros passos',
    'Encontrando ritmo',
    'Ganhando constância',
    'Ritmo firme',
  ];
  String get title => ready ? names[stage] : 'Sua jornada está começando';

  static JourneyEvolution calculate(JourneySnapshot data, DateTime now) {
    final profile = data.profile;
    if (profile == null) return const JourneyEvolution(0, 0);
    final local = now.toLocal();
    var total = 0.0, count = 0;
    for (var i = 1; i <= 7; i++) {
      final start = DateTime(local.year, local.month, local.day - i);
      final end = DateTime(local.year, local.month, local.day - i + 1);
      // A partial onboarding day must not be compared to a full daily target.
      if (start.isBefore(profile.createdAt)) continue;
      final day = data.day(start);
      if (profile.goalType == GoalType.reduce) {
        if (day == null || !day.consumptionRecorded) continue;
        final baseline = profile.estimatedPuffsPerDay;
        final target = day.target;
        final distance = baseline - target;
        final advance = distance > 0
            ? ((baseline - day.puffCount) / distance).clamp(0.0, 1.0)
            : (day.puffCount <= target ? 1.0 : 0.0);
        total += .7 * advance + .3 * (day.puffCount <= target ? 1 : 0);
      } else {
        // Merge actual recorded abstinence intervals (including old sequences).
        // No reconstruction of puff counts; overlapping intervals count once.
        final intervals = <(DateTime, DateTime)>[];
        for (final session in data.sessions) {
          final a = session.startedAt.isAfter(start)
              ? session.startedAt
              : start;
          final finish = session.endedAt ?? now;
          final b = finish.isBefore(end) ? finish : end;
          if (b.isAfter(a)) intervals.add((a, b));
        }
        if (intervals.isEmpty && day?.consumptionRecorded != true) continue;
        intervals.sort((a, b) => a.$1.compareTo(b.$1));
        var cursor = start, milliseconds = 0;
        for (final interval in intervals) {
          final a = interval.$1.isAfter(cursor) ? interval.$1 : cursor;
          if (interval.$2.isAfter(a)) {
            milliseconds += interval.$2.difference(a).inMilliseconds;
            cursor = interval.$2;
          }
        }
        final fraction = (milliseconds / end.difference(start).inMilliseconds)
            .clamp(0.0, 1.0);
        final resumed = data.sessions.any(
          (session) =>
              session.endedAt != null &&
              !session.endedAt!.isBefore(start) &&
              session.endedAt!.isBefore(end),
        );
        final fullDay =
            fraction >= .999 && !resumed && (day?.puffCount ?? 0) == 0;
        total += .7 * fraction + .3 * (fullDay ? 1 : 0);
      }
      count++;
    }
    return JourneyEvolution(count == 0 ? 0 : total / count, count);
  }
}
