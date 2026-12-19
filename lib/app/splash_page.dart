import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/design/app_theme.dart';
import '../core/design/app_tokens.dart';
import '../core/l10n/app_language.dart';
import '../core/l10n/generated/app_localizations.dart';
import '../features/journey/presentation/journey_controller.dart';

/// Shown while opening preferences and the secure session.
class StartupApp extends StatelessWidget {
  const StartupApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: AppTheme.light(),
    darkTheme: AppTheme.dark(),
    locale: resolveAppLocale(View.of(context).platformDispatcher.locales),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: const _LoadingScaffold(),
  );
}

class SplashPage extends ConsumerWidget {
  const SplashPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final journey = ref.watch(journeyProvider);
    return _LoadingScaffold(
      retry: journey.hasError ? () => ref.invalidate(journeyProvider) : null,
    );
  }
}

class _LoadingScaffold extends StatelessWidget {
  const _LoadingScaffold({this.retry});

  final VoidCallback? retry;

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Image.asset(
                  'assets/mascot3d/companion-still.png',
                  width: 88,
                  height: 88,
                  excludeFromSemantics: true,
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  s.appName,
                  style: Theme.of(context).textTheme.headlineLarge,
                ),
                const SizedBox(height: AppSpacing.lg),
                if (retry != null)
                  TextButton(onPressed: retry, child: Text(s.loadRetry))
                else if (!MediaQuery.disableAnimationsOf(context))
                  const SizedBox.square(
                    dimension: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
