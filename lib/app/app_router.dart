import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/l10n/generated/app_localizations.dart';
import '../features/craving/presentation/craving_page.dart';
import '../features/journey/presentation/journey_controller.dart';
import '../features/onboarding/presentation/onboarding_page.dart';
import '../features/profile/presentation/profile_page.dart';
import '../features/progress/presentation/progress_page.dart';
import '../features/today/presentation/today_page.dart';
import 'app_shell.dart';
import 'splash_page.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final refresh = ValueNotifier<int>(0);
  ref.listen(journeyProvider, (_, next) => refresh.value++);
  final router = GoRouter(
    initialLocation: '/',
    refreshListenable: refresh,
    redirect: (context, state) {
      final journey = ref.read(journeyProvider);
      final path = state.uri.path;
      if (!journey.hasValue) return path == '/' ? null : '/';
      final completed =
          journey.requireValue.profile?.onboardingCompleted == true;
      if (!completed) return path == '/boas-vindas' ? null : '/boas-vindas';
      return path == '/' || path == '/boas-vindas' ? '/hoje' : null;
    },
    routes: [
      GoRoute(path: '/', builder: (context, state) => const SplashPage()),
      GoRoute(
        path: '/boas-vindas',
        builder: (context, state) => const OnboardingPage(),
      ),
      GoRoute(
        path: '/vontade',
        builder: (context, state) => const CravingPage(),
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
                path: '/perfil',
                builder: (context, state) => const ProfilePage(),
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
