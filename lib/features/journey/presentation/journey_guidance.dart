import '../domain/models.dart';
import '../domain/progress_calculator.dart';

enum JourneyFocus { scheduled, firstHour, pause, observe, continueGently }

JourneyFocus journeyFocus(JourneySnapshot data, DateTime now) {
  if (data.profile?.goalType == GoalType.quit) {
    if (data.activeSession?.startedAt.isAfter(now) == true) {
      return JourneyFocus.scheduled;
    }
    return ProgressCalculator.quitTime(data, now).inHours < 1
        ? JourneyFocus.firstHour
        : JourneyFocus.pause;
  }
  final today = data.day(now);
  if (today?.consumptionRecorded != true) return JourneyFocus.observe;
  return today!.puffCount > today.target
      ? JourneyFocus.continueGently
      : JourneyFocus.pause;
}
