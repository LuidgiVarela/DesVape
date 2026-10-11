import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/generated/app_localizations.dart';
import '../../../shared/widgets/app_page.dart';
import '../../../shared/widgets/journey_visuals.dart';

class CravingHubPage extends StatelessWidget {
  const CravingHubPage({super.key});
  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(s.appName)),
      body: AppPage(
        children: [
          PageHeading(title: s.supportHeading),
          Text(s.supportSubtitle),
          const SizedBox(height: 28),
          for (final option in [
            ('respirar', s.breathingOption, s.breathingHint, Icons.air_rounded),
            ('distrair', s.puzzleOption, s.puzzleHint, Icons.grid_view_rounded),
            (
              'encaixar',
              s.blockOption,
              s.blockOptionHint,
              Icons.dashboard_customize_outlined,
            ),
          ]) ...[
            OutlinedButton(
              key: Key('support-${option.$1}'),
              onPressed: () => context.push('/vontade/${option.$1}'),
              style: OutlinedButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.surface,
                side: BorderSide.none,
                padding: const EdgeInsets.all(20),
                alignment: Alignment.centerLeft,
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.primaryContainer,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Icon(option.$4, size: 26),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          option.$2,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          option.$3,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Icon(Icons.arrow_forward_rounded, size: 18),
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],
          TextButton(
            onPressed: () => context.go('/hoje'),
            child: Text(s.leavePause),
          ),
        ],
      ),
    );
  }
}
