import '../../journey/domain/models.dart';
import '../../journey/domain/progress_calculator.dart';
import '../../progress/domain/puff_distribution.dart';

/// A projection of retained local records, not a new source of journey truth.
class MonthlyRecap {
  const MonthlyRecap({
    required this.month,
    required this.recordedDays,
    required this.puffs,
    required this.cravings,
    required this.bestQuit,
    required this.totalQuit,
    required this.bestReductionDays,
    this.changePercent,
    this.dominant,
  });
  final DateTime month;
  final int recordedDays, puffs, cravings, bestReductionDays;
  final Duration bestQuit, totalQuit;
  final double? changePercent;
  final PuffPeriod? dominant;
  bool get hasData =>
      recordedDays > 0 || cravings > 0 || totalQuit > Duration.zero;

  static MonthlyRecap calculate(JourneySnapshot data, DateTime month) {
    final start = DateTime(month.year, month.month);
    final end = DateTime(month.year, month.month + 1);
    List<DailyProgress> daysFor(DateTime a, DateTime b) => data.days
        .where(
          (d) =>
              d.date.compareTo(dayKey(a)) >= 0 &&
              d.date.compareTo(dayKey(b)) < 0,
        )
        .toList();
    final days = daysFor(start, end);
    final recorded = days.where((d) => d.consumptionRecorded).toList();
    int total(List<DailyProgress> days) => days
        .where((d) => d.consumptionRecorded)
        .fold(0, (sum, d) => sum + d.puffCount);
    final puffs = total(days);
    final previous = DateTime(month.year, month.month - 1);
    final previousDays = daysFor(previous, start);
    // Compare daily averages only when both full civil months are observed.
    final complete =
        recorded.length == DateTime(month.year, month.month + 1, 0).day;
    final previousCount = previousDays
        .where((d) => d.consumptionRecorded)
        .length;
    final previousComplete =
        previousCount == DateTime(month.year, month.month, 0).day;
    final previousPuffs = total(previousDays);
    final change = complete && previousComplete && previousPuffs > 0
        ? 100 *
              ((puffs / recorded.length) / (previousPuffs / previousCount) - 1)
        : null;
    var accumulated = Duration.zero, best = Duration.zero;
    for (final session in data.sessions) {
      final a = session.startedAt.isBefore(start) ? start : session.startedAt;
      final rawEnd = session.endedAt ?? end;
      final b = rawEnd.isAfter(end) ? end : rawEnd;
      if (b.isAfter(a)) {
        final duration = b.difference(a);
        accumulated += duration;
        if (duration > best) best = duration;
      }
    }
    final period = PuffDistribution(
      data.puffTimes.where((t) {
        final local = t.toLocal();
        return !local.isBefore(start) && local.isBefore(end);
      }).toList(),
    );
    final filtered = JourneySnapshot(
      profile: data.profile,
      days: days,
      sessions: const [],
      settings: data.settings,
    );
    return MonthlyRecap(
      month: start,
      recordedDays: recorded.length,
      puffs: puffs,
      cravings: days.fold(0, (sum, d) => sum + d.cravingsHandled),
      bestQuit: best,
      totalQuit: accumulated,
      bestReductionDays: data.profile?.goalType == GoalType.reduce
          ? ProgressCalculator.bestReductionStreak(filtered, end)
          : 0,
      changePercent: change,
      // Older daily totals may not have event timestamps: do not present a biased period.
      dominant:
          period.hasEnoughData &&
              data.puffTimes
                      .where(
                        (t) =>
                            !t.toLocal().isBefore(start) &&
                            t.toLocal().isBefore(end),
                      )
                      .length ==
                  puffs
          ? period.dominant
          : null,
    );
  }

  static List<MonthlyRecap> history(JourneySnapshot data, DateTime now) {
    final candidates = <DateTime>[
      if (data.profile != null) data.profile!.createdAt.toLocal(),
      for (final d in data.days) DateTime.parse(d.date),
      for (final s in data.sessions) s.startedAt.toLocal(),
    ];
    if (candidates.isEmpty) return [];
    candidates.sort();
    final first = DateTime(candidates.first.year, candidates.first.month);
    final closed = DateTime(now.toLocal().year, now.toLocal().month - 1);
    final result = <MonthlyRecap>[];
    for (
      var month = closed;
      !month.isBefore(first);
      month = DateTime(month.year, month.month - 1)
    ) {
      final recap = calculate(data, month);
      if (recap.hasData) result.add(recap);
    }
    return result;
  }
}
