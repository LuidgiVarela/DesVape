import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/l10n/generated/app_localizations.dart';
import '../features/craving/presentation/craving_page.dart';
import '../features/craving/presentation/craving_hub_page.dart';
import '../features/craving/presentation/support_activity.dart';
import '../features/distractions/domain/activity_session.dart';
import '../features/distractions/presentation/activity_page.dart';
import '../features/journey/presentation/journey_controller.dart';
import '../features/onboarding/presentation/onboarding_page.dart';
import '../features/profile/presentation/profile_page.dart';
import '../features/gamification/presentation/mascot_shop_page.dart';
import '../features/plans/presentation/plans_page.dart';
import '../features/plans/presentation/subscription_controller.dart';
import '../features/progress/presentation/progress_page.dart';
import '../features/community/presentation/community_page.dart';
import '../features/today/presentation/today_page.dart';
import 'app_shell.dart';
import '../features/quick_access/presentation/quick_puff_page.dart';
import 'splash_page.dart';
import '../features/account/presentation/account_controller.dart';
import '../features/account/presentation/auth_page.dart';
import '../features/account/presentation/auth_choice_page.dart';
import '../features/settings/presentation/settings_page.dart';
import '../features/recap/presentation/recap_page.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final refresh = ValueNotifier<int>(0);
  ref.listen(journeyProvider, (_, next) => refresh.value++);
  ref.listen(accountProvider, (_, next) => refresh.value++);
  ref.listen(subscriptionProvider, (_, next) => refresh.value++);
  final router = GoRouter(
    initialLocation: '/',
    refreshListenable: refresh,
    redirect: (context, state) {
      final journey = ref.read(journeyProvider);
      final account = ref.read(accountProvider);
      final path = state.uri.path;
      const authPaths = ['/acesso', '/entrar', '/criar-conta', '/recuperar'];
      if (account.recovery) return path == '/nova-senha' ? null : '/nova-senha';
      if (!account.signedIn && !account.guest) {
        return authPaths.contains(path) ? null : '/acesso';
      }
      if (journey.isLoading || !journey.hasValue) {
        return path == '/' ? null : '/';
      }
      final completed =
          journey.requireValue.profile?.onboardingCompleted == true;
      if (!completed) return path == '/boas-vindas' ? null : '/boas-vindas';
      // Single access boundary. Account management remains reachable for logout.
      if (!ref.read(hasAppAccessProvider)) {
        // Consent can always be withdrawn, including after plan expiry.
        if (path == '/comunidade') return null;
        if (ref.read(subscriptionProvider).loading &&
            path != '/planos' &&
            path != '/perfil' &&
            path != '/configuracoes') {
          return path == '/' ? null : '/';
        }
        return path == '/planos' ||
                path == '/perfil' ||
                path == '/configuracoes'
            ? null
            : '/planos';
      }
      return path == '/' ||
              path == '/boas-vindas' ||
              path == '/nova-senha' ||
              authPaths.contains(path)
          ? '/hoje'
          : null;
    },
    routes: [
      GoRoute(
        path: '/acesso-rapido/puff',
        builder: (_, state) =>
            QuickPuffPage(key: ValueKey(state.uri.toString())),
      ),
      GoRoute(path: '/acesso', builder: (_, _) => const AuthChoicePage()),
      GoRoute(path: '/configuracoes', builder: (_, _) => const SettingsPage()),
      GoRoute(path: '/retrospectivas', builder: (_, _) => const RecapPage()),
      _authFormRoute('/entrar', AuthFormMode.signIn),
      _authFormRoute('/criar-conta', AuthFormMode.signUp),
      _authFormRoute('/recuperar', AuthFormMode.recover),
      GoRoute(
        path: '/nova-senha',
        builder: (_, _) => const AuthPage(mode: AuthFormMode.password),
      ),
      GoRoute(path: '/planos', builder: (context, state) => const PlansPage()),
      GoRoute(path: '/', builder: (context, state) => const SplashPage()),
      GoRoute(
        path: '/boas-vindas',
        builder: (context, state) => const OnboardingPage(),
      ),
      GoRoute(
        path: '/vontade',
        builder: (context, state) => const CravingHubPage(),
        routes: [
          GoRoute(
            path: 'respirar',
            builder: (context, state) =>
                const CravingPage(activity: SupportActivity.breathing),
          ),
          GoRoute(
            path: 'distrair',
            builder: (context, state) =>
                const ActivityPage(game: ActivityGame.garden),
          ),
          GoRoute(
            path: 'encaixar',
            builder: (context, state) => ActivityPage(
              key: ValueKey(state.uri.toString()),
              game: ActivityGame.shapes,
            ),
          ),
          GoRoute(
            path: 'caminhos',
            builder: (_, _) => const ActivityPage(game: ActivityGame.paths),
          ),
          GoRoute(
            path: 'detalhes',
            builder: (_, _) => const ActivityPage(game: ActivityGame.details),
          ),
        ],
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => AppShell(navigationShell: shell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/hoje',
                builder: (context, state) => const TodayPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/progresso',
                builder: (context, state) => const ProgressPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/comunidade',
                builder: (_, _) => const CommunityPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/perfil',
                builder: (context, state) => const ProfilePage(),
                routes: [
                  GoRoute(
                    path: 'pinguim',
                    builder: (_, _) => const MascotShopPage(),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    ],
    errorBuilder: (context, state) {
      final strings = AppLocalizations.of(context);
      return Scaffold(
        body: SafeArea(
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(strings.notFoundTitle),
                TextButton(
                  onPressed: () => context.go('/hoje'),
                  child: Text(strings.backToToday),
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
  ref.onDispose(router.dispose);
  ref.onDispose(refresh.dispose);
  return router;
});

// Use the platform transition even when go_router falls back to a plain page.
GoRoute _authFormRoute(String path, AuthFormMode mode) => GoRoute(
  path: path,
  pageBuilder: (_, state) => MaterialPage<void>(
    key: state.pageKey,
    child: AuthPage(mode: mode),
  ),
);
