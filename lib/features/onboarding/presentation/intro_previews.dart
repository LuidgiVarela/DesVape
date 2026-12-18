import '../../../core/l10n/catalog_labels.dart';
import '../../../core/l10n/localized_context.dart';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/design/app_tokens.dart';
import '../../distractions/presentation/paths_puzzle.dart';
import '../../gamification/domain/gamification.dart';
import '../../gamification/presentation/gamification_providers.dart';
import '../../journey/domain/models.dart';
import '../data/onboarding_draft.dart';
import 'companion_landscape.dart';

class ToolsPreview extends StatefulWidget {
  const ToolsPreview({super.key, required this.tool, required this.onChanged});
  final IntroTool tool;
  final ValueChanged<IntroTool> onChanged;

  @override
  State<ToolsPreview> createState() => _ToolsPreviewState();
}

class _ToolsPreviewState extends State<ToolsPreview> {
  bool solved = false;
  int cycle = 0;

  @override
  Widget build(BuildContext context) {
    final breathing = widget.tool == IntroTool.breathing;
    final reduced = MediaQuery.disableAnimationsOf(context);
    final c = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SegmentedButton<IntroTool>(
          showSelectedIcon: false,
          segments: [
            ButtonSegment(
              value: IntroTool.puzzle,
              label: Text(context.l10n.puzzle),
            ),
            ButtonSegment(
              value: IntroTool.breathing,
              label: Text(context.l10n.breathing),
            ),
          ],
          selected: {widget.tool},
          onSelectionChanged: (selection) {
            setState(() => solved = false);
            widget.onChanged(selection.single);
          },
        ),
        const SizedBox(height: 18),
        if (breathing) ...[
          Text(context.l10n.duringTheGuidedBreakThe),
          const SizedBox(height: 16),
          Center(
            child: TweenAnimationBuilder<double>(
              key: ValueKey(cycle),
              tween: Tween(begin: 0, end: 1),
              duration: reduced ? Duration.zero : const Duration(seconds: 6),
              builder: (_, t, _) {
                final wave = 1 - (2 * t - 1).abs();
                return SizedBox.square(
                  dimension: 216,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      for (final i in [2, 1, 0])
                        Container(
                          width: 140 + wave * 38 + i * 18,
                          height: 140 + wave * 38 + i * 18,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: i == 0
                                ? c.primary
                                : c.primary.withValues(alpha: .11),
                          ),
                        ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 41),
                        child: Text(
                          reduced
                              ? context.l10n.atYourOwnPace
                              : t == 1
                              ? context.l10n.wellDone
                              : t < .5
                              ? context.l10n.breatheIn240
                              : context.l10n.breatheOut241,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: c.onPrimary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          if (!reduced)
            TextButton.icon(
              icon: const Icon(Icons.replay_rounded),
              onPressed: () => setState(() => cycle++),
              label: Text(context.l10n.replayPreview),
            ),
        ] else ...[
          Text(
            solved
                ? context.l10n.pathCompleteInYourJourney
                : context.l10n.turnTheMiddlePieceTo,
          ),
          const SizedBox(height: 16),
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 310),
              child: PathsPuzzle(
                level: 0,
                onSolved: () => setState(() => solved = true),
              ),
            ),
          ),
        ],
        const SizedBox(height: 12),
        Text(
          context.l10n.optionalPreviewItDoesNot,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodySmall
              ?.copyWith(color: c.onSurfaceVariant),
        ),
      ],
    );
  }
}

class RewardPreview extends ConsumerStatefulWidget {
  const RewardPreview({
    super.key,
    required this.draft,
    required this.onTryAccessory,
  });
  final OnboardingDraft draft;
  final ValueChanged<IntroCosmetic> onTryAccessory;
  @override
  ConsumerState<RewardPreview> createState() => _RewardPreviewState();
}

class _RewardPreviewState extends ConsumerState<RewardPreview> {
  int reaction = 0;

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    final reduced = MediaQuery.disableAnimationsOf(context);
    final equipment = widget.draft.equipment;
    final missions = ref.watch(dailyMissionsProvider);
    final puzzle = missions
        ?.where((m) => m.type == MissionType.puzzle)
        .firstOrNull;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CompanionLandscape(equipment: equipment, reaction: reaction),
        const SizedBox(height: 12),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 9,
          runSpacing: 8,
          children: [
            for (final item in IntroCosmetic.values)
              Semantics(
                button: true,
                label: accessoryLabel(context.l10n, item.id, item.label),
                selected: equipment[item.slot] == item.id,
                child: InkWell(
                  borderRadius: BorderRadius.circular(19),
                  onTap: () {
                    if (!reduced) HapticFeedback.selectionClick();
                    widget.onTryAccessory(item);
                    setState(() => reaction++);
                  },
                  child: AnimatedContainer(
                    duration: reduced
                        ? Duration.zero
                        : const Duration(milliseconds: 180),
                    width: 62,
                    height: 62,
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      color: c.surface,
                      borderRadius: BorderRadius.circular(19),
                      border: Border.all(
                        color: equipment[item.slot] == item.id
                            ? c.primary
                            : c.outlineVariant,
                        width: equipment[item.slot] == item.id ? 2.5 : 1,
                      ),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: Image.asset(
                        'assets/mascot3d/cosmetics/${item.id}.png',
                        fit: BoxFit.cover,
                        excludeFromSemantics: true,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 20),
        Container(
          decoration: BoxDecoration(
            color: c.surface,
            borderRadius: BorderRadius.circular(22),
          ),
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              TweenAnimationBuilder<double>(
                duration: reduced
                    ? Duration.zero
                    : const Duration(milliseconds: 720),
                tween: Tween(begin: .6, end: 1),
                curve: Curves.easeOutBack,
                builder: (_, value, child) =>
                    Transform.scale(scale: value, child: child),
                child: const CircleAvatar(
                  backgroundColor: AppColors.lime,
                  child: Icon(
                    Icons.monetization_on_rounded,
                    color: AppColors.amber,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.l10n.dailyMissions,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    Text(
                      puzzle != null && puzzle.dailySteps == 1
                          ? context.l10n.solvingAPuzzleEarnsArg(puzzle.coins)
                          : context.l10n.solvePuzzlesAndTakeBreaks,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Text(
          context.l10n.feelFreeToTryThings,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodySmall
              ?.copyWith(color: c.onSurfaceVariant),
        ),
      ],
    );
  }
}

class PlanPreview extends StatelessWidget {
  const PlanPreview({super.key, required this.draft});
  final OnboardingDraft draft;
  @override
  Widget build(BuildContext context) {
    final reduce = draft.goal == GoalType.reduce;
    final delta = draft.baseline - draft.limit;
    final text = Theme.of(context).textTheme;
    final progress = reduce && draft.validTarget
        ? draft.limit / draft.baseline
        : 1.0;
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xff295d55), AppColors.hero],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                reduce ? Icons.trending_down_rounded : Icons.timelapse_rounded,
                color: AppColors.lime,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  reduce
                      ? context.l10n.yourDailyTarget
                      : context.l10n.yourVapeFreeTime,
                  style: text.titleMedium?.copyWith(color: AppColors.onHero),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (reduce) ...[
            Text(
              draft.validTarget
                  ? '${draft.baseline} → ${draft.limit}'
                  : '${draft.baseline} → …',
              style: text.headlineMedium?.copyWith(color: AppColors.onHero),
            ),
            const SizedBox(height: 12),
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 1, end: progress),
              duration: MediaQuery.disableAnimationsOf(context)
                  ? Duration.zero
                  : const Duration(milliseconds: 440),
              builder: (_, value, _) => LinearProgressIndicator(
                minHeight: 9,
                borderRadius: BorderRadius.circular(12),
                color: AppColors.lime,
                backgroundColor: Colors.white24,
                value: value,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              draft.validTarget && delta > 0
                  ? context.l10n.aimForArgFewerPuffs(
                      context.l10n.previewPuffCount(delta),
                    )
                  : context.l10n.adjustThePuffLimitBelow,
              style: const TextStyle(color: AppColors.onHeroMuted),
            ),
          ] else ...[
            Text(
              context.l10n.whenYouFinish,
              style: text.headlineMedium?.copyWith(color: AppColors.onHero),
            ),
            const SizedBox(height: 10),
            Text(
              context.l10n.yourTimerStartsWhenYou,
              style: text.bodyMedium?.copyWith(color: AppColors.onHero),
            ),
          ],
        ],
      ),
    );
  }
}
