class AccountSession {
  const AccountSession({
    this.id,
    this.email = '',
    this.recovery = false,
    this.guest = false,
    this.linkError = false,
    this.providers = const [],
  });
  final String? id;
  final String email;
  final bool recovery;
  final bool guest;
  final bool linkError;
  final List<String> providers;
  bool get signedIn => id != null;
  String get localScope => id ?? (guest ? 'guest' : 'locked');
}

abstract interface class AccountRepository {
  AccountSession get current;
  Stream<AccountSession> get changes;
  Future<bool> signUp(String email, String password);
  Future<void> signIn(String email, String password);
  Future<void> signOut();
  Future<void> recover(String email);
  Future<void> updatePassword(String password);
}

enum SocialProvider { apple, google }

class ProviderUnavailable implements Exception {
  const ProviderUnavailable();
}

class ProviderCancelled implements Exception {
  const ProviderCancelled();
}

class ProviderLaunchFailed implements Exception {
  const ProviderLaunchFailed();
}

/// Optional capability implemented by the same Supabase account repository.
abstract interface class SocialAccountRepository {
  bool available(SocialProvider provider);
  Future<void> signInProvider(SocialProvider provider);
}

abstract final class AccountValidation {
  static bool email(String value) =>
      RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(value.trim());
  static bool password(String value) =>
      value.length >= 8 && value.length <= 128;
}
