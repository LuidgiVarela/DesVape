import 'dart:async';
import 'dart:io';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/observability/product_events.dart';

String authFeedback(Object error, AppLocalizations s) {
  productTelemetry.failure(FailureArea.auth);
  if (error is SocketException ||
      error is TimeoutException ||
      error is AuthRetryableFetchException) {
    return s.authNetworkError;
  }
  if (error is AuthException) {
    if (error is AuthPKCEGrantCodeExchangeError ||
        error.statusCode == 'otp_expired') {
      return s.authExpiredLink;
    }
    return switch (error.code) {
      'invalid_credentials' => s.authInvalidCredentials,
      'email_not_confirmed' => s.authUnconfirmed,
      'over_email_send_rate_limit' ||
      'over_request_rate_limit' => s.authRateLimit,
      'weak_password' || 'same_password' => s.authPasswordRejected,
      'signup_disabled' || 'email_provider_disabled' => s.authSignupUnavailable,
      'email_address_invalid' ||
      'email_address_not_authorized' => s.authEmailRejected,
      'user_already_exists' || 'email_exists' => s.authExistingAccount,
      'otp_expired' ||
      'flow_state_expired' ||
      'flow_state_not_found' ||
      'bad_code_verifier' => s.authExpiredLink,
      _ => s.authError,
    };
  }
  return s.authError;
}
