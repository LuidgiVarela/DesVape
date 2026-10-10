import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/design/app_tokens.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../../../shared/widgets/app_page.dart';
import '../../../shared/widgets/async_action_button.dart';
import '../../../shared/widgets/journey_view.dart';
import '../../../shared/widgets/metric_card.dart';
import '../../journey/domain/models.dart';
import '../../journey/domain/progress_calculator.dart';
import '../../journey/presentation/journey_controller.dart';
import '../../journey/presentation/journey_format.dart';

class TodayPage extends ConsumerWidget {
  const TodayPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => JourneyView(
    builder: (context, data, now) {
      final s = AppLocalizations.of(context);
      final profile = data.profile;
      if (profile == null) return const SizedBox.shrink();
      final today = data.day(now);
      final count = today?.puffCount ?? 0;
      final target = profile.reduceTargetPerDay ?? 0;
      final controller = ref.read(journeyProvider.notifier);
      final quit = profile.goalType == GoalType.quit;
      final started = quit && !now.isBefore(data.activeSession!.startedAt);
      final best = ProgressCalculator.longestQuitTime(data, now).inDays;
      final next = [1, 3, 7, 14, 30].where((d) => d > best).firstOrNull;
      return AppPage(
        children: [
          Text(s.appName, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: AppSpacing.lg),
          Text(
            s.todayHeading,
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: AppSpacing.lg),
          if (!quit) ...[
            MetricCard(
              title: s.goalTitle,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    s.puffCounter(count, target),
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  LinearProgressIndicator(
                    value: ProgressCalculator.usedFraction(count, target),
                    semanticsLabel: s.puffCounter(count, target),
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
                  if (today?.consumptionRecorded != true) ...[
                    const SizedBox(height: AppSpacing.sm),
                    Text(s.zeroHint),
                  ],
                ],
              ),
            ),
          ] else ...[
            MetricCard(
              title: s.timeWithoutVape,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    started
                        ? durationText(
                            s,
                            ProgressCalculator.quitTime(data, now),
                          )
                        : s.scheduledStart(
                            dateText(data.activeSession!.startedAt),
                          ),
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    s.startDateLabel(dateText(data.activeSession!.startedAt)),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    next == null ? s.allMilestones : s.nextQuitMilestone(next),
                  ),
                ],
              ),
            ),
            MetricCard(
              title: s.estimatedAvoided,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    moneyText(ProgressCalculator.estimatedAvoided(data, now)),
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(s.moneyExplanation),
                ],
              ),
            ),
          ],
          AsyncActionButton(
            key: const Key('recordPuff'),
            label: s.recordPuff,
            action: () async {
              if (quit) {
                final confirmed = await showDialog<bool>(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: Text(s.relapseTitle),
                    content: Text(started ? s.relapseBody : s.beforeStartUse),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context, false),
                        child: Text(s.cancelButton),
                      ),
                      FilledButton(
                        onPressed: () => Navigator.pop(context, true),
                        child: Text(started ? s.relapseConfirm : s.recordPuff),
                      ),
                    ],
                  ),
                );
                if (confirmed != true) return false;
              }
              return controller.recordPuff();
            },
          ),
          if (data.undoableDay != null)
            AsyncActionButton(
              key: const Key('undoPuff'),
              label: s.undoPuff(dayText(data.undoableDay!.date)),
              secondary: true,
              action: controller.undoPuff,
            ),
          if (!quit) ...[
            AsyncActionButton(
              label: s.confirmDay,
              secondary: true,
              action: controller.confirmToday,
              onSuccess: () =>
                  ScaffoldMessenger.of(context)
                      .showSnackBar(SnackBar(content: Text(s.confirmedDay))),
            ),
            Text(s.provisionalHint),
          ],
          const SizedBox(height: AppSpacing.lg),
          OutlinedButton.icon(
            onPressed: () => context.push('/vontade'),
            icon: const Icon(Icons.spa_outlined),
            label: Text(s.cravingTitle),
          ),
          const SizedBox(height: AppSpacing.lg),
          MetricCard(
            title: s.personalProgress,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (!quit)
                  Text(
                    s.withinDays(
                      ProgressCalculator.daysWithinTarget(data, now),
                    ),
                  ),
                if (!quit)
                  Text(
                    s.bestStreak(
                      ProgressCalculator.bestReductionStreak(data, now),
                    ),
                  ),
                Text(s.cravingsToday(today?.cravingsHandled ?? 0)),
              ],
            ),
          ),
        ],
      );
    },
  );
}
