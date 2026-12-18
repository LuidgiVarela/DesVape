import '../../../core/l10n/localized_context.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../shared/widgets/metric_card.dart';
import '../domain/quick_context.dart';
import 'context_providers.dart';
import 'quick_context_ui.dart';

class ContextInsightsCard extends ConsumerWidget {
  const ContextInsightsCard({required this.now, super.key});
  final DateTime now;
  @override
  Widget build(BuildContext context, WidgetRef ref) => ref
      .watch(contextDataProvider)
      .when(
        loading: () => const SizedBox.shrink(),
        error: (_, _) => const SizedBox.shrink(),
        data: (data) {
          final insight = ContextInsights(data, now);
          if (!insight.enoughTriggers && !insight.enoughPauses) {
            return const SizedBox.shrink();
          }
          return MetricCard(
            title: context.l10n.yourBreaksAndTriggers,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (insight.enoughTriggers) ...[
                  Text(context.l10n.yourTriggersLastDays),
                  const SizedBox(height: 12),
                  for (final trigger in insight.top)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(triggerLabel(trigger, context.l10n)),
                          ),
                          Text(
                            '${(100 * insight.counts[trigger]! / insight.tagged).round()}%',
                          ),
                        ],
                      ),
                    ),
                  Text(
                    context.l10n.outOfArgEntriesWith(insight.tagged),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  if (insight.dominant != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(
                        context.l10n.argWasYourMostFrequent(
                          triggerLabel(insight.dominant!, context.l10n),
                        ),
                      ),
                    ),
                ],
                if (insight.enoughPauses) ...[
                  if (insight.enoughTriggers) const SizedBox(height: 16),
                  Text(
                    context.l10n.yourCravingEasedInArg(
                      insight.improved,
                      insight.recent.length,
                    ),
                  ),
                  Text(
                    context.l10n.breaksWithBeforeAndAfter,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ],
            ),
          );
        },
      );
}
