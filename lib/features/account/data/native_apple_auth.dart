import 'package:sign_in_with_apple/sign_in_with_apple.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../domain/account_repository.dart';
import '../domain/apple_challenge.dart';

typedef AppleCredentialRequest =
    Future<AuthorizationCredentialAppleID> Function({
      required String nonce,
      required String state,
    });

class NativeAppleAuth {
  const NativeAppleAuth(this.client, {this.request = requestNative});
  final SupabaseClient client;
  final AppleCredentialRequest request;
  static Future<AuthorizationCredentialAppleID> requestNative({
    required String nonce,
    required String state,
  }) async {
    if (!await SignInWithApple.isAvailable()) throw const ProviderUnavailable();
    return SignInWithApple.getAppleIDCredential(
      scopes: [
        AppleIDAuthorizationScopes.email,
        AppleIDAuthorizationScopes.fullName,
      ],
      nonce: nonce,
      state: state,
    );
  }

  Future<void> signIn() async {
    if (client.auth.currentSession != null) {
      throw StateError('Already signed in');
    }
    final challenge = AppleChallenge();
    late AuthorizationCredentialAppleID credential;
    try {
      credential = await request(
        nonce: challenge.hashedNonce,
        state: challenge.state,
      );
    } on SignInWithAppleAuthorizationException catch (error) {
      if (error.code == AuthorizationErrorCode.canceled) {
        throw const ProviderCancelled();
      }
      rethrow;
    }
    if (!challenge.accepts(credential.state) ||
        credential.identityToken == null ||
        credential.identityToken!.isEmpty) {
      throw const AuthException('Apple authorization invalid');
    }
    // Another provider could have completed while the native sheet was open.
    if (client.auth.currentSession != null) throw StateError('Account changed');
    final response = await client.auth.signInWithIdToken(
      provider: OAuthProvider.apple,
      idToken: credential.identityToken!,
      nonce: challenge.nonce,
    );
    final user = response.user;
    if (user == null || response.session == null) {
      throw const AuthException('Apple session missing');
    }
    // Apple provides these fields only on first authorization. Never touch
    // avatar or overwrite profile data. Auth metadata is a fallback only.
    final name = [credential.givenName, credential.familyName]
        .whereType<String>()
        .map((v) => v.trim())
        .where((v) => v.isNotEmpty)
        .join(' ');
    final existing =
        user.userMetadata?['full_name'] ?? user.userMetadata?['name'];
    if (name.isEmpty || (existing is String && existing.trim().isNotEmpty)) {
      return;
    }
    try {
      final profile = await client
          .from('profiles')
          .select('display_name')
          .eq('id', user.id)
          .maybeSingle();
      if ((profile?['display_name'] as String? ?? '').trim().isNotEmpty ||
          client.auth.currentUser?.id != user.id) {
        return;
      }
      await client.auth.updateUser(UserAttributes(data: {'full_name': name}));
    } catch (_) {
      /* Optional name enrichment must not turn a valid login into an error. */
    }
  }
}
