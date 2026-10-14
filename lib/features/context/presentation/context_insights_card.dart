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
            title: 'Suas pausas e gatilhos',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (insight.enoughTriggers) ...[
                  const Text('Seus gatilhos • últimos 7 dias'),
                  const SizedBox(height: 12),
                  for (final trigger in insight.top)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        children: [
                          Expanded(child: Text(triggerLabel(trigger))),
                          Text(
                            '${(100 * insight.counts[trigger]! / insight.tagged).round()}%',
                          ),
                        ],
                      ),
                    ),
                  Text(
                    'Dos ${insight.tagged} registros com gatilho informado.',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  if (insight.dominant != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(
                        '${triggerLabel(insight.dominant!)} foi seu gatilho mais frequente nos últimos 7 dias.',
                      ),
                    ),
                ],
                if (insight.enoughPauses) ...[
                  if (insight.enoughTriggers) const SizedBox(height: 16),
                  Text(
                    'Em ${insight.improved} das últimas ${insight.recent.length} pausas, a vontade diminuiu.',
                  ),
                  Text(
                    'Pausas com respostas antes e depois, nos últimos 30 dias.',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ],
            ),
          );
        },
      );
}
