enum QuickAccessAction { puff, craving }

/// Untrusted navigation input. A link never constitutes permission to write data.
class QuickAccessRequest {
  const QuickAccessRequest(this.action, this.id);
  final QuickAccessAction action;
  final String id;

  static QuickAccessRequest? parse(String value) {
    final uri = Uri.tryParse(value);
    if (uri == null ||
        uri.scheme != 'br.com.desvape.desvape' ||
        uri.host != 'quick-access' ||
        uri.userInfo.isNotEmpty ||
        uri.hasPort ||
        uri.hasFragment) {
      return null;
    }
    final action = switch (uri.path) {
      '/puff' => QuickAccessAction.puff,
      '/craving' => QuickAccessAction.craving,
      _ => null,
    };
    final ids = uri.queryParametersAll['id'];
    if (action == null || ids == null || ids.length != 1) return null;
    if (!RegExp(
      r'^[a-fA-F0-9]{8}-[a-fA-F0-9]{4}-[a-fA-F0-9]{4}-[a-fA-F0-9]{4}-[a-fA-F0-9]{12}$',
    ).hasMatch(ids.single)) {
      return null;
    }
    return QuickAccessRequest(action, ids.single.toLowerCase());
  }

  String get location => action == QuickAccessAction.craving
      ? '/vontade'
      : '/acesso-rapido/puff?id=$id';
}

/// Memory only: the latest explicit request wins, expires, and is consumed once.
class QuickAccessInbox {
  QuickAccessRequest? _pending;
  DateTime? _receivedAt;
  final _seen = <String>[];
  static const lifetime = Duration(minutes: 5);

  bool receive(String url, DateTime now) {
    final request = QuickAccessRequest.parse(url);
    if (request == null) return false;
    final key = '${request.id}:${request.action.name}';
    if (_seen.contains(key)) return false;
    _seen.add(key);
    if (_seen.length > 32) _seen.removeAt(0);
    _pending = request;
    _receivedAt = now;
    return true;
  }

  QuickAccessRequest? take(DateTime now, {required bool ready}) {
    final received = _receivedAt;
    if (received != null && now.difference(received) >= lifetime) clear();
    if (!ready) return null;
    final request = _pending;
    clear();
    return request;
  }

  void clear() {
    _pending = null;
    _receivedAt = null;
  }
}
