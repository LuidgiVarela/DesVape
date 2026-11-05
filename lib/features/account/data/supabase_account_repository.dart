import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter/foundation.dart';

import 'native_apple_auth.dart';

import '../../../core/config/app_config.dart';
import '../domain/account_repository.dart';

class SupabaseAccountRepository
    implements AccountRepository, SocialAccountRepository {
  SupabaseAccountRepository(this.client);
  final SupabaseClient client;
  @override
  bool available(SocialProvider provider) => switch (provider) {
    SocialProvider.apple =>
      AppConfig.appleSignIn &&
          !kIsWeb &&
          defaultTargetPlatform == TargetPlatform.iOS,
    SocialProvider.google => AppConfig.googleSignIn,
  };
  @override
  Future<void> signInProvider(SocialProvider provider) async {
    if (!available(provider)) throw const ProviderUnavailable();
    // This is sign-in, not identity linking. Never replace a logged-in account.
    if (client.auth.currentSession != null) {
      throw StateError('Already signed in');
    }
    AppConfig.recoveryLink = false;
    if (provider == SocialProvider.apple) {
      await NativeAppleAuth(client).signIn();
      return;
    }
    final launched = await client.auth.signInWithOAuth(
      OAuthProvider.google,
      redirectTo: AppConfig.callback,
      authScreenLaunchMode: LaunchMode.externalApplication,
    );
    if (!launched) throw const ProviderLaunchFailed();
    // Navigation waits for onAuthStateChange; opening a browser is not login.
  }

  AccountSession _session({bool recovery = false}) => AccountSession(
    id: client.auth.currentUser?.id,
    email: client.auth.currentUser?.email ?? '',
    providers: List.unmodifiable(
      client.auth.currentUser?.identities?.map((i) => i.provider).toSet() ??
          <String>{},
    ),
    recovery:
        client.auth.currentUser != null && (recovery || AppConfig.recoveryLink),
  );
  @override
  AccountSession get current => _session();
  @override
  Stream<AccountSession> get changes => client.auth.onAuthStateChange.map((
    event,
  ) {
    if (event.event == AuthChangeEvent.passwordRecovery &&
        event.session != null) {
      AppConfig.recoveryLink = true;
    }
    if (event.event == AuthChangeEvent.signedOut) {
      AppConfig.recoveryLink = false;
    }
    return _session(recovery: event.event == AuthChangeEvent.passwordRecovery);
  });
  @override
  Future<bool> signUp(String email, String password) async {
    final response = await client.auth.signUp(
      email: email.trim(),
      password: password,
      emailRedirectTo: AppConfig.callback,
    );
    return response.session != null;
  }

  @override
  Future<void> signIn(String email, String password) async {
    AppConfig.recoveryLink = false;
    await client.auth.signInWithPassword(
      email: email.trim(),
      password: password,
    );
  }

  @override
  Future<void> signOut() async {
    try {
      await client.auth.signOut(scope: SignOutScope.local);
    } catch (_) {
      if (client.auth.currentSession != null) rethrow;
    }
  }

  @override
  Future<void> recover(String email) => client.auth.resetPasswordForEmail(
    email.trim(),
    redirectTo: AppConfig.recoveryCallback,
  );
  @override
  Future<void> updatePassword(String password) async {
    await client.auth.updateUser(UserAttributes(password: password));
    AppConfig.recoveryLink = false;
  }
}
