import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/config/app_config.dart';
import '../../../core/observability/product_events.dart';
import '../data/supabase_account_repository.dart';
import '../domain/account_repository.dart';

final supabaseClientProvider = Provider<SupabaseClient?>((ref) => null);

enum AccountStartupIssue { configuration, secureStorage, initialization }

final accountStartupIssueProvider = Provider<AccountStartupIssue>(
  (ref) => AccountStartupIssue.configuration,
);
final allowGuestProvider = Provider<bool>((ref) => AppConfig.allowGuest);
final accountRepositoryProvider = Provider<AccountRepository?>((ref) {
  final client = ref.watch(supabaseClientProvider);
  return client == null ? null : SupabaseAccountRepository(client);
});
final accountProvider = NotifierProvider<AccountController, AccountSession>(
  AccountController.new,
);

class AccountController extends Notifier<AccountSession> {
  @override
  AccountSession build() {
    final repository = ref.watch(accountRepositoryProvider);
    final subscription = repository?.changes.listen(
      (next) => state = next,
      onError: (Object error) => state = AccountSession(
        id: state.id,
        email: state.email,
        guest: state.guest,
        recovery: state.recovery,
        linkError: true,
        providers: state.providers,
      ),
    );
    ref.onDispose(() => subscription?.cancel());
    return repository?.current ?? const AccountSession();
  }

  AccountRepository get _repo =>
      ref.read(accountRepositoryProvider) ??
      (throw StateError('Account service unavailable'));
  Future<bool> signUp(String email, String password) async {
    productTelemetry.event(ProductEvent.signupStarted);
    final immediate = await _repo.signUp(email, password);
    productTelemetry.event(ProductEvent.signupCompleted);
    state = _repo.current;
    return immediate;
  }

  Future<void> signIn(String email, String password) async {
    await _repo.signIn(email, password);
    state = _repo.current;
  }

  Future<void> signOut() async {
    if (!state.guest) await _repo.signOut();
    state = const AccountSession();
  }

  Future<void> recover(String email) => _repo.recover(email);
  Future<void> signInProvider(SocialProvider provider) async {
    final repo = _repo;
    if (state.signedIn) throw StateError('Already signed in');
    if (repo is! SocialAccountRepository) throw const ProviderUnavailable();
    // Clear a failed callback notice when explicitly starting a new attempt.
    state = AccountSession(guest: state.guest);
    await (repo as SocialAccountRepository).signInProvider(provider);
  }

  Future<void> updatePassword(String password) async {
    await _repo.updatePassword(password);
    state = _repo.current;
  }

  void enterGuest() {
    if (ref.read(allowGuestProvider)) state = const AccountSession(guest: true);
  }
}
