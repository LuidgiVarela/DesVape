import 'package:drift/drift.dart';

import '../domain/models.dart';

DateTime instant(int value) =>
    DateTime.fromMicrosecondsSinceEpoch(value, isUtc: true);

UserProfile profileFromRow(QueryRow row) => UserProfile(
  id: row.read<String>('id'),
  goalType: GoalType.values.byName(row.read<String>('goal_type')),
  onboardingCompleted: row.read<int>('onboarding_completed') == 1,
  estimatedPuffsPerDay: row.read<int>('estimated_puffs'),
  estimatedSpendCents: row.read<int>('spend_cents'),
  spendPeriod: SpendPeriod.values.byName(row.read<String>('spend_period')),
  quitStartDate: row.readNullable<int>('quit_start') == null
      ? null
      : instant(row.read<int>('quit_start')),
  reduceTargetPerDay: row.readNullable<int>('reduce_target'),
  createdAt: instant(row.read<int>('created_at')),
  updatedAt: instant(row.read<int>('updated_at')),
);

DailyProgress dayFromRow(QueryRow row) => DailyProgress(
  date: row.read<String>('date'),
  puffCount: row.read<int>('puff_count'),
  target: row.read<int>('target'),
  completedGoal: row.read<int>('completed_goal') == 1,
  consumptionRecorded: row.read<int>('consumption_recorded') == 1,
  cravingsHandled: row.read<int>('cravings_handled'),
  createdAt: instant(row.read<int>('created_at')),
  updatedAt: instant(row.read<int>('updated_at')),
  lastPuffAt: row.readNullable<int>('last_puff_at') == null
      ? null
      : instant(row.read<int>('last_puff_at')),
  recordedBeforeLastPuff: row.read<int>('recorded_before_last_puff') == 1,
);

QuitSession sessionFromRow(QueryRow row) => QuitSession(
  id: row.read<int>('id'),
  startedAt: instant(row.read<int>('started_at')),
  endedAt: row.readNullable<int>('ended_at') == null
      ? null
      : instant(row.read<int>('ended_at')),
);
