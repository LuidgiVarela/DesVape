import 'package:desvape/features/distractions/domain/paths_game.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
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
