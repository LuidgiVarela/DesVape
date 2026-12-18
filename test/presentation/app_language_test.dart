import 'package:desvape/core/l10n/app_language.dart';
import 'package:desvape/core/l10n/generated/app_localizations.dart';
import 'package:desvape/core/notifications/notification_plan.dart';
import 'package:desvape/core/notifications/notification_schedule.dart';
import 'package:desvape/features/account/domain/account_repository.dart';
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

  testWidgets('English sign-up, recovery, password change and sign-in', (
    tester,
  ) async {
    final repo = FakeAccountRepository();
    addTearDown(repo.events.close);
    final harness = await startApp(
      tester,
      guest: false,
      accountRepository: repo,
      deviceLocales: const [Locale('en')],
    );
    const password = 'fixture-password-123';
    final email = find.byKey(const Key('authEmail'));
    final secret = find.byKey(const Key('authPassword'));
    final confirmation = find.byKey(const Key('authConfirmation'));
    final submit = find.byKey(const Key('authSubmit'));
    await tapVisible(tester, find.text('Continue with email'));
    await tester.enterText(email, 'qa@example.test');
    await tester.enterText(secret, password);
    await tester.enterText(confirmation, password);
    await tapVisible(tester, submit);
    expect(find.text('We sent confirmation instructions to:'), findsOneWidget);

    await tapVisible(tester, find.text('Sign in'));
    await tapVisible(tester, find.text('Forgot my password'));
    await tester.enterText(email, 'qa@example.test');
    await tapVisible(tester, submit);
    expect(
      find.textContaining('we will send a password reset'),
      findsOneWidget,
    );

    repo.session = const AccountSession(id: 'owner-a', recovery: true);
    repo.events.add(repo.session);
    await tester.pumpAndSettle();
    expect(find.text('New password').hitTestable(), findsWidgets);
    expect(email, findsNothing);
    await tester.enterText(secret, password);
    await tester.enterText(confirmation, password);
    await tapVisible(tester, submit);
    expect(repo.current.recovery, isFalse);
    await harness.container.read(accountProvider.notifier).signOut();
    await tester.pumpAndSettle();

    await tapVisible(tester, find.text('Already have an account? Sign in'));
    await tester.enterText(email, 'qa@example.test');
    await tester.enterText(secret, password);
    repo.fail = true;
    await tapVisible(tester, submit);
    final en = lookupAppLocalizations(const Locale('en'));
    final pt = lookupAppLocalizations(const Locale('pt', 'BR'));
    expect(find.text(en.authError), findsOneWidget);
    await harness.container
        .read(appLanguageProvider.notifier)
        .select(AppLanguage.brazilianPortuguese);
    await tester.pumpAndSettle();
    expect(find.text(pt.authError), findsOneWidget);
    expect(find.text(en.authError), findsNothing);
    await harness.container
        .read(appLanguageProvider.notifier)
        .select(AppLanguage.english);
    await tester.pumpAndSettle();
    repo.fail = false;
    await tapVisible(tester, submit);
    expect(repo.calls, ['signup', 'recovery', 'password', 'signout', 'signin']);
    expect(repo.current.signedIn, isTrue);
  });
}
