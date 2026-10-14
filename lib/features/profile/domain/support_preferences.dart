class SupportPreferences {
  const SupportPreferences({this.reasons = const [], this.soundEnabled = true});
  final List<String> reasons;
  final bool soundEnabled;

  static List<String> cleanReasons(Iterable<String> input) {
    final result = input
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();
    if (result.length > 8 ||
        result.any(
          (s) => s.runes.length > 120 || RegExp(r'[\x00-\x1F\x7F]').hasMatch(s),
        )) {
      throw ArgumentError('Invalid reasons');
    }
    return List.unmodifiable(result);
  }
}
