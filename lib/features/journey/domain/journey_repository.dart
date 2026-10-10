import 'models.dart';

abstract interface class JourneyRepository {
  Future<JourneySnapshot> load();
  Future<void> completeOnboarding(OnboardingInput input, DateTime now);
  Future<void> recordPuff(DateTime now);
  Future<void> undoLastPuff(DateTime now);
  Future<void> confirmToday(DateTime now);
  Future<void> completeCraving(DateTime now, String completionId);
}
