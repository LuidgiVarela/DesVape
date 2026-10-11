import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/config/app_config.dart';
import '../domain/account_repository.dart';

class SupabaseAccountRepository implements AccountRepository {
  SupabaseAccountRepository(this.client);
  final SupabaseClient client;
  AccountSession _session({bool recovery = false}) => AccountSession(
    id: client.auth.currentUser?.id,
    email: client.auth.currentUser?.email ?? '',
    recovery:
        client.auth.currentUser != null && (recovery || AppConfig.recoveryLink),
  );
  @override
  AccountSession get current => _session();
  @override
  Stream<AccountSession> get changes => client.auth.onAuthStateChange.map((
    event,
  ) {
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
