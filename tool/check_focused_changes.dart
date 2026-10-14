// SDK-only checks when native SQLite test hooks cannot download.
import 'package:desvape/features/craving/presentation/block_fit_round.dart';
import 'package:desvape/features/progress/presentation/history_series.dart';
import 'package:desvape/features/journey/domain/models.dart';
import '../test/support/fixtures.dart';

void check(bool value, String label) {
  if (!value) throw StateError(label);
}

void main() {
  for (var n = 0; n < FitLevels.all.length; n++) {
    final game = BlockFitRound(levelIndex: n);
    for (var i = 0; i < game.pieces.length; i++) {
      final cells = game.pieces[i].cells;
      final h = cells.map((c) => c.$1).reduce((a, b) => a > b ? a : b) + 1;
      final w = cells.map((c) => c.$2).reduce((a, b) => a > b ? a : b) + 1;
      final a = game.level.solution[i];
      final result = game.snap(i, a.$1 + h / 2 + .25, a.$2 + w / 2 - .2);
      check(result == a && game.place(i, result!), 'level $n piece $i');
    }
    check(game.solved, 'solved $n');
    check(game.snap(0, -10, -10) == null, 'far rejected');
  }
  final collision = BlockFitRound(levelIndex: 6)..place(1, (2, 0));
  check(collision.snap(2, 2.5, 1.5, tolerance: .2) == null, 'collision');
  check(BlockFitRound().snap(1, 0, 0) == null, 'silhouette edge');
  for (final goal in GoalType.values) {
    final series = historySeries(
      snapshot(
        goal: goal,
        days: [
          progressDay(start, puffs: 3),
          progressDay(DateTime(2026, 10, 9)),
          progressDay(DateTime(2026, 10, 8), recorded: false, cravings: 1),
        ],
      ),
      start,
    );
    check(series.last.value == 3, 'puffs $goal');
    check(series[26].value == 0, 'explicit zero $goal');
    check(series[25].value == null, 'unknown $goal');
  }
  // ignore: avoid_print
  print(
    'Passed: 12 silhouette solutions with snap, distance, collision, edge; puffs/zero/unknown for both goals.',
  );
}
