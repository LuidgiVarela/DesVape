import 'package:flutter/foundation.dart';

abstract final class AppConfig {
  static const appleSignIn = bool.fromEnvironment('ENABLE_APPLE_SIGN_IN');
  static const googleSignIn = bool.fromEnvironment('ENABLE_GOOGLE_SIGN_IN');
  static const supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const publishableKey = String.fromEnvironment(
    'SUPABASE_PUBLISHABLE_KEY',
  );
  static const allowGuest = bool.fromEnvironment(
    'ALLOW_DEV_GUEST',
    defaultValue: kDebugMode,
  );
  static const callback = 'br.com.desvape.desvape://auth/callback';
  static const recoveryCallback =
      'br.com.desvape.desvape://auth/reset-password';
  static bool get configured =>
      Uri.tryParse(supabaseUrl)?.scheme == 'https' &&
      publishableKey.startsWith('sb_publishable_');
  static bool recoveryLink = false;
  static bool acceptCallback(Uri uri) {
    final accepted =
        uri.scheme == 'br.com.desvape.desvape' &&
        uri.host == 'auth' &&
        ['/callback', '/reset-password'].contains(uri.path);
    if (accepted) recoveryLink = uri.path == '/reset-password';
    return accepted;
  }
}
