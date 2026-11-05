import '../../journey/domain/models.dart';
import '../../journey/domain/progress_calculator.dart';

enum MascotMood { calm, bright, support, celebration }

enum MascotEvent { tap, puff, craving, phase, milestone }

/// Presentation only. Never changes targets, streaks or achievement rules.
abstract final class MascotState {
  static const recentPuffWindow = Duration(minutes: 5);

  static MascotMood context(JourneySnapshot data, DateTime now) {
    final profile = data.profile;
    if (profile == null) return MascotMood.calm;
    // Brief visual recovery, not a failed-day classification. An undone puff
    // disappears from the source data; future timestamps never activate it.
    final recentPuff = data.days.any((day) {
      final at = day.lastPuffAt;
      if (at == null || day.puffCount == 0) return false;
      final elapsed = now.difference(at);
      return !elapsed.isNegative && elapsed < recentPuffWindow;
    });
    if (recentPuff) return MascotMood.support;
    if (profile.goalType == GoalType.quit) {
      final active = data.activeSession;
      if (active == null || now.isBefore(active.startedAt)) {
        return MascotMood.calm;
      }
      final elapsed = now.difference(active.startedAt);
      final resumed = data.sessions.any((s) => s.endedAt == active.startedAt);
      if (resumed && elapsed < const Duration(hours: 2)) {
        return MascotMood.support;
      }
      return elapsed >= const Duration(hours: 6)
          ? MascotMood.bright
          : MascotMood.calm;
    }
    final day = data.day(now);
    final target = profile.reduceTargetPerDay;
    if (day == null || !day.consumptionRecorded || target == null) {
      return MascotMood.calm;
    }
    // One tap is not a negative mood. Context is the daily target and baseline.
    if (day.puffCount > target && day.puffCount >= 2) return MascotMood.support;
    // Do not call a nearly empty morning a successful full day.
    if (now.toLocal().hour >= 18 &&
        day.puffCount <= target * .75 &&
        day.puffCount <= profile.estimatedPuffsPerDay * .8) {
      return MascotMood.bright;
    }
    return MascotMood.calm;
  }

  static int milestones(JourneySnapshot data, DateTime now) =>
      ProgressCalculator.achievements(data, now)
          .where(
            (id) =>
                id != 'first_record' &&
                id != 'first_craving' &&
                id != 'ten_cravings',
          )
          .length;

  static MascotMood during(
    MascotMood contextual,
    MascotEvent event,
    Duration elapsed,
  ) =>
      {
            MascotEvent.craving,
            MascotEvent.phase,
            MascotEvent.milestone,
          }.contains(event) &&
          elapsed < const Duration(milliseconds: 2400)
      ? MascotMood.celebration
      : contextual;
}

class MascotReaction {
  const MascotReaction(this.clip, this.sound);
  final String clip, sound;
}

/// Local round-robin gives variety without repeat rewards or random incentives.
class MascotReactionSelector {
  int _tap = 0;
  String? _lastSound;
  MascotReaction select(MascotEvent event) {
    final result = switch (event) {
      MascotEvent.tap => const [
        MascotReaction('Hop', 'happy1'),
        MascotReaction('Curious', 'curious'),
        MascotReaction('Wave', 'happy2'),
        MascotReaction('Curious', 'calm'),
      ][_tap++ % 4],
      MascotEvent.puff => const MascotReaction('Attention', 'attention'),
      MascotEvent.craving => const MascotReaction('Craving', 'happy2'),
      MascotEvent.phase => const MascotReaction('Celebrate', 'celebrate'),
      MascotEvent.milestone => const MascotReaction('Celebrate', 'curious'),
    };
    if (event == MascotEvent.tap && result.sound == _lastSound) {
      return select(event);
    }
    _lastSound = result.sound;
    return result;
  }
}
