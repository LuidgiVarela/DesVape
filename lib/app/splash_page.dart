import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/design/app_tokens.dart';
import '../core/l10n/generated/app_localizations.dart';
import '../features/journey/presentation/journey_controller.dart';
import '../shared/widgets/journey_orbit.dart';

class SplashPage extends ConsumerWidget {
  const SplashPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = AppLocalizations.of(context);
    final journey = ref.watch(journeyProvider);
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const JourneyOrbit(size: 120),
                const SizedBox(height: AppSpacing.lg),
                Text(
                  s.appName,
                  style: Theme.of(context).textTheme.headlineLarge,
                ),
                const SizedBox(height: AppSpacing.md),
                Text(s.tagline, textAlign: TextAlign.center),
                const SizedBox(height: AppSpacing.lg),
                if (journey.hasError)
                  TextButton(
                    onPressed: () => ref.invalidate(journeyProvider),
                    child: Text(s.loadRetry),
                  )
                else
                  const CircularProgressIndicator(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
