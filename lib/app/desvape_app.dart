import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/design/app_theme.dart';
import '../core/l10n/generated/app_localizations.dart';
import '../core/l10n/app_language.dart';
import 'app_router.dart';
import '../features/quick_access/presentation/quick_access_coordinator.dart';
import '../core/notifications/notification_maintenance.dart';
import '../features/settings/presentation/notification_preferences.dart';
import '../features/plans/presentation/subscription_controller.dart';
import '../features/journey/domain/models.dart';
import '../features/journey/presentation/journey_controller.dart';
import '../features/journey/presentation/journey_sync_controller.dart';
import '../features/gamification/presentation/gamification_providers.dart';

class DesVapeApp extends ConsumerStatefulWidget {
  const DesVapeApp({super.key});

  @override
  ConsumerState<DesVapeApp> createState() => _DesVapeAppState();
}

class _DesVapeAppState extends ConsumerState<DesVapeApp>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeLocales(List<Locale>? locales) {
    ref.read(deviceLocalesProvider.notifier).update(locales);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    ref
        .read(journeySyncProvider.notifier)
        .foreground(state == AppLifecycleState.resumed);
    if (state == AppLifecycleState.resumed) {
      ref.invalidate(notificationFrequencyProvider);
      ref.read(subscriptionProvider.notifier).refresh();
      unawaited(ref.read(gamificationProvider.notifier).sync());
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(gamificationProvider.notifier);
    ref.watch(journeySyncProvider.notifier);
    ref.watch(notificationMaintenanceProvider);
    ref.watch(quickAccessCoordinatorProvider);
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      onGenerateTitle: (context) => AppLocalizations.of(context).appName,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: switch (ref
          .watch(journeyProvider)
          .value
          ?.settings
          .appearance) {
        AppAppearance.light => ThemeMode.light,
        AppAppearance.dark => ThemeMode.dark,
        _ => ThemeMode.system,
      },
      locale: ref.watch(appLocaleProvider),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      routerConfig: ref.watch(appRouterProvider),
    );
  }
}
