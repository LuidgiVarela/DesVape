import 'dart:async';

import 'package:desvape/core/config/app_config.dart';
import 'package:desvape/core/design/app_theme.dart';
import 'package:desvape/core/l10n/generated/app_localizations.dart';
import 'package:desvape/features/account/data/supabase_account_repository.dart';
import 'package:desvape/features/account/domain/account_repository.dart';
import 'package:desvape/features/account/presentation/account_controller.dart';
import 'package:desvape/features/account/presentation/auth_choice_page.dart';
import 'package:desvape/features/account/presentation/auth_page.dart';
import 'package:desvape/features/account/presentation/social_sign_in_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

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
  final router = GoRouter(
    initialLocation: initial,
    routes: [
      GoRoute(path: '/acesso', builder: (_, _) => const AuthChoicePage()),
      GoRoute(
        path: '/criar-conta',
        builder: (_, _) => const AuthPage(mode: AuthFormMode.signUp),
      ),
      GoRoute(path: '/entrar', builder: (_, _) => const AuthPage()),
      GoRoute(
        path: '/recuperar',
        builder: (_, _) => const AuthPage(mode: AuthFormMode.recover),
      ),
    ],
  );
  addTearDown(router.dispose);
  addTearDown(repo.events.close);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        accountRepositoryProvider.overrideWithValue(repo),
        allowGuestProvider.overrideWithValue(false),
      ],
      child: MaterialApp.router(
        routerConfig: router,
        theme: (dark ? AppTheme.dark() : AppTheme.light()).copyWith(
          platform: TargetPlatform.iOS,
        ),
        locale: const Locale('pt', 'BR'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
      ),
    ),
  );
  await tester.pumpAndSettle();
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
    router.push('/entrar');
    await tester.pumpAndSettle();
    router.push('/recuperar');
    await tester.pumpAndSettle();
    await tester.dragFrom(const Offset(1, 250), const Offset(600, 0));
    await tester.pumpAndSettle();
    expect(router.routeInformationProvider.value.uri.path, '/entrar');
  });
  testWidgets('direct email root has a safe fallback to access', (
    tester,
  ) async {
    final router = await start(tester, FakeSocial(), initial: '/criar-conta');
    expect(router.canPop(), isFalse);
    await tester.tap(find.byKey(const Key('authBack')));
    await tester.pumpAndSettle();
    expect(router.routeInformationProvider.value.uri.path, '/acesso');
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
      },
    );
  }
}
