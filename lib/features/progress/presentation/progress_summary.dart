import 'package:flutter/material.dart';

import '../../../core/l10n/generated/app_localizations.dart';
import '../../journey/domain/models.dart';
import '../../journey/domain/progress_calculator.dart';
import '../../journey/presentation/journey_format.dart';

class ProgressSummary extends StatelessWidget {
  const ProgressSummary({required this.data, required this.now, super.key});
  final JourneySnapshot data;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    final quit = data.profile!.goalType == GoalType.quit;
    final items = [
      (
        s.shortBestLabel,
        quit
            ? compactDurationText(
                s,
                ProgressCalculator.longestQuitTime(data, now),
              )
            : s.shortDays(ProgressCalculator.bestReductionStreak(data, now)),
        Icons.workspace_premium_outlined,
      ),
      if (quit)
        (
          s.shortTotalLabel,
          compactDurationText(s, ProgressCalculator.totalQuitTime(data, now)),
          Icons.schedule_rounded,
        ),
      (
        s.totalCravingsLabel,
        '${data.days.fold<int>(0, (sum, day) => sum + day.cravingsHandled)}',
        Icons.air_rounded,
      ),
    ];
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final columns = MediaQuery.textScalerOf(context).scale(14) > 22
              ? 1
              : constraints.maxWidth > 440
              ? items.length
              : 2;
          final width = (constraints.maxWidth - (columns - 1) * 10) / columns;
          return Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              for (final item in items)
                SizedBox(
                  width: width,
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surface,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          item.$3,
                          size: 18,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          item.$2,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          item.$1,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
