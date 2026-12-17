import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/generated/app_localizations.dart';
import '../../../shared/widgets/app_page.dart';
import '../../../shared/widgets/journey_visuals.dart';
import '../../distractions/domain/activity_session.dart';
import '../../distractions/presentation/activity_providers.dart';
import '../../distractions/presentation/game_catalog.dart';
import '../../context/presentation/quick_context_ui.dart';

class CravingHubPage extends ConsumerStatefulWidget {
  const CravingHubPage({super.key});
  @override
  ConsumerState<CravingHubPage> createState() => _CravingHubPageState();
}

class _CravingHubPageState extends ConsumerState<CravingHubPage> {
  bool _ready = false, _failed = false;
  @override
  void initState() {
    super.initState();
    Future.microtask(_prepare);
  }

  Future<void> _prepare() async {
    try {
      final session = await ref.read(activitySessionProvider.notifier).ensure();
      if (mounted) await askIntensityBefore(context, ref, session.id);
      if (mounted) {
        setState(() {
          _ready = true;
          _failed = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context),
        theme = Theme.of(context),
        c = theme.colorScheme;
    final progress = ref.watch(activityProgressProvider);
    return PopScope(
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) ref.read(activitySessionProvider.notifier).abandon();
      },
      child: Scaffold(
        appBar: AppBar(
          leading: BackButton(
            onPressed: () {
              if (context.canPop()) {
                context.pop();
              } else {
                ref.read(activitySessionProvider.notifier).abandon();
                context.go('/hoje');
              }
            },
          ),
          title: Text(s.appName),
        ),
        body: AppPage(
          children: [
            PageHeading(title: s.activityHubTitle),
            Text(s.activityHubSubtitle, style: theme.textTheme.bodyLarge),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: c.primaryContainer,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.air_rounded,
                    color: c.onPrimaryContainer,
                    size: 32,
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          s.activityShortSession,
                          style: theme.textTheme.titleLarge?.copyWith(
                            color: c.onPrimaryContainer,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          s.activityDuration,
                          style: TextStyle(color: c.onPrimaryContainer),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            if (_failed)
              TextButton(onPressed: _prepare, child: Text(s.activityRetry)),
            OutlinedButton.icon(
              onPressed: _ready ? () => openCravingReasons(context, ref) : null,
              icon: const Icon(Icons.favorite_border_rounded),
              label: Text(s.rememberYourReasons),
            ),
            const SizedBox(height: 16),
            ...progress.when(
              loading: () => [const Center(child: CircularProgressIndicator())],
              error: (_, _) => [
                TextButton(
                  onPressed: () => ref.invalidate(activityProgressProvider),
                  child: Text(s.activityRetry),
                ),
              ],
              data: (data) => [
                for (final game in ActivityGame.values) ...[
                  Material(
                    color: c.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(24),
                    child: InkWell(
                      key: Key('support-${gameRoute(game).split('/').last}'),
                      borderRadius: BorderRadius.circular(24),
                      onTap: _ready
                          ? () => context.push(gameRoute(game))
                          : null,
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: c.primaryContainer,
                                borderRadius: BorderRadius.circular(18),
                              ),
                              child: Icon(
                                gameIcon(game),
                                color: c.primary,
                                size: 26,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    gameTitle(s, game),
                                    style: theme.textTheme.titleLarge,
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    gameDescription(s, game),
                                    style: theme.textTheme.bodyMedium,
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    s.activityPhase(data[game]!.current + 1),
                                    style: theme.textTheme.labelSmall,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    data[game]!.started
                                        ? s.activityContinue
                                        : s.startButton,
                                    style: theme.textTheme.labelLarge?.copyWith(
                                      color: c.primary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const Icon(Icons.chevron_right_rounded),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
              ],
            ),
            TextButton.icon(
              key: const Key('support-respirar'),
              onPressed: () => context.push('/vontade/respirar'),
              icon: const Icon(Icons.air_rounded),
              label: Text(s.breathingOption),
            ),
            TextButton(
              onPressed: () {
                ref.read(activitySessionProvider.notifier).abandon();
                context.go('/hoje');
              },
              child: Text(s.leavePause),
            ),
          ],
        ),
      ),
    );
  }
}
