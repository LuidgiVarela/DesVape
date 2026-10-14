import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Optional, offline feedback. Audio failure must never affect the mascot.
abstract final class MascotSound {
  static const _channel = MethodChannel('desvape/mascot_sound');

  static const sounds = [
    'happy1',
    'happy2',
    'curious',
    'calm',
    'attention',
    'celebrate',
  ];
  static Future<void> play({
    String sound = 'happy1',
    bool enabled = true,
  }) async {
    if (kIsWeb || !enabled || !sounds.contains(sound)) return;
    try {
      if (defaultTargetPlatform == TargetPlatform.iOS ||
          defaultTargetPlatform == TargetPlatform.android) {
        await _channel.invokeMethod<void>('play', sound);
      }
    } on PlatformException {
      // No sound is preferable to interrupting the interaction.
    } on MissingPluginException {
      // Tests/unsupported hosts have no native audio implementation.
    }
  }
}
