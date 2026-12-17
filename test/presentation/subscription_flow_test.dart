import 'package:desvape/app/app_router.dart';
import 'package:desvape/core/l10n/generated/app_localizations_pt.dart';
import 'package:desvape/features/account/domain/account_repository.dart';
import 'package:desvape/features/journey/presentation/journey_controller.dart';
import 'package:desvape/features/plans/domain/entitlement.dart';
import 'package:desvape/features/plans/presentation/subscription_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../app_test.dart' show startApp, tapVisible, nextIntroSteps;
import '../support/fixtures.dart';
import 'account_test.dart' show FakeAccountRepository;

void main() {
  testWidgets(
    'Android back and sign-out preserve the onboarding and paywall gates',
    (tester) async {
      final account = FakeAccountRepository()
        ..session = const AccountSession(
          id: 'owner-a',
          email: 'qa@example.test',
        );
      final h = await startApp(
        tester,
        guest: false,
        previewAccess: false,
        accountRepository: account,
      );
      addTearDown(account.events.close);
      await tapVisible(tester, find.byKey(const Key('onboardingNext')));
      expect(find.text('Quero parar'), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      final logout = find.byKey(const Key('onboardingSignOut'));
      await tapVisible(tester, logout);
      await tapVisible(tester, find.text('Cancelar'));
      expect(account.calls, isEmpty);
      await tapVisible(tester, logout);
      await tapVisible(tester, find.text('Sair da conta').last);
      expect(account.calls, ['signout']);
      expect(find.byKey(const Key('onboardingNext')), findsNothing);

      final router = h.container.read(appRouterProvider);
      router.go('/hoje');
      await tester.pumpAndSettle();
      expect(router.routeInformationProvider.value.uri.path, '/acesso');
      await account.signIn('qa@example.test', 'fixture');
      await tester.pumpAndSettle();
      expect(router.routeInformationProvider.value.uri.path, '/boas-vindas');
      expect(h.container.read(hasAppAccessProvider), isFalse);
    },
  );

  testWidgets(
    'personalized quit onboarding saves now then paywall; dev access is not trial',
    (tester) async {
      final h = await startApp(tester, previewAccess: false);
      await tapVisible(tester, find.byKey(const Key('onboardingNext')));
      await tapVisible(tester, find.text('Quero parar'));
      await nextIntroSteps(tester, 2);
      await tester.enterText(find.byKey(const Key('estimatedPuffs')), '1');
      await nextIntroSteps(tester, 3);
      expect(find.text('Seu ponto de partida'), findsOneWidget);
      await nextIntroSteps(tester, 1);
      expect(find.text('Salvar meu plano e ver assinatura'), findsOneWidget);
      expect(find.text('Quando você quer começar?'), findsNothing);
      expect(find.byKey(const Key('onboardingNext')), findsNothing);
      h.now.value = start.add(const Duration(minutes: 5));
      await tapVisible(tester, find.byKey(const Key('finishOnboarding')));
      expect(find.text('Continue sua jornada'), findsOneWidget);
      final profile = h.container.read(journeyProvider).requireValue.profile!;
      expect(profile.quitStartDate, h.now.value.toUtc());
      expect(profile.estimatedSpendCents, 0);
      expect(
        tester
            .widget<FilledButton>(find.byKey(const Key('startTrial')))
            .onPressed,
        isNotNull,
      );
      expect(find.text('Seu ponto de partida'), findsNothing);
      await tapVisible(tester, find.byKey(const Key('startTrial')));
      expect(find.byType(BottomSheet), findsOneWidget);
      expect(h.container.read(hasAppAccessProvider), isFalse);
      await tapVisible(tester, find.text('Voltar'));
      await tapVisible(tester, find.byKey(const Key('restorePurchases')));
      expect(
        find.textContaining('A restauração estará disponível'),
        findsOneWidget,
      );
      expect(h.container.read(hasAppAccessProvider), isFalse);
      await tapVisible(tester, find.byKey(const Key('developmentContinue')));
      expect(find.text('Hoje, no seu ritmo'), findsOneWidget);
      expect(
        h.container.read(subscriptionProvider).entitlement.hasAccess,
        isFalse,
      );
      expect(h.container.read(subscriptionProvider).developmentAccess, isTrue);
    },
  );

  testWidgets(
    'direct routes cannot bypass subscription gate; account remains accessible',
    (tester) async {
      final h = await startApp(
        tester,
        profile: reduceInput,
        previewAccess: false,
      );
      final router = h.container.read(appRouterProvider);
      for (final route in ['/hoje', '/progresso', '/vontade/respirar']) {
        router.go(route);
        await tester.pumpAndSettle();
        expect(find.text('Continue sua jornada'), findsOneWidget);
      }
      router.go('/perfil');
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('editProfile')), findsOneWidget);
      expect(
        h.container.read(subscriptionProvider).entitlement.status,
        SubscriptionStatus.unavailable,
      );
    },
  );

  test('Brazilian Portuguese uses singular, zero and plural correctly', () {
    final s = AppLocalizationsPtBr();
    expect(s.nextQuitMilestone(1), 'Próxima conquista: 1 dia');
    expect(s.nextQuitMilestone(2), 'Próxima conquista: 2 dias');
    expect(s.durationLabel(1, 1, 1), '1 dia, 1 hora e 1 minuto');
    expect(s.durationLabel(0, 2, 3), '0 dias, 2 horas e 3 minutos');
    expect(s.durationLabel(0, 0, 0), '0 dias, 0 horas e 0 minutos');
    expect(s.remainingPuffs(1), startsWith('1 puff restante'));
    expect(s.remainingPuffs(0), startsWith('0 puffs restantes'));
    expect(s.cravingsToday(0), '0 vontades atravessadas hoje');
    expect(s.withinDays(0), '0 dias dentro da meta');
    expect(s.bestStreak(0), 'Melhor sequência: 0 dias');
    expect(s.dayRecord(0, 9), '0 puffs · meta 9');
    expect(s.secondsRemaining(0), contains('0 segundos'));
    expect(s.summaryPuffs(1), 'Consumo inicial: 1 puff/dia');
    expect(s.cravingsToday(1), '1 vontade atravessada hoje');
    expect(s.quitDaysAward(1), '1 dia sem vape');
    expect(s.trialPreview(7), '7 dias grátis');
    expect(s.startTrialDays(1), 'Começar 1 dia grátis');
    expect(s.startTrialDays(7), 'Começar 7 dias grátis');
    expect(s.quarterlyPlan, 'Trimestral');
  });
}
