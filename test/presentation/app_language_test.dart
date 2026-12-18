import 'package:desvape/core/l10n/app_language.dart';
import 'package:desvape/core/l10n/generated/app_localizations.dart';
import 'package:desvape/core/notifications/notification_plan.dart';
import 'package:desvape/core/notifications/notification_schedule.dart';
import 'package:desvape/features/account/presentation/account_controller.dart';
import 'package:desvape/features/journey/presentation/journey_format.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../app_test.dart' show startApp, tapVisible;
import 'account_test.dart' show FakeAccountRepository;

void main() {
  test('supports English variants and falls back to Brazilian Portuguese', () {
    expect(resolveAppLocale([const Locale('en', 'GB')]), const Locale('en'));
    expect(
      resolveAppLocale([const Locale('pt', 'PT')]),
      const Locale('pt', 'BR'),
    );
    expect(resolveAppLocale([const Locale('ja')]), const Locale('pt', 'BR'));
    expect(
      resolveAppLocale([const Locale('ja'), const Locale('en')]),
      const Locale('en'),
    );
  });

  test('reminders and BRL formatting follow the selected language', () {
    final day = DateTime(2026, 12, 17);
    final pt = notificationSchedule(day, NotificationFrequency.once);
    final en = notificationSchedule(
      day,
      NotificationFrequency.once,
      strings: lookupAppLocalizations(const Locale('en')),
    );
    expect(en.first.id, pt.first.id);
    expect(en.first.at, pt.first.at);
    expect(en.first.body, isNot(pt.first.body));
    expect(moneyText(1234.5, 'en'), r'R$1,234.50');
    expect(moneyText(1234.5, 'pt_BR'), contains('1.234,50'));
  });

  testWidgets(
    'first screen follows the device and a saved choice survives sign-in and sign-out',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      final preferences = (await tester.runAsync(
        SharedPreferences.getInstance,
      ))!;
      final account = FakeAccountRepository();
      addTearDown(account.events.close);
      final harness = await startApp(
        tester,
        guest: false,
        accountRepository: account,
        appPreferences: preferences,
        deviceLocales: const [Locale('en', 'GB')],
        previewAccess: false,
      );
      expect(find.text('Continue with email'), findsOneWidget);
      await tapVisible(tester, find.byKey(const Key('appLanguage')));
      await tapVisible(tester, find.text('Português (Brasil)'));
      expect(find.text('Continuar com e-mail'), findsOneWidget);

      await account.signIn('qa@example.test', 'fixture');
      await tester.pumpAndSettle();
      expect(
        harness.container.read(appLocaleProvider),
        const Locale('pt', 'BR'),
      );
      await harness.container.read(accountProvider.notifier).signOut();
      await tester.pumpAndSettle();
      expect(find.text('Continuar com e-mail'), findsOneWidget);

      final reopened = ProviderContainer(
        overrides: [appPreferencesProvider.overrideWithValue(preferences)],
      );
      addTearDown(reopened.dispose);
      expect(reopened.read(appLocaleProvider), const Locale('pt', 'BR'));
      await tapVisible(tester, find.byKey(const Key('appLanguage')));
      await tapVisible(tester, find.text('Automático'));
      expect(find.text('Continue with email'), findsOneWidget);
    },
  );
}
