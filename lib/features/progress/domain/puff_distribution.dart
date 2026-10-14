enum PuffPeriod { overnight, morning, afternoon, evening }

/// Device-local clock, same convention as the daily history.
PuffPeriod puffPeriod(DateTime timestamp) =>
    PuffPeriod.values[timestamp.toLocal().hour ~/ 6];

class PuffDistribution {
  PuffDistribution(Iterable<DateTime> timestamps) {
    for (final stamp in timestamps) {
      _counts[puffPeriod(stamp).index]++;
    }
  }
  final _counts = List<int>.filled(4, 0);
  int count(PuffPeriod period) => _counts[period.index];
  int get total => _counts.fold(0, (sum, count) => sum + count);
  bool get hasEnoughData => total >= 5;
  double fraction(PuffPeriod period) => total == 0 ? 0 : count(period) / total;

  /// No dominance for a tie or a near-even spread (at most 10 percentage points).
  PuffPeriod? get dominant {
    final ordered = [..._counts]..sort();
    if (!hasEnoughData ||
        ordered[3] == ordered[2] ||
        (ordered[3] - ordered[0]) / total <= .10) {
      return null;
    }
    return PuffPeriod.values[_counts.indexOf(ordered.last)];
  }
}
