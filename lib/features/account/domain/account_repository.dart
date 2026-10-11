class AccountSession {
  const AccountSession({
    this.id,
    this.email = '',
    this.recovery = false,
    this.guest = false,
    this.linkError = false,
  });
  final String? id;
  final String email;
  final bool recovery;
  final bool guest;
  final bool linkError;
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

abstract final class AccountValidation {
  static bool email(String value) =>
      RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(value.trim());
  static bool password(String value) =>
      value.length >= 8 && value.length <= 128;
}
