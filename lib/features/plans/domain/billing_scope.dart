/// Serializes the global store SDK, including identity changes. Results from an
/// old account are discarded; queued purchases from that account never start.
class BillingScope {
  String? owner;
  int _epoch = 0;
  Future<void> _tail = Future.value();
  int bind(String? value) {
    if (value != owner) {
      owner = value;
      _epoch++;
    }
    return _epoch;
  }

  void check(String? value, int epoch) {
    if (owner != value || epoch != _epoch) {
      throw StateError('Billing account changed');
    }
  }

  Future<T> run<T>(String? value, int epoch, Future<T> Function() action) {
    final result = _tail.then((_) async {
      check(value, epoch);
      final result = await action();
      check(value, epoch);
      return result;
    });
    _tail = result.then<void>((_) {}, onError: (Object _, StackTrace _) {});
    return result;
  }
}
