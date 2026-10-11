import 'package:desvape/features/journey/domain/models.dart';
import 'package:desvape/features/journey/presentation/journey_guidance.dart';
import 'package:test/test.dart';

import '../support/fixtures.dart';

void main() {
  test('focus respects scheduled starts and first-hour boundaries', () {
    final data = snapshot(
      goal: GoalType.quit,
      sessions: [QuitSession(id: 1, startedAt: start)],
    );
    expect(
      journeyFocus(data, start.subtract(const Duration(minutes: 1))),
      JourneyFocus.scheduled,
    );
    expect(
      journeyFocus(data, start.add(const Duration(minutes: 59))),
      JourneyFocus.firstHour,
    );
    expect(
      journeyFocus(data, start.add(const Duration(hours: 1))),
      JourneyFocus.pause,
    );
  });
  test(
    'reduce focus distinguishes missing data, within target and over target',
    () {
      expect(journeyFocus(snapshot(), start), JourneyFocus.observe);
      expect(
        journeyFocus(snapshot(days: [progressDay(start, puffs: 160)]), start),
        JourneyFocus.pause,
      );
      expect(
        journeyFocus(snapshot(days: [progressDay(start, puffs: 161)]), start),
        JourneyFocus.continueGently,
      );
    },
  );
  test('craving-only records do not invent consumption for daily focus', () {
    final data = snapshot(
      days: [progressDay(start, cravings: 1, recorded: false)],
    );
    expect(journeyFocus(data, start), JourneyFocus.observe);
  });
}
