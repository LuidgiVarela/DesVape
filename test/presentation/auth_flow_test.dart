import 'package:desvape/features/account/domain/account_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:desvape/shared/widgets/journey_visuals.dart';

import '../app_test.dart' show startApp, tapVisible;
import '../support/fixtures.dart';
import 'account_test.dart' show FakeAccountRepository;

void main() {
  testWidgets('Progress prioritizes history without repeating the Home hero', (
    tester,
  ) async {
    await startApp(tester, profile: quitInput);
    await tapVisible(tester, find.text('Progresso').last);
    expect(find.byType(HeroPanel), findsNothing);
    expect(find.text('Últimos 7 dias'), findsOneWidget);
    expect(find.text('—'), findsNothing);
    expect(tester.takeException(), isNull);
  });
  testWidgets('local development profile does not offer gallery upload', (
    tester,
  ) async {
    await startApp(tester, profile: reduceInput);
    await tapVisible(tester, find.text('Perfil').last);
    expect(
      tester.widget<InkWell>(find.byKey(const Key('choosePhoto'))).onTap,
      isNull,
    );
    await tapVisible(tester, find.byKey(const Key('editProfile')));
    expect(find.byKey(const Key('editProfilePhoto')), findsNothing);
  });
  testWidgets(
    'login leads to onboarding; signup and recovery confirm email without opening Home',
    (tester) async {
      final repo = FakeAccountRepository();
      addTearDown(repo.events.close);
      await startApp(tester, guest: false, accountRepository: repo);
      await tapVisible(tester, find.text('Continuar com e-mail'));
      await tester.enterText(
        find.byKey(const Key('authEmail')),
        'a@example.com',
      );
      await tester.enterText(
        find.byKey(const Key('authPassword')),
        'password123',
      );
      await tester.enterText(
        find.byKey(const Key('authConfirmation')),
        'password123',
      );
      await tapVisible(tester, find.byKey(const Key('authSubmit')));
      expect(find.textContaining('Confira seu e-mail'), findsOneWidget);
      expect(find.text('Hoje, no seu ritmo'), findsNothing);
      await tapVisible(tester, find.text('Entrar'));
      await tapVisible(tester, find.text('Esqueci minha senha'));
      await tester.enterText(
        find.byKey(const Key('authEmail')),
        'a@example.com',
      );
      await tapVisible(tester, find.byKey(const Key('authSubmit')));
      expect(find.textContaining('Confira seu e-mail'), findsOneWidget);
      await tapVisible(tester, find.text('Entrar'));
      await tester.enterText(
        find.byKey(const Key('authEmail')),
        'a@example.com',
      );
      await tester.enterText(
        find.byKey(const Key('authPassword')),
        'password123',
      );
      await tapVisible(tester, find.byKey(const Key('authSubmit')));
      expect(find.text('Seu ritmo. Seu progresso.'), findsOneWidget);
      expect(repo.calls, ['signup', 'recovery', 'signin']);
    },
  );
  testWidgets('restored account skips login; logout returns to login', (
    tester,
  ) async {
    final repo = FakeAccountRepository()
      ..session = const AccountSession(id: 'owner-a', email: 'a@example.com');
    addTearDown(repo.events.close);
    await startApp(
      tester,
      profile: reduceInput,
      guest: false,
      accountRepository: repo,
    );
    expect(find.text('Hoje, no seu ritmo'), findsOneWidget);
    await tapVisible(tester, find.text('Perfil').last);
    await tapVisible(tester, find.byKey(const Key('openSettings')));
    await tapVisible(tester, find.text('Sair da conta'));
    await tapVisible(
      tester,
      find.widgetWithText(FilledButton, 'Sair da conta'),
    );
    expect(find.text('Continuar com e-mail'), findsOneWidget);
    expect(repo.calls, ['signout']);
  });
}
