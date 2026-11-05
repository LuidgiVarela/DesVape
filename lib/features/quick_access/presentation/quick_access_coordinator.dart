import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/app_router.dart';
import '../../account/presentation/account_controller.dart';
import '../../journey/presentation/journey_controller.dart';
import '../../plans/presentation/subscription_controller.dart';
import '../domain/quick_access_request.dart';

final quickAccessCoordinatorProvider = Provider<QuickAccessCoordinator?>((ref) {
  if (kIsWeb || defaultTargetPlatform != TargetPlatform.iOS) return null;
  final coordinator = QuickAccessCoordinator(ref);
  ref.onDispose(coordinator.dispose);
  ref.listen(accountProvider, (previous, next) {
    if (previous?.signedIn == true && previous?.localScope != next.localScope) {
      coordinator.clear();
    }
    coordinator.routeWhenReady();
  });
  ref.listen(journeyProvider, (_, _) => coordinator.routeWhenReady());
  ref.listen(hasAppAccessProvider, (_, _) => coordinator.routeWhenReady());
  coordinator.start();
  return coordinator;
});

class QuickAccessCoordinator with WidgetsBindingObserver {
  QuickAccessCoordinator(this.ref);
  final Ref ref;
  static const channel = MethodChannel('desvape/quick_access');
  final _inbox = QuickAccessInbox();
  bool _disposed = false;
  bool _scheduled = false;

  void start() {
    WidgetsBinding.instance.addObserver(this);
    channel.setMethodCallHandler((call) async {
      if (call.method == 'available') await _drain();
    });
    unawaited(_drain());
  }

  Future<void> _drain() async {
    try {
      final url = await channel.invokeMethod<String>('takePending');
      if (_disposed || url == null) return;
      if (_inbox.receive(url, DateTime.now())) routeWhenReady();
    } on MissingPluginException {
      // Old iOS builds and non-native tests keep their existing behavior.
    } on PlatformException {
      // Navigation-only integration: never change journey/auth on bridge failure.
    }
  }

  void clear() => _inbox.clear();

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(_drain());
      routeWhenReady();
    }
  }

  void routeWhenReady() {
    if (_disposed || _scheduled) return;
    _scheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scheduled = false;
      if (_disposed || !ref.mounted) return;
      final lifecycle = WidgetsBinding.instance.lifecycleState;
      final account = ref.read(accountProvider);
      final journey = ref.read(journeyProvider);
      final ready =
          (lifecycle == null || lifecycle == AppLifecycleState.resumed) &&
          (account.signedIn || account.guest) &&
          !account.recovery &&
          !journey.isLoading &&
          journey.value?.profile?.onboardingCompleted == true &&
          ref.read(hasAppAccessProvider);
      final request = _inbox.take(DateTime.now(), ready: ready);
      if (request == null) return;
      final router = ref.read(appRouterProvider);
      final path = router.routeInformationProvider.value.uri.path;
      // Do not restart an in-progress SOS/intensity dialog on repeated shortcuts.
      if (request.action == QuickAccessAction.craving &&
          (path == '/vontade' || path.startsWith('/vontade/'))) {
        return;
      }
      router.go(request.location);
    });
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  void dispose() {
    _disposed = true;
    WidgetsBinding.instance.removeObserver(this);
    channel.setMethodCallHandler(null);
    _inbox.clear();
  }
}
