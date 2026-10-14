enum GoalType { quit, reduce }

enum SpendPeriod {
  weekly(7),
  fortnightly(14),
  monthly(30);

  const SpendPeriod(this.days);
  final int days;
}

String dayKey(DateTime time) {
  final local = time.toLocal();
  return '${local.year.toString().padLeft(4, '0')}-${local.month.toString().padLeft(2, '0')}-${local.day.toString().padLeft(2, '0')}';
}

class UserProfile {
  const UserProfile({
    required this.id,
    required this.goalType,
    required this.onboardingCompleted,
    required this.estimatedPuffsPerDay,
    required this.estimatedSpendCents,
    required this.spendPeriod,
    this.quitStartDate,
    this.reduceTargetPerDay,
    required this.createdAt,
    required this.updatedAt,
  });
  final String id;
  final GoalType goalType;
  final bool onboardingCompleted;
  final int estimatedPuffsPerDay;
  final int estimatedSpendCents;
  final SpendPeriod spendPeriod;
  final DateTime? quitStartDate;
  final int? reduceTargetPerDay;
  final DateTime createdAt;
  final DateTime updatedAt;
  double get dailySpend => estimatedSpendCents / 100 / spendPeriod.days;
}

class OnboardingInput {
  const OnboardingInput({
    required this.goal,
    required this.puffs,
    required this.spendCents,
    required this.period,
    this.quitDate,
    this.reduceTarget,
  });
  final GoalType goal;
  final int puffs;
  final int spendCents;
  final SpendPeriod period;

  /// Null means "now", resolved only when the onboarding is committed.
  final DateTime? quitDate;
  final int? reduceTarget;

  void validate(DateTime now) {
    if (puffs < 1 ||
        puffs > 100000 ||
        spendCents < 0 ||
        spendCents > 100000000 ||
        (goal == GoalType.reduce &&
            (reduceTarget == null ||
                reduceTarget! < 1 ||
                reduceTarget! > puffs)) ||
        (goal == GoalType.quit &&
            quitDate != null &&
            quitDate!.isBefore(now))) {
      throw ArgumentError('Invalid onboarding input');
    }
  }
}

class DailyProgress {
  const DailyProgress({
    required this.date,
    required this.puffCount,
    required this.target,
    required this.completedGoal,
    required this.consumptionRecorded,
    required this.cravingsHandled,
    required this.createdAt,
    required this.updatedAt,
    this.lastPuffAt,
    this.recordedBeforeLastPuff = false,
  });
  final String date;
  final int puffCount;
  final int target;

  /// Provisional until the local calendar day has ended.
  final bool completedGoal;
  final bool consumptionRecorded;
  final int cravingsHandled;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? lastPuffAt;
  final bool recordedBeforeLastPuff;
}

class QuitSession {
  const QuitSession({required this.id, required this.startedAt, this.endedAt});
  final int id;
  final DateTime startedAt;

  /// Closing a session records the exact time of resumed use.
  final DateTime? endedAt;
  Duration durationAt(DateTime now) {
    final end = endedAt ?? now;
    return end.isBefore(startedAt) ? Duration.zero : end.difference(startedAt);
  }
}

enum AppAppearance { system, light, dark }

class AppSettings {
  const AppSettings({
    this.notificationsEnabled = false,
    this.locale = 'pt_BR',
    this.displayName = '',
    this.avatarIndex = 0,
    this.appearance = AppAppearance.system,
  });
  final String displayName;
  final int avatarIndex;
  final AppAppearance appearance;

  static String validatePersonalDetails(String name, int avatar) {
    final trimmed = name.trim();
    if (trimmed.runes.length > 40 ||
        RegExp(r'[\x00-\x1F\x7F]').hasMatch(trimmed) ||
        avatar < 0 ||
        avatar > 3) {
      throw ArgumentError('Invalid local profile details');
    }
    return trimmed;
  }

  final bool notificationsEnabled;
  final String locale;
}

class JourneySnapshot {
  const JourneySnapshot({
    required this.profile,
    required this.days,
    required this.sessions,
    required this.settings,
    this.puffTimes = const [],
  });
  final UserProfile? profile;
  final List<DailyProgress> days;
  final List<QuitSession> sessions;
  final AppSettings settings;

  /// Individual timestamps recorded since schema v5; no reconstructed history.
  final List<DateTime> puffTimes;
  DailyProgress? day(DateTime date) {
    final key = dayKey(date);
    for (final day in days) {
      if (day.date == key) return day;
    }
    return null;
  }

  QuitSession? get activeSession {
    for (final session in sessions.reversed) {
      if (session.endedAt == null) return session;
    }
    return null;
  }

  DailyProgress? get undoableDay {
    final candidates = days.where((day) => day.lastPuffAt != null).toList()
      ..sort((a, b) => b.lastPuffAt!.compareTo(a.lastPuffAt!));
    return candidates.firstOrNull;
  }
}
