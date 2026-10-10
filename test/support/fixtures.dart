import 'package:desvape/features/journey/domain/models.dart';

const reduceInput = OnboardingInput(
  goal: GoalType.reduce,
  puffs: 200,
  spendCents: 9000,
  period: SpendPeriod.monthly,
  reduceTarget: 160,
);
const quitInput = OnboardingInput(
  goal: GoalType.quit,
  puffs: 200,
  spendCents: 21000,
  period: SpendPeriod.weekly,
);

final start = DateTime(2026, 10, 10, 12);

JourneySnapshot snapshot({
  GoalType goal = GoalType.reduce,
  List<DailyProgress> days = const [],
  List<QuitSession> sessions = const [],
}) => JourneySnapshot(
  profile: UserProfile(
    id: 'local',
    goalType: goal,
    onboardingCompleted: true,
    estimatedPuffsPerDay: 200,
    estimatedSpendCents: 9000,
    spendPeriod: SpendPeriod.monthly,
    quitStartDate: goal == GoalType.quit ? start : null,
    reduceTargetPerDay: goal == GoalType.reduce ? 160 : null,
    createdAt: start,
    updatedAt: start,
  ),
  days: days,
  sessions: sessions,
  settings: const AppSettings(),
);

DailyProgress progressDay(
  DateTime date, {
  int puffs = 0,
  int target = 160,
  bool recorded = true,
  int cravings = 0,
}) => DailyProgress(
  date: dayKey(date),
  puffCount: puffs,
  target: target,
  completedGoal: recorded && puffs <= target,
  consumptionRecorded: recorded,
  cravingsHandled: cravings,
  createdAt: date,
  updatedAt: date,
);
