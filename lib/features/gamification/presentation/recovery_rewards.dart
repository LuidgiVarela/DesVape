import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../distractions/domain/activity_session.dart';
import '../../journey/presentation/journey_controller.dart';
import '../domain/gamification.dart';
import 'gamification_providers.dart';

/// Capture the account when the activity starts. A late callback must never
/// create an intent for the next account (including a guest signing in).
final recoveryRewardsProvider = Provider((ref) {
  final repo = ref.watch(gamificationRepositoryProvider);
  return RecoveryRewards(ref.watch(clockProvider), (request) async {
    if (repo == null ||
        !ref.mounted ||
        !identical(repo, ref.read(gamificationRepositoryProvider))) {
      return;
    }
    await ref.read(gamificationProvider.notifier).submit(request);
  });
});

typedef CompletionReward = Future<void> Function();

class RecoveryRewards {
  const RecoveryRewards(this._now, this._submit);
  final DateTime Function() _now;
  final Future<void> Function(RewardRequest) _submit;

  CompletionReward pause() => _once(null);

  CompletionReward puzzle(ActivityGame game) => _once(switch (game) {
    ActivityGame.paths => PuzzleGame.paths,
    ActivityGame.shapes => PuzzleGame.shapes,
    ActivityGame.garden => PuzzleGame.garden,
    ActivityGame.details => PuzzleGame.details,
  });

  // One closure per live attempt, retained across builds, timers and retries.
  // Only the first completion creates a UUID. Further sends belong to the outbox.
  CompletionReward _once(PuzzleGame? game) {
    Future<void>? submitted;
    Future<void> send() async {
      try {
        final day = _now().toUtc().toIso8601String().substring(0, 10);
        await _submit(
          game == null
              ? RewardRequest.pause(day)
              : RewardRequest.puzzle(day, game),
        );
      } catch (_) {
        // Recovery never waits for storage, network or a business decision.
        // The controller tracks failure and retains retryable requests.
      }
    }

    return () => submitted ??= send();
  }
}
