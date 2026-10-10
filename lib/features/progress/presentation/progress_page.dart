import 'package:flutter/material.dart';

import '../../../core/design/app_tokens.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../../../shared/widgets/app_page.dart';
import '../../../shared/widgets/journey_view.dart';
import '../../../shared/widgets/metric_card.dart';
import '../../journey/domain/models.dart';
import '../../journey/domain/progress_calculator.dart';
import '../../journey/presentation/journey_format.dart';

class ProgressPage extends StatelessWidget {
  const ProgressPage({super.key});

  @override
  Widget build(BuildContext context) => JourneyView(
    builder: (context, data, now) {
      final s = AppLocalizations.of(context);
      final profile = data.profile;
      if (profile == null) return const SizedBox.shrink();
      final quit = profile.goalType == GoalType.quit;
      final awards = ProgressCalculator.achievements(data, now);
      final evolution = ProgressCalculator.reductionPercent(data, now);
      final local = now.toLocal();
      return AppPage(
        children: [
          Text(
            s.progressTab,
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: AppSpacing.lg),
          if (quit) ...[
            MetricCard(
              title: s.timeWithoutVape,
              child: Text(
                durationText(s, ProgressCalculator.quitTime(data, now)),
              ),
            ),
            MetricCard(
              title: s.totalQuitTime,
              child: Text(
                durationText(s, ProgressCalculator.totalQuitTime(data, now)),
              ),
            ),
            MetricCard(
              title: s.longestQuitTime,
              child: Text(
                durationText(s, ProgressCalculator.longestQuitTime(data, now)),
              ),
            ),
            Text(s.journeyStart(dateText(profile.quitStartDate!))),
            const SizedBox(height: AppSpacing.lg),
            MetricCard(
              title: s.sessionHistory,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final session in data.sessions.reversed)
                    Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.md),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            session.endedAt == null
                                ? s.activeSession
                                : s.sessionPeriod(
                                    dateText(session.startedAt),
                                    dateText(session.endedAt!),
                                  ),
                          ),
                          Text(durationText(s, session.durationAt(now))),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ] else
            MetricCard(
              title: s.personalProgress,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    s.withinDays(
                      ProgressCalculator.daysWithinTarget(data, now),
                    ),
                  ),
                  Text(
                    s.bestStreak(
                      ProgressCalculator.bestReductionStreak(data, now),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    evolution == null
                        ? s.noCompletedDays
                        : evolution >= 0
                        ? s.evolutionLess(evolution.toStringAsFixed(0))
                        : s.evolutionMore((-evolution).toStringAsFixed(0)),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(s.provisionalHint),
                ],
              ),
            ),
          MetricCard(
            title: s.lastSevenDays,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (var offset = 0; offset < 7; offset++)
                  _DayLine(
                    date: DateTime(local.year, local.month, local.day - offset),
                    data: data,
                    today: offset == 0,
                  ),
                const SizedBox(height: AppSpacing.sm),
                Text(s.historyHint),
              ],
            ),
          ),
          MetricCard(
            title: s.achievementsTitle,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (awards.isEmpty) Text(s.noAchievements),
                for (final award in awards)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: Text(achievementText(s, award)),
                  ),
              ],
            ),
          ),
        ],
      );
    },
  );
}

class _DayLine extends StatelessWidget {
  const _DayLine({required this.date, required this.data, required this.today});
  final DateTime date;
  final JourneySnapshot data;
  final bool today;
  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    final day = data.day(date);
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            dayText(dayKey(date)),
            style: Theme.of(context).textTheme.titleMedium,
          ),
          Text(
            day == null || !day.consumptionRecorded
                ? s.noRecord
                : s.dayRecord(day.puffCount, day.target),
          ),
          if (day?.consumptionRecorded == true)
            Text(
              today
                  ? s.dayInProgress
                  : day!.completedGoal
                  ? s.withinTarget
                  : s.aboveTarget,
            ),
        ],
      ),
    );
  }
}
