import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/desvape_app.dart';

import 'package:supabase_flutter/supabase_flutter.dart';

import 'core/config/app_config.dart';
import 'core/auth/secure_session_storage.dart';
import 'features/account/presentation/account_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SupabaseClient? client;
  var issue = AccountStartupIssue.configuration;
  if (AppConfig.configured) {
    final namespace = Uri.parse(AppConfig.supabaseUrl).host;
    try {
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
  runApp(
    ProviderScope(
      overrides: [
        supabaseClientProvider.overrideWithValue(client),
        accountStartupIssueProvider.overrideWithValue(issue),
      ],
      child: const DesVapeApp(),
    ),
  );
}
