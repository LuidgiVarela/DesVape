import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const sessionVault = FlutterSecureStorage();

class SecureSessionUnavailable implements Exception {
  const SecureSessionUnavailable();
}

class SecureSessionStorage extends LocalStorage {
  const SecureSessionStorage(this.namespace);
  final String namespace;
  String get _key => 'desvape.$namespace.session';
  @override
  Future<void> initialize() async {
    // Check read/write access before enabling Auth. Never fall back to plaintext
    // or delete an existing session when Keychain/Keystore is unavailable.
    final probe = 'desvape.$namespace.storage-check';
    try {
      await sessionVault.write(key: probe, value: 'ok');
      if (await sessionVault.read(key: probe) != 'ok') {
        throw const SecureSessionUnavailable();
      }
      await sessionVault.delete(key: probe);
    } catch (_) {
      throw const SecureSessionUnavailable();
    }
  }

  @override
  Future<bool> hasAccessToken() => sessionVault.containsKey(key: _key);
  @override
  Future<String?> accessToken() => sessionVault.read(key: _key);
  @override
  Future<void> persistSession(String persistSessionString) =>
      sessionVault.write(key: _key, value: persistSessionString);
  @override
  Future<void> removePersistedSession() => sessionVault.delete(key: _key);
}

class SecurePkceStorage extends GotrueAsyncStorage {
  SecurePkceStorage(this.namespace);
  final String namespace;
  String _key(String key) => 'desvape.$namespace.pkce.$key';
  @override
  Future<String?> getItem({required String key}) =>
      sessionVault.read(key: _key(key));
  @override
  Future<void> setItem({required String key, required String value}) =>
      sessionVault.write(key: _key(key), value: value);
  @override
  Future<void> removeItem({required String key}) =>
      sessionVault.delete(key: _key(key));
}
