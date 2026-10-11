import 'package:desvape/core/auth/secure_session_storage.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('plugins.it_nomads.com/flutter_secure_storage');
  const storage = SecureSessionStorage('test');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  tearDown(() => messenger.setMockMethodCallHandler(channel, null));

  test(
    'secure startup checks read/write without removing a stored session',
    () async {
      final values = <String, String>{
        'desvape.test.session': 'existing-session',
      };
      messenger.setMockMethodCallHandler(channel, (call) async {
        final key = call.arguments['key'] as String;
        switch (call.method) {
          case 'write':
            values[key] = call.arguments['value'] as String;
            return null;
          case 'read':
            return values[key];
          case 'delete':
            values.remove(key);
            return null;
          case 'containsKey':
            return values.containsKey(key);
        }
        throw UnimplementedError(call.method);
      });
      await storage.initialize();
      expect(values, {'desvape.test.session': 'existing-session'});
      expect(await storage.hasAccessToken(), isTrue);
    },
  );

  test(
    'missing Keychain entitlement fails closed, without plaintext fallback',
    () async {
      messenger.setMockMethodCallHandler(channel, (_) async {
        throw PlatformException(code: '-34018');
      });
      await expectLater(
        storage.initialize(),
        throwsA(isA<SecureSessionUnavailable>()),
      );
    },
  );
}
