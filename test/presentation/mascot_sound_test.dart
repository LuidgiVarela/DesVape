import 'package:desvape/shared/widgets/mascot_sound.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('desvape/mascot_sound');
  tearDown(() {
    debugDefaultTargetPlatformOverride = null;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });
  test('iOS greeting uses native offline channel', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    final calls = <String>[];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          calls.add(call.method);
          return null;
        });
    await MascotSound.play();
    expect(calls, ['play']);
  });
  test('disabled sounds never reach native audio', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    final calls = <MethodCall>[];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          calls.add(call);
          return null;
        });
    await MascotSound.play(enabled: false, sound: 'celebrate');
    await MascotSound.play(sound: '../invalid');
    expect(calls, isEmpty);
    for (final sound in MascotSound.sounds) {
      await MascotSound.play(sound: sound);
    }
    expect(calls.map((call) => call.arguments), MascotSound.sounds);
  });
  test('missing or failed audio never breaks the interaction', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    await expectLater(MascotSound.play(), completes);
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (_) async {
          throw PlatformException(code: 'unavailable');
        });
    await expectLater(MascotSound.play(), completes);
  });
}
