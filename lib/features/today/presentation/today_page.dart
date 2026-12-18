import 'package:flutter/material.dart';

import '../../context/presentation/quick_context_ui.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/design/app_tokens.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../../../shared/widgets/app_page.dart';
import '../../../shared/widgets/async_action_button.dart';
import '../../../shared/widgets/journey_view.dart';
import '../../../shared/widgets/metric_card.dart';
import '../../../shared/widgets/journey_visuals.dart';
import '../../../shared/widgets/app_sheet.dart';
import '../../journey/domain/models.dart';
import '../../journey/domain/progress_calculator.dart';
import '../../journey/presentation/journey_controller.dart';
import '../../journey/presentation/journey_format.dart';
import '../../journey/presentation/journey_guidance.dart';
import '../../../shared/widgets/mascot_view.dart';
import '../../plans/presentation/plus_invitation.dart';
import '../../profile/presentation/support_preferences_provider.dart';
import '../../mascot/domain/mascot_state.dart';
import '../../gamification/presentation/gamification_providers.dart';
import '../../gamification/presentation/home_rewards.dart';

class TodayPage extends ConsumerStatefulWidget {
  const TodayPage({super.key});

  @override
  ConsumerState<TodayPage> createState() => _TodayPageState();
}

class _TodayPageState extends ConsumerState<TodayPage> {
  int _puffReaction = 0;

  @override
  Widget build(BuildContext context) => JourneyView(
    builder: (context, data, now) {
      final s = AppLocalizations.of(context);
      final profile = data.profile;
      if (profile == null) return const SizedBox.shrink();
      final today = data.day(now);
      final count = today?.puffCount ?? 0;
      final target = profile.reduceTargetPerDay ?? 0;
      final controller = ref.read(journeyProvider.notifier);
      final equipment =
          ref.watch(equippedItemsProvider) ?? const <String, String>{};
      final quit = profile.goalType == GoalType.quit;
      final started = quit && !now.isBefore(data.activeSession!.startedAt);
      final best = ProgressCalculator.longestQuitTime(data, now).inDays;
      final next = [1, 3, 7, 14, 30].where((d) => d > best).firstOrNull;
      final elapsed = ProgressCalculator.quitTime(data, now);
      final focus = switch (journeyFocus(data, now)) {
        JourneyFocus.scheduled => s.focusScheduled,
        JourneyFocus.firstHour => s.focusFirstHour,
        JourneyFocus.pause => s.focusPause,
        JourneyFocus.observe => s.focusObserve,
        JourneyFocus.continueGently => s.focusContinue,
      };
      return AppPage(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: PageHeading(title: s.todayHeading, eyebrow: s.appName),
              ),
              const SizedBox(width: 8),
              const PlusInvitation(),
            ],
          ),
          if (!quit) ...[
            HeroPanel(
              label: s.goalTitle,
              visual: MascotHomeRewards(
                child: MascotView(
                  equipment: equipment,
                  size: 208,
                  interactive: true,
                  mood: MascotState.context(data, now),
                  milestones: MascotState.milestones(data, now),
                  soundEnabled:
                      ref
                          .watch(supportPreferencesProvider)
                          .value
                          ?.soundEnabled ??
                      false,
                  attention: _puffReaction,
                  reaction: today?.cravingsHandled ?? 0,
                ),
              ),
              value: s.puffCounter(count, target),
              icon: Icons.track_changes_rounded,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ProgressTrack(
                    dark: true,
                    value: ProgressCalculator.usedFraction(count, target),
                    label: s.puffCounter(count, target),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    count > target
                        ? s.overTarget
                        : s.remainingPuffs(
                            ProgressCalculator.remaining(count, target),
                          ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    s.baselineComparison(
                      ProgressCalculator.baselinePercent(
                        count,
                        profile.estimatedPuffsPerDay,
                      ).toStringAsFixed(0),
                    ),
                  ),
                ],
              ),
            ),
          ] else ...[
            HeroPanel(
              label: s.timeWithoutVape,
              visual: MascotHomeRewards(
                child: MascotView(
                  equipment: equipment,
                  size: 208,
                  interactive: true,
                  mood: MascotState.context(data, now),
                  milestones: MascotState.milestones(data, now),
                  soundEnabled:
                      ref
                          .watch(supportPreferencesProvider)
                          .value
                          ?.soundEnabled ??
                      false,
                  attention: _puffReaction,
                  reaction: today?.cravingsHandled ?? 0,
                ),
              ),
              value: started
                  ? compactDurationText(s, elapsed)
                  : s.scheduledStart(
                      dateText(data.activeSession!.startedAt, s.localeName),
                    ),
              detail: started ? durationDetail(elapsed) : null,
              icon: Icons.timelapse_rounded,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.workspace_premium_outlined,
                        size: 18,
                        color: AppColors.supportWarm,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          next == null
                              ? s.allMilestones
                              : s.nextQuitMilestone(next),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ProgressTrack(
                    dark: true,
                    value: next == null
                        ? 1
                        : (ProgressCalculator.quitTime(data, now).inMinutes /
                                  (next * 1440))
                              .clamp(0.0, 1.0),
                    label: next == null
                        ? s.allMilestones
                        : s.nextQuitMilestone(next),
                  ),
                  const SizedBox(height: 10),
                  if (next != null)
                    Text(
                      s.milestoneRemaining(
                        compactDurationText(s, Duration(days: next) - elapsed),
                      ),
                    ),
                  const SizedBox(height: 8),
                  Text(
                    s.startDateLabel(
                      dateText(data.activeSession!.startedAt, s.localeName),
                    ),
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.onHeroMuted,
                    ),
                  ),
                ],
              ),
            ),
          ],
          Padding(
            padding: const EdgeInsets.only(bottom: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  s.focusTitle,
                  style: Theme.of(context).textTheme.labelLarge
                      ?.copyWith(color: Theme.of(context).colorScheme.primary),
                ),
                const SizedBox(height: 6),
                Text(focus, style: Theme.of(context).textTheme.titleMedium),
              ],
            ),
          ),
          if (quit) ...[
            FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.supportWarm,
                foregroundColor: AppColors.onSupportWarm,
              ),
              onPressed: () => context.push('/vontade'),
              icon: const Icon(Icons.air_rounded),
              label: Text(s.cravingTitle),
            ),
            const SizedBox(height: AppSpacing.md),
          ],
          AsyncActionButton(
            key: const Key('recordPuff'),
            label: s.recordPuff,
            tonal: true,
            secondary: quit,
            action: () async {
              if (quit) {
                final confirmed = await showAppSheet(
                  context,
                  title: s.relapseTitle,
                  body: started ? s.relapseBody : s.beforeStartUse,
                  confirmLabel: started ? s.relapseConfirm : s.recordPuff,
                  closeLabel: s.cancelButton,
                );
                if (confirmed != true) return false;
              }
              final saved = await controller.recordPuff();
              if (saved && mounted) setState(() => _puffReaction++);
              if (saved && context.mounted) await askPuffTrigger(context, ref);
              return saved;
            },
          ),
          if (data.undoableDay != null)
            AsyncActionButton(
              key: const Key('undoPuff'),
              label: s.undoPuff(dayText(data.undoableDay!.date, s.localeName)),
              tertiary: true,
              secondary: true,
              action: controller.undoPuff,
            ),
          if (!quit) ...[
            FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.supportWarm,
                foregroundColor: AppColors.onSupportWarm,
              ),
              onPressed: () => context.push('/vontade'),
              icon: const Icon(Icons.air_rounded),
              label: Text(s.cravingTitle),
            ),
            const SizedBox(height: AppSpacing.lg),
            if (today?.consumptionRecorded != true)
              Text(s.zeroHint, style: Theme.of(context).textTheme.bodySmall),
            AsyncActionButton(
              label: s.confirmDay,
              secondary: true,
              action: controller.confirmToday,
              onSuccess: () =>
                  ScaffoldMessenger.of(context)
                      .showSnackBar(SnackBar(content: Text(s.confirmedDay))),
            ),
            Text(
              s.provisionalHint,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
          const SizedBox(height: AppSpacing.lg),
          DailyMissionsCard(now: now),
          MetricCard(
            title: s.personalProgress,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (!quit)
                  DetailRow(
                    icon: Icons.check_circle_outline_rounded,
                    label: s.withinDays(
                      ProgressCalculator.daysWithinTarget(data, now),
                    ),
                  ),
                if (!quit)
                  DetailRow(
                    icon: Icons.auto_awesome_outlined,
                    label: s.bestStreak(
                      ProgressCalculator.bestReductionStreak(data, now),
                    ),
                  ),
                DetailRow(
                  icon: Icons.air_rounded,
                  label: s.cravingsToday(today?.cravingsHandled ?? 0),
                ),
              ],
            ),
          ),
        ],
      );
    },
  );
}
