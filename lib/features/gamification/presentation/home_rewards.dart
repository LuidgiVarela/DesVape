import '../../../core/l10n/localized_context.dart';

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/design/app_tokens.dart';
import '../../../shared/widgets/metric_card.dart';
import '../domain/gamification.dart';
import 'gamification_providers.dart';
import 'reward_burst.dart';

class MascotHomeRewards extends ConsumerStatefulWidget {
  const MascotHomeRewards({required this.child, super.key});
  final Widget child;

  @override
  ConsumerState<MascotHomeRewards> createState() => _MascotHomeRewardsState();
}

class _MascotHomeRewardsState extends ConsumerState<MascotHomeRewards> {
  int _earned = 0;
  Timer? _hideFeedback;

  void _clearFeedback() {
    _hideFeedback?.cancel();
    _hideFeedback = null;
    _earned = 0;
  }

  void _showFeedbackWhenVisible() {
    if (_earned == 0 ||
        _hideFeedback != null ||
        !TickerMode.valuesOf(context).enabled) {
      return;
    }
    _hideFeedback = Timer(const Duration(seconds: 5), () {
      if (mounted) setState(_clearFeedback);
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!TickerMode.valuesOf(context).enabled) {
      _hideFeedback?.cancel();
      _hideFeedback = null;
    } else {
      _showFeedbackWhenVisible();
    }
  }

  @override
  void dispose() {
    _hideFeedback?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final balance = ref.watch(coinBalanceProvider);
    ref.listen(
      gamificationRepositoryProvider,
      (_, _) => setState(_clearFeedback),
    );
    ref.listen(gamificationProvider.select((state) => state.snapshot), (
      previous,
      next,
    ) {
      if (previous == null || next == null) return;
      if (next.utcDay != previous.utcDay) {
        setState(_clearFeedback);
        return;
      }
      final gained = next.earnedToday - previous.earnedToday;
      if (gained <= 0 || next.revision <= previous.revision) return;
      setState(() => _earned += gained);
      _hideFeedback?.cancel();
      _hideFeedback = null;
      _showFeedbackWhenVisible();
    });

    return Stack(
      alignment: Alignment.center,
      children: [
        SizedBox(
          width: double.infinity,
          child: Center(child: widget.child),
        ),
        if (_earned > 0 && TickerMode.valuesOf(context).enabled)
          Positioned.fill(child: RewardBurst(key: ValueKey(_earned))),
        if (balance != null)
          Positioned(
            top: 0,
            right: 0,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: AppColors.onHero.withValues(alpha: .1),
                borderRadius: BorderRadius.circular(AppRadii.control),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                child: Semantics(
                  liveRegion: _earned > 0,
                  label: _earned > 0
                      ? context.l10n.balanceArgCoinsPlusArg(balance, _earned)
                      : context.l10n.balanceArgCoins(balance),
                  excludeSemantics: true,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.toll_rounded,
                            size: 16,
                            color: AppColors.lime,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            '$balance',
                            style: const TextStyle(
                              color: AppColors.lime,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      if (_earned > 0)
                        TweenAnimationBuilder<double>(
                          key: ValueKey(_earned),
                          tween: Tween(begin: .75, end: 1),
                          duration: MediaQuery.disableAnimationsOf(context)
                              ? Duration.zero
                              : const Duration(milliseconds: 360),
                          curve: Curves.easeOutBack,
                          builder: (_, scale, child) =>
                              Transform.scale(scale: scale, child: child),
                          child: Text(
                            context.l10n.addedCoins(_earned),
                            style: const TextStyle(color: AppColors.onHero),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        Positioned(
          right: 0,
          bottom: 0,
          child: IconButton(
            key: const Key('customizeMascot'),
            tooltip: context.l10n.customizeYourPenguin,
            icon: const Icon(Icons.checkroom_outlined, color: AppColors.onHero),
            style: IconButton.styleFrom(
              backgroundColor: AppColors.onHero.withValues(alpha: .1),
              minimumSize: const Size.square(48),
            ),
            onPressed: () => context.go('/perfil/pinguim'),
          ),
        ),
      ],
    );
  }
}

class DailyMissionsCard extends ConsumerWidget {
  const DailyMissionsCard({required this.now, super.key});
  final DateTime now;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (ref.watch(gamificationRepositoryProvider) == null) {
      return const SizedBox.shrink();
    }
    final state = ref.watch(gamificationProvider);
    final snapshot = state.snapshot;
    final day = now.toUtc().toIso8601String().substring(0, 10);
    if (snapshot == null || day != snapshot.utcDay) {
      return MetricCard(
        title: context.l10n.dailyMissions,
        child: state.issue == null && snapshot == null
            ? LinearProgressIndicator(
                semanticsLabel: context.l10n.loadingMissions,
              )
            : TextButton(
                onPressed: () => ref.read(gamificationProvider.notifier).sync(),
                child: Text(context.l10n.refreshMissions),
              ),
      );
    }
    final puzzle = snapshot.missions
        .where((m) => m.type == MissionType.puzzle)
        .firstOrNull;
    final pause = snapshot.missions
        .where((m) => m.type == MissionType.pause)
        .firstOrNull;
    if (puzzle == null && pause == null) return const SizedBox.shrink();

    final completed =
        (puzzle != null && puzzle.steps > 0 ? 1 : 0) +
        (pause != null && pause.steps > 0 ? 1 : 0);
    final combo = snapshot.dailyComboCoins;
    return MetricCard(
      title: context.l10n.dailyMissions,
      child: Column(
        children: [
          if (puzzle != null)
            _MissionRow(
              context.l10n.solveAPuzzle,
              puzzle.steps,
              puzzle.dailySteps,
              puzzle.coins,
            ),
          if (pause != null)
            _MissionRow(
              context.l10n.completeABreak,
              pause.steps,
              pause.dailySteps,
              pause.coins,
            ),
          if (combo != null && puzzle != null && pause != null)
            _MissionRow(
              context.l10n.doBothActivities,
              completed,
              2,
              completed == 2 ? snapshot.dailyComboEarned : combo,
            ),
          if (state.issue == GamificationIssue.unavailable)
            Text(context.l10n.showingTheLastConfirmedProgress),
        ],
      ),
    );
  }
}

class _MissionRow extends StatelessWidget {
  const _MissionRow(this.label, this.steps, this.target, this.coins);
  final String label;
  final int steps, target, coins;

  @override
  Widget build(BuildContext context) {
    final done = steps >= target;
    final status = done
        ? context.l10n.complete
        : context.l10n.missionProgress(steps, target);
    final reward = coins > 0 ? '+$coins' : '0';
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Semantics(
        excludeSemantics: true,
        label: '$label, $status, ${context.l10n.coinCount(coins)}',
        child: Row(
          children: [
            Icon(
              done ? Icons.check_circle_rounded : Icons.radio_button_unchecked,
              size: 18,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(width: 8),
            Expanded(child: Text(label, style: theme.textTheme.bodyMedium)),
            const SizedBox(width: 6),
            Text('$status · $reward', style: theme.textTheme.labelMedium),
            const SizedBox(width: 4),
            Icon(
              Icons.toll_rounded,
              size: 14,
              color: theme.colorScheme.primary,
            ),
          ],
        ),
      ),
    );
  }
}
