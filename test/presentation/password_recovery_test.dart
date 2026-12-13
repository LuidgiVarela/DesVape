import 'package:desvape/core/config/app_config.dart';
import 'package:desvape/core/l10n/generated/app_localizations_pt.dart';
import 'package:desvape/features/account/domain/account_repository.dart';
import 'package:desvape/features/account/presentation/auth_feedback.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../app_test.dart' show startApp, tapVisible;
import 'account_test.dart' show FakeAccountRepository;

void main() {
  tearDown(() => AppConfig.recoveryLink = false);

  test(
    'a recovery path or invalid code cannot establish recovery state',
    () async {
      final client = SupabaseClient(
        'https://example.supabase.co',
        'fixture',
        authOptions: const AuthClientOptions(authFlowType: AuthFlowType.pkce),
      );
      addTearDown(client.dispose);
      for (final suffix in [
        '',
        '?error=access_denied&error_code=otp_expired',
      ]) {
        final uri = Uri.parse('${AppConfig.recoveryCallback}$suffix');
        expect(AppConfig.acceptCallback(uri), isTrue);
        expect(AppConfig.recoveryLink, isFalse);
        await expectLater(
          client.auth.getSessionFromUrl(uri),
          throwsA(isA<AuthException>()),
        );
        expect(client.auth.currentSession, isNull);
      }
      expect(
        AppConfig.acceptCallback(
          Uri.parse('https://evil.example/reset-password'),
        ),
        isFalse,
      );
    },
  );

  test('expired callbacks and missing PKCE codes have friendly feedback', () {
    final strings = AppLocalizationsPt();
    expect(
      authFeedback(
        const AuthException(
          'raw',
          code: 'access_denied',
          statusCode: 'otp_expired',
        ),
        strings,
      ),
      strings.authExpiredLink,
    );
    expect(
      authFeedback(AuthPKCEGrantCodeExchangeError('raw'), strings),
      strings.authExpiredLink,
    );
  });

  testWidgets('validated recovery opens password form and success exits it', (
    tester,
  ) async {
    final repo = FakeAccountRepository();
    addTearDown(repo.events.close);
    await startApp(tester, guest: false, accountRepository: repo);
    repo.session = const AccountSession(
      id: 'owner-a',
      email: 'a@example.com',
      recovery: true,
    );
    repo.events.add(repo.session);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('authConfirmation')), findsOneWidget);
    expect(find.byKey(const Key('authEmail')), findsNothing);
    await tester.enterText(
      find.byKey(const Key('authPassword')),
      'new-password-123',
    );
    await tester.enterText(
      find.byKey(const Key('authConfirmation')),
      'new-password-123',
    );
    await tapVisible(tester, find.byKey(const Key('authSubmit')));
    expect(repo.calls, ['password']);
    expect(repo.current.recovery, isFalse);
    expect(find.text('Seu ritmo. Seu progresso.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('cancel recovery ends session; invalid link stays on access', (
    tester,
  ) async {
    final repo = FakeAccountRepository()
      ..session = const AccountSession(id: 'owner-a', recovery: true);
    addTearDown(repo.events.close);
    await startApp(tester, guest: false, accountRepository: repo);
    await tapVisible(tester, find.byKey(const Key('authBack')));
    expect(repo.calls, ['signout']);
    expect(find.text('Continuar com e-mail'), findsOneWidget);
    repo.events.addError(const AuthException('expired', code: 'otp_expired'));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('Não foi possível validar o retorno'),
      findsOneWidget,
    );
    expect(find.byKey(const Key('authPassword')), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
