import 'dart:async';

import 'package:desvape/app/app_router.dart';
import 'package:desvape/core/config/app_config.dart';
import 'package:desvape/features/account/data/supabase_account_repository.dart';
import 'package:desvape/features/account/domain/account_repository.dart';
import 'package:desvape/features/account/presentation/auth_page.dart';
import 'package:desvape/features/account/presentation/social_sign_in_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../app_test.dart' show startApp;
import 'social_account_test.dart';

class PendingGoogle extends FakeSocial {
  final launched = Completer<void>();
  @override
  Future<void> signInProvider(SocialProvider provider) async {
    calls.add(provider.name);
    await launched.future;
  }
}

Future<GoRouter> start(
  WidgetTester tester,
  FakeSocial repo, {
  String initial = '/acesso',
  bool dark = false,
}) async {
  tester.platformDispatcher.platformBrightnessTestValue = dark
      ? Brightness.dark
      : Brightness.light;
  addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
  final app = await startApp(tester, guest: false, accountRepository: repo);
  addTearDown(repo.events.close);
  final router = app.container.read(appRouterProvider);
  if (initial != '/acesso') {
    router.go(initial);
    await tester.pumpAndSettle();
  }
  return router;
}

void main() {
  test(
    'Google is enabled without a rollout define; callback remains allowlisted',
    () async {
      final client = SupabaseClient(
        'https://example.supabase.co',
        'public-fixture',
      );
      addTearDown(client.dispose);
      expect(
        SupabaseAccountRepository(client).available(SocialProvider.google),
        isTrue,
      );
      expect(AppConfig.acceptCallback(Uri.parse(AppConfig.callback)), isTrue);
      expect(
        AppConfig.acceptCallback(
          Uri.parse('https://evil.example/auth/callback'),
        ),
        isFalse,
      );
    },
  );
  testWidgets('email back button and iOS swipe preserve the access root', (
    tester,
  ) async {
    final router = await start(tester, FakeSocial());
    await tester.tap(find.text('Continuar com e-mail'));
    await tester.pumpAndSettle();
    expect(router.canPop(), isTrue);
    await tester.tap(find.byKey(const Key('authBack')));
    await tester.pumpAndSettle();
    expect(find.text('Continuar com e-mail'), findsOneWidget);
    await tester.tap(find.text('Já tem uma conta? Entrar'));
    await tester.pumpAndSettle();
    final forgot = find.text('Esqueci minha senha');
    await tester.ensureVisible(forgot);
    await tester.tap(forgot);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('authPassword')), findsNothing);
    final recovery = ModalRoute.of(tester.element(find.byType(AuthPage)))!;
    expect(recovery.popGestureEnabled, isTrue);
    final swipe = await tester.startGesture(const Offset(5, 100));
    await swipe.moveBy(const Offset(800, 0));
    await tester.pump();
    expect(recovery.popGestureInProgress, isTrue);
    await swipe.up();
    await tester.pumpAndSettle();
    expect(
      tester.widget<AuthPage>(find.byType(AuthPage)).mode,
      AuthFormMode.signIn,
    );
    expect(router.canPop(), isTrue);
    await tester.tap(find.byKey(const Key('authBack')));
    await tester.pumpAndSettle();
    expect(find.text('Continuar com e-mail'), findsOneWidget);
  }, variant: const TargetPlatformVariant({TargetPlatform.iOS}));

  testWidgets('Android offers Google without the iOS-only Apple action', (
    tester,
  ) async {
    await start(tester, FakeSocial());
    expect(find.text('Continuar com Google'), findsOneWidget);
    expect(find.text('Continuar com Apple'), findsNothing);
  });
  for (final enabled in [false, true]) {
    testWidgets('iOS Apple action follows provider availability ($enabled)', (
      tester,
    ) async {
      await start(tester, FakeSocial()..enabled = enabled);
      expect(
        find.text('Continuar com Apple'),
        enabled ? findsOneWidget : findsNothing,
      );
    }, variant: const TargetPlatformVariant({TargetPlatform.iOS}));
  }
  testWidgets('direct email root has a safe fallback to access', (
    tester,
  ) async {
    final router = await start(tester, FakeSocial(), initial: '/criar-conta');
    expect(router.canPop(), isFalse);
    await tester.tap(find.byKey(const Key('authBack')));
    await tester.pumpAndSettle();
    expect(router.routeInformationProvider.value.uri.path, '/acesso');
  });
  testWidgets('early Google callback error leaves retry enabled', (
    tester,
  ) async {
    final repo = PendingGoogle();
    await start(tester, repo);
    await tester.tap(find.text('Continuar com Google'));
    await tester.pump();
    repo.events.addError(const AuthException('expired', code: 'otp_expired'));
    await tester.pump();
    repo.launched.complete();
    await tester.pumpAndSettle();
    expect(find.textContaining('validar o retorno'), findsOneWidget);
    expect(find.textContaining('Conclua o acesso no navegador'), findsNothing);
    expect(
      tester
          .widget<SocialSignInButton>(find.byType(SocialSignInButton))
          .onPressed,
      isNotNull,
    );
  });
  for (final dark in [false, true]) {
    testWidgets(
      'social loading and waiting prevent duplicate launch; theme dark=$dark',
      (tester) async {
        final repo = PendingGoogle();
        await start(tester, repo, dark: dark);
        await tester.tap(find.text('Continuar com Google'));
        await tester.pump();
        final buttons = tester.widgetList<SocialSignInButton>(
          find.byType(SocialSignInButton),
        );
        expect(buttons.every((b) => b.onPressed == null), isTrue);
        repo.launched.complete();
        await tester.pumpAndSettle();
        expect(repo.calls, ['google']);
        expect(find.text('Voltar às opções de acesso'), findsOneWidget);
        expect(repo.current.signedIn, isFalse);
        await tester.tap(find.text('Voltar às opções de acesso'));
        await tester.pumpAndSettle();
        expect(
          tester
              .widgetList<SocialSignInButton>(find.byType(SocialSignInButton))
              .every((b) => b.onPressed != null),
          isTrue,
        );
        expect(tester.takeException(), isNull);
        await tester.tap(find.text('Continuar com Google'));
        await tester.pumpAndSettle();
        repo.events.addError(
          const AuthException('expired', code: 'otp_expired'),
        );
        await tester.pumpAndSettle();
        expect(
          find.textContaining('Não foi possível validar o retorno'),
          findsOneWidget,
        );
        expect(
          find.textContaining('Conclua o acesso no navegador'),
          findsNothing,
        );
      },
      variant: const TargetPlatformVariant({TargetPlatform.iOS}),
    );
  }
}
