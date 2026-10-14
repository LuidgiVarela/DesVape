import 'package:desvape/core/notifications/notification_plan.dart';
import 'package:test/test.dart';

void main() {
  test('15 unique messages, 5 per period', () {
    expect(
      NotificationPlan.messages.values.every((v) => v.length == 5),
      isTrue,
    );
    expect(
      NotificationPlan.messages.values.expand((v) => v).toSet().length,
      15,
    );
    for (final p in NotificationPeriod.values) {
      expect(NotificationPlan.message(p, 0), NotificationPlan.message(p, 5));
      expect(
        NotificationPlan.message(p, 0),
        isNot(NotificationPlan.message(p, 1)),
      );
    }
  });
  test('frequency limits, no duplicate turns, preferred period respected', () {
    for (final frequency in NotificationFrequency.values) {
      for (final period in NotificationPeriod.values) {
        final selected = NotificationPlan.periods(frequency, preferred: period);
        expect(selected.length, frequency.index);
        expect(selected.toSet().length, selected.length);
        if (frequency != NotificationFrequency.off) {
          expect(selected, contains(period));
        }
      }
    }
  });
}
