import 'package:flutter/material.dart';

import '../../context/presentation/context_insights_card.dart';

import '../../../core/l10n/generated/app_localizations.dart';
import '../../../shared/widgets/app_page.dart';
import '../../../shared/widgets/journey_view.dart';
import '../../../shared/widgets/journey_visuals.dart';
import '../../journey/domain/models.dart';
import '../../journey/domain/progress_calculator.dart';
import '../../journey/presentation/journey_format.dart';
import 'history_charts.dart';
import 'progress_summary.dart';
import 'puff_timing_card.dart';
import '../domain/puff_trend.dart';
import 'session_timeline.dart';
import '../domain/journey_evolution.dart';
import 'journey_evolution_card.dart';
import '../../../shared/widgets/app_sheet.dart';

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
      final trend = recentPuffTrend(data, now);
      return AppPage(
        children: [
          PageHeading(title: s.progressTab),
          Padding(
            padding: const EdgeInsets.only(bottom: 24),
            child: Text(switch (trend) {
              PuffTrend.less => s.recentPuffsLess,
              PuffTrend.more => s.recentPuffsMore,
              PuffTrend.steady => s.recentPuffsSteady,
              null => s.progressRecentSummary,
            }, style: Theme.of(context).textTheme.bodyLarge),
          ),
          JourneyEvolutionCard(
            evolution: JourneyEvolution.calculate(data, now),
          ),
          HistoryCharts(data: data, now: now, showMap: false),
          ProgressSummary(data: data, now: now),
          PuffTimingCard(timestamps: data.puffTimes),
          ContextInsightsCard(now: now),
          HistoryCharts(data: data, now: now, showWeek: false),
          if (quit) SessionTimeline(sessions: data.sessions, now: now),
          if (awards.isNotEmpty)
            ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: ColoredBox(
                color: Theme.of(context).colorScheme.surface,
                child: ExpansionTile(
                  key: const Key('achievements'),
                  shape: const Border(),
                  collapsedShape: const Border(),
                  title: Text(s.achievementsTitle),
                  subtitle: Text(
                    '${awards.length}',
                    style: Theme.of(context).textTheme.labelLarge,
                  ),
                  childrenPadding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                  children: [
                    for (final award in awards)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Row(
                          children: [
                            Icon(
                              Icons.check_rounded,
                              color: Theme.of(context).colorScheme.primary,
                              size: 18,
                            ),
                            const SizedBox(width: 12),
                            Expanded(child: Text(achievementText(s, award))),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
          if (quit)
            TextButton.icon(
              onPressed: () => showAppSheet(
                context,
                title: s.estimatedAvoided,
                body: s.moneyExplanation,
                closeLabel: s.backButton,
              ),
              icon: const Icon(Icons.info_outline_rounded, size: 16),
              label: Text(
                '${s.estimatedAvoided}: ${moneyText(ProgressCalculator.estimatedAvoided(data, now), s.localeName)}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
        ],
      );
    },
  );
}
