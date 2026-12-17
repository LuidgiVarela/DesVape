/// Public product URLs: one source for Settings and the paywall on both OSes.
abstract final class LegalLinks {
  static const privacy = 'https://desvape.app.br/privacy.html';
  static const terms = 'https://desvape.app.br/terms.html';
  static const support = 'https://desvape.app.br/support.html';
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
