import 'package:desvape/features/craving/presentation/memory_round.dart';
import 'package:desvape/features/distractions/domain/paths_game.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'garden decks are repeatable, varied and have exactly two of each symbol',
    () {
      final recent = <String>[];
      for (var i = 0; i < 1000; i++) {
        final round = MemoryRound.at(i);
        expect(MemoryRound.at(i).cards, round.cards);
        final layout = round.cards.join();
        expect(recent, isNot(contains(layout)));
        recent.add(layout);
        if (recent.length > 16) recent.removeAt(0);
        for (final symbol in round.cards.toSet()) {
          expect(symbol, inInclusiveRange(0, 7));
          expect(round.cards.where((x) => x == symbol), hasLength(2));
          round.reveal(round.cards.indexOf(symbol));
          round.reveal(round.cards.lastIndexOf(symbol));
        }
        expect(round.solved, isTrue);
      }
    },
  );
  test('paths have a connected solution and varied endpoints', () {
    final recent = <String>[];
    for (var i = 12; i < 1012; i++) {
      final level = PathLevels.at(i);
      expect(level.initial, PathLevels.at(i).initial);
      final key = '${level.route.first}-${level.route.last}';
      expect(recent, isNot(contains(key)));
      recent.add(key);
      if (recent.length > 15) recent.removeAt(0);
      final game = PathsGame(level);
      expect(game.solved, isFalse);
      for (var j = 0; j < 6; j++) {
        game.hint();
      }
      expect(game.solved, isTrue, reason: 'phase $i');
    }
  });
}
