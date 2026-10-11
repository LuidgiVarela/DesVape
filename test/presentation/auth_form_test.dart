import 'dart:async';

import 'package:desvape/core/design/app_theme.dart';
import 'package:desvape/core/l10n/generated/app_localizations.dart';
import 'package:desvape/features/account/presentation/account_controller.dart';
import 'package:desvape/features/account/presentation/auth_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'account_test.dart';

class PendingSignup extends FakeAccountRepository {
  final result = Completer<bool>();
  @override
  Future<bool> signUp(String email, String password) => result.future;
}

Future<void> form(WidgetTester tester, FakeAccountRepository? repo) async {
  if (repo != null) addTearDown(repo.events.close);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        accountRepositoryProvider.overrideWithValue(repo),
        accountStartupIssueProvider.overrideWithValue(
          AccountStartupIssue.secureStorage,
        ),
      ],
      child: MaterialApp(
        theme: AppTheme.light(),
        locale: const Locale('pt', 'BR'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const AuthPage(mode: AuthFormMode.signUp),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> fill(
  WidgetTester tester, {
  String confirmation = 'password123',
}) async {
  await tester.enterText(find.byKey(const Key('authEmail')), 'ana@example.com');
  await tester.enterText(find.byKey(const Key('authPassword')), 'password123');
  await tester.enterText(
    find.byKey(const Key('authConfirmation')),
    confirmation,
  );
  await tester.pump();
}

bool enabled(WidgetTester tester) =>
    tester
        .widget<FilledButton>(find.byKey(const Key('authSubmit')))
        .onPressed !=
    null;

void main() {
  testWidgets(
    'signup enables only valid fields and explains mismatched passwords',
    (tester) async {
      await form(tester, FakeAccountRepository());
      expect(enabled(tester), isFalse);
      await fill(tester, confirmation: 'different');
      expect(enabled(tester), isFalse);
      expect(find.text('As senhas precisam ser iguais.'), findsOneWidget);
      await tester.enterText(
        find.byKey(const Key('authConfirmation')),
        'password123',
      );
      await tester.pump();
      expect(enabled(tester), isTrue);
      await tester.enterText(find.byKey(const Key('authEmail')), 'invalid');
      await tester.pump();
      expect(enabled(tester), isFalse);
      expect(find.text('Informe um e-mail válido.'), findsOneWidget);
    },
  );

  testWidgets('signup shows loading then a dedicated email state, not Home', (
    tester,
  ) async {
    final repo = PendingSignup();
    await form(tester, repo);
    await fill(tester);
    await tester.ensureVisible(find.byKey(const Key('authSubmit')));
    await tester.tap(find.byKey(const Key('authSubmit')));
    await tester.pump();
    expect(enabled(tester), isFalse);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    repo.result.complete(false);
    await tester.pumpAndSettle();
    expect(find.text('Confira seu e-mail'), findsOneWidget);
    expect(find.text('ana@example.com'), findsOneWidget);
    expect(find.byKey(const Key('authSubmit')), findsNothing);
    expect(repo.current.signedIn, isFalse);
  });

  testWidgets('signup error is translated and valid form can retry', (
    tester,
  ) async {
    final repo = PendingSignup();
    await form(tester, repo);
    await fill(tester);
    await tester.ensureVisible(find.byKey(const Key('authSubmit')));
    await tester.tap(find.byKey(const Key('authSubmit')));
    await tester.pump();
    repo.result.completeError(
      const AuthException(
        'private server details',
        code: 'over_email_send_rate_limit',
      ),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('Aguarde alguns minutos'), findsOneWidget);
    expect(find.textContaining('private server details'), findsNothing);
    expect(enabled(tester), isTrue);
  });

  testWidgets('secure storage failure is explicit even with valid fields', (
    tester,
  ) async {
    await form(tester, null);
    await fill(tester);
    expect(enabled(tester), isFalse);
    expect(find.textContaining('Keychain habilitado'), findsOneWidget);
  });
}
