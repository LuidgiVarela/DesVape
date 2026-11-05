import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';

class AppleChallenge {
  AppleChallenge() : nonce = _random(), state = _random();
  final String nonce, state;
  String get hashedNonce => sha256.convert(utf8.encode(nonce)).toString();
  bool accepts(String? returnedState) => returnedState == state;
  static String _random() {
    final random = Random.secure();
    return base64UrlEncode(List.generate(32, (_) => random.nextInt(256)))
        .replaceAll('=', '');
  }
}
