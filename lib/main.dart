import 'package:flutter/material.dart';

import 'package:flutter/foundation.dart';

import 'core/observability/product_events.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/desvape_app.dart';
import 'app/splash_page.dart';

import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/config/app_config.dart';
import 'core/auth/secure_session_storage.dart';
import 'core/l10n/app_language.dart';
import 'features/account/presentation/account_controller.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  FlutterError.onError = (details) {
    productTelemetry.failure(FailureArea.unhandled);
    if (kDebugMode) FlutterError.presentError(details);
  };
  PlatformDispatcher.instance.onError = (_, _) {
    productTelemetry.failure(FailureArea.unhandled);
    return !kDebugMode;
  };
  productTelemetry.event(ProductEvent.appOpen);
  runApp(
    FutureBuilder<Widget>(
      future: _initializeApp(),
      builder: (context, snapshot) => snapshot.data ?? const StartupApp(),
    ),
  );
}

Future<SharedPreferences?> _loadPreferences() async {
  try {
    return await SharedPreferences.getInstance();
  } catch (_) {
    // Device language remains available when local preferences cannot load.
    return null;
  }
}

Future<Widget> _initializeApp() async {
  final preferences = _loadPreferences();
  SupabaseClient? client;
  var issue = AccountStartupIssue.configuration;
  if (AppConfig.configured) {
    try {
      final namespace = Uri.parse(AppConfig.supabaseUrl).host;
      await Supabase.initialize(
        debug: false,
        url: AppConfig.supabaseUrl,
        publishableKey: AppConfig.publishableKey,
        authOptions: FlutterAuthClientOptions(
          authFlowType: AuthFlowType.pkce,
          localStorage: SecureSessionStorage(namespace),
          pkceAsyncStorage: SecurePkceStorage(namespace),
          detectSessionInUriPredicate: AppConfig.acceptCallback,
        ),
      );
      client = Supabase.instance.client;
    } on SecureSessionUnavailable {
      issue = AccountStartupIssue.secureStorage;
    } catch (_) {
      issue = AccountStartupIssue.initialization;
    }
  }
  return ProviderScope(
    overrides: [
      appPreferencesProvider.overrideWithValue(await preferences),
      supabaseClientProvider.overrideWithValue(client),
      accountStartupIssueProvider.overrideWithValue(issue),
    ],
    child: const DesVapeApp(),
  );
}
