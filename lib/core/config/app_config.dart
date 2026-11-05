import 'package:flutter/foundation.dart';

import 'legal_links.dart';

abstract final class AppConfig {
  static const appleSignIn = bool.fromEnvironment('ENABLE_APPLE_SIGN_IN');
  // Google OAuth is configured in Supabase; no client-side rollout gate.
  static const googleSignIn = true;
  static const supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const publishableKey = String.fromEnvironment(
    'SUPABASE_PUBLISHABLE_KEY',
  );
  static const allowGuest =
      kDebugMode &&
      bool.fromEnvironment('ALLOW_DEV_GUEST', defaultValue: kDebugMode);
  static const callback = 'br.com.desvape.desvape://auth/callback';
  static const privacyUrl = LegalLinks.privacy;
  static const termsUrl = LegalLinks.terms;
  static const supportUrl = LegalLinks.support;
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
    // A URL is only a candidate. Recovery starts after the SDK validates it
    // and emits passwordRecovery, never from an untrusted path alone.
    return accepted;
  }
}
