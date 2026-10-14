import '../../journey/domain/models.dart';

enum PuffTrend { less, more, steady }

/// Compare two adjacent three-day windows, excluding today and unknown days.
/// Missing/partial data never becomes zero; this is not a health/risk prediction.
PuffTrend? recentPuffTrend(JourneySnapshot data, DateTime now) {
  final local = now.toLocal();
  var recent = 0, previous = 0;
  for (var i = 1; i <= 6; i++) {
    final day = data.day(DateTime(local.year, local.month, local.day - i));
    if (day == null || !day.consumptionRecorded) return null;
    if (i <= 3) {
      recent += day.puffCount;
    } else {
      previous += day.puffCount;
    }
  }
  return recent < previous
      ? PuffTrend.less
      : recent > previous
      ? PuffTrend.more
      : PuffTrend.steady;
}
