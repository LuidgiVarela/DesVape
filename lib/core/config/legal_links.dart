/// Public product URLs: one source for Settings and the paywall on both OSes.
abstract final class LegalLinks {
  static const privacy =
      'https://luidgivarela.github.io/desvape-legal/privacy.html';
  static const terms =
      'https://luidgivarela.github.io/desvape-legal/terms.html';
  static const support =
      'https://luidgivarela.github.io/desvape-legal/support.html';
}

Future<bool> tryPublicLink(
  String value,
  Future<bool> Function(Uri) launch,
) async {
  final uri = Uri.tryParse(value);
  if (uri == null ||
      uri.scheme != 'https' ||
      uri.host.isEmpty ||
      uri.userInfo.isNotEmpty) {
    return false;
  }
  try {
    return await launch(uri);
  } catch (_) {
    return false;
  }
}
