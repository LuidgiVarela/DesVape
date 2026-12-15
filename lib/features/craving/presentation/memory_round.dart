import 'dart:math';

/// Ephemeral presentation state. No scores, saved games or automatic replay.
class MemoryRound {
  MemoryRound({Random? random, int pairs = 8})
    : cards = List<int>.unmodifiable(
        List<int>.generate(pairs.clamp(2, 8) * 2, (index) => index ~/ 2)
          ..shuffle(random),
      );

  MemoryRound._(this.cards);

  factory MemoryRound.at(int index) {
    if (index < 12) {
      return MemoryRound(pairs: 3 + index ~/ 2, random: Random(73 + index));
    }
    // Alternate board sizes and cycle the symbol window before repeating it.
    final pairs = const [4, 6, 5, 7][index % 4];
    final offset = (index ~/ 4 + index % 4 * 3) % 8;
    final deck = List.generate(pairs * 2, (i) => (offset + i ~/ 2) % 8)
      ..shuffle(Random(73 + index));
    return MemoryRound._(List.unmodifiable(deck));
  }

  final List<int> cards;
  final Set<int> matched = {};
  int? first;
  int? second;
  bool get solved => matched.length == cards.length;
  bool get waiting => second != null;
  bool visible(int index) =>
      matched.contains(index) || first == index || second == index;

  bool reveal(int index) {
    if (index < 0 ||
        index >= cards.length ||
        waiting ||
        visible(index) ||
        solved) {
      return false;
    }
    if (first == null) {
      first = index;
    } else if (cards[first!] == cards[index]) {
      matched.addAll([first!, index]);
      first = null;
    } else {
      second = index;
    }
    return true;
  }

  void hideMismatch() {
    if (!waiting) return;
    first = null;
    second = null;
  }
}
