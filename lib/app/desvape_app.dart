import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/design/app_theme.dart';
import '../core/l10n/generated/app_localizations.dart';
import 'app_router.dart';
import '../features/journey/domain/models.dart';
import '../features/journey/presentation/journey_controller.dart';

class DesVapeApp extends ConsumerWidget {
  const DesVapeApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => MaterialApp.router(
    debugShowCheckedModeBanner: false,
    onGenerateTitle: (context) => AppLocalizations.of(context).appName,
    theme: AppTheme.light(),
    darkTheme: AppTheme.dark(),
    themeMode: switch (ref.watch(journeyProvider).value?.settings.appearance) {
      AppAppearance.light => ThemeMode.light,
      AppAppearance.dark => ThemeMode.dark,
      _ => ThemeMode.system,
    },
    locale: const Locale('pt', 'BR'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    routerConfig: ref.watch(appRouterProvider),
  );
}
