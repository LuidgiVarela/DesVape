import 'models.dart';

abstract final class ProgressCalculator {
  static int suggestedTarget(int baseline) =>
      baseline <= 1 ? 1 : (baseline * .8).round().clamp(1, baseline - 1);
  static int remaining(int puffs, int target) =>
      (target - puffs).clamp(0, target);
  static double usedFraction(int puffs, int target) =>
      target <= 0 ? 0 : (puffs / target).clamp(0, 1);
  static double baselinePercent(int puffs, int baseline) =>
      baseline <= 0 ? 0 : 100 * puffs / baseline;
  static Duration quitTime(JourneySnapshot data, DateTime now) =>
      data.activeSession?.durationAt(now) ?? Duration.zero;
  static Duration totalQuitTime(JourneySnapshot data, DateTime now) => data
      .sessions
      .fold(Duration.zero, (sum, session) => sum + session.durationAt(now));
  static Duration longestQuitTime(JourneySnapshot data, DateTime now) =>
      data.sessions.fold(
        Duration.zero,
        (best, session) =>
            session.durationAt(now) > best ? session.durationAt(now) : best,
      );
  static double estimatedAvoided(JourneySnapshot data, DateTime now) =>
      totalQuitTime(data, now).inSeconds /
      Duration.secondsPerDay *
      (data.profile?.dailySpend ?? 0);
  static List<DailyProgress> closedRecordedDays(
    JourneySnapshot data,
    DateTime now,
  ) =>
      data.days
          .where(
            (day) =>
                day.date.compareTo(dayKey(now)) < 0 && day.consumptionRecorded,
          )
          .toList()
        ..sort((a, b) => a.date.compareTo(b.date));
  static int daysWithinTarget(JourneySnapshot data, DateTime now) =>
      closedRecordedDays(data, now).where((day) => day.completedGoal).length;
  static int bestReductionStreak(JourneySnapshot data, DateTime now) {
    var best = 0;
    var current = 0;
    DateTime? previous;
    for (final day in closedRecordedDays(data, now)) {
      final parsed = DateTime.parse('${day.date}T00:00:00Z');
      current = day.completedGoal
          ? (previous != null && parsed.difference(previous).inDays == 1
                ? current + 1
                : 1)
          : 0;
      if (current > best) best = current;
      previous = parsed;
    }
    return best;
  }

  /// Compares completed, recorded days only; incomplete days are not savings.
  static double? reductionPercent(JourneySnapshot data, DateTime now) {
    final days = closedRecordedDays(data, now);
    if (days.isEmpty || data.profile == null) return null;
    final average =
        days.fold<int>(0, (sum, d) => sum + d.puffCount) / days.length;
    return 100 * (1 - average / data.profile!.estimatedPuffsPerDay);
  }

  static Set<String> achievements(JourneySnapshot data, DateTime now) {
    final result = <String>{};
    if (data.days.any((day) => day.puffCount > 0)) result.add('first_record');
    final cravings = data.days.fold<int>(
      0,
      (sum, day) => sum + day.cravingsHandled,
    );
    if (cravings >= 1) result.add('first_craving');
    if (cravings >= 10) result.add('ten_cravings');
    if (data.profile?.goalType == GoalType.reduce) {
      if (daysWithinTarget(data, now) >= 1) result.add('first_day');
      final best = bestReductionStreak(data, now);
      if (best >= 3) result.add('three_days');
      if (best >= 7) result.add('seven_days');
    } else {
      final best = longestQuitTime(data, now).inDays;
      for (final days in [1, 3, 7, 14, 30]) {
        if (best >= days) result.add('quit_$days');
      }
    }
    return result;
  }
}
