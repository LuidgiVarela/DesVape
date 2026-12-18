import 'notification_plan.dart';
import '../l10n/generated/app_localizations.dart';

class ScheduledReminder {
  const ScheduledReminder(this.id, this.at, this.body);
  final int id;
  final DateTime at;
  final String body;
}

/// 14 days x 3 = 42, below iOS's 64 pending notification limit. Replenished
/// on launch/resume; finite by design. No account IDs or private content.
List<ScheduledReminder> notificationSchedule(
  DateTime now,
  NotificationFrequency frequency, {
  AppLocalizations? strings,
}) {
  final result = <ScheduledReminder>[];
  for (var day = 0; day < 14; day++) {
    final date = DateTime(now.year, now.month, now.day + day);
    final index =
        DateTime.utc(date.year, date.month, date.day).millisecondsSinceEpoch ~/
        Duration.millisecondsPerDay;
    for (final period in NotificationPlan.periods(frequency)) {
      final at = DateTime(
        date.year,
        date.month,
        date.day,
        NotificationPlan.hours[period]!,
      );
      if (day > 0 || at.hour > now.hour) {
        result.add(
          ScheduledReminder(
            4100 + day * 3 + period.index,
            at,
            NotificationPlan.message(period, index, strings: strings),
          ),
        );
      }
    }
  }
  return result;
}
