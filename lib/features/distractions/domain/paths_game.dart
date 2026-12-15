import 'dart:math';

/// Ports: north, east, south, west.
int rotatePorts(int ports) => ((ports << 1) & 15) | (ports >> 3);

class PathLevel {
  PathLevel(this.size, this.route, this.turns, {this.branches = const {}}) {
    solution = List.filled(size * size, 5);
    for (var i = 0; i < route.length; i++) {
      final cell = route[i];
      int portTo(int other) => other == cell - size
          ? 1
          : other == cell + 1
          ? 2
          : other == cell + size
          ? 4
          : 8;
      solution[cell] =
          (i == 0 ? 8 : portTo(route[i - 1])) |
          (i == route.length - 1 ? 2 : portTo(route[i + 1])) |
          (branches[cell] ?? 0);
    }
    initial = List.of(solution);
    for (final entry in turns.entries) {
      for (var n = 0; n < entry.value; n++) {
        initial[entry.key] = rotatePorts(initial[entry.key]);
      }
    }
  }
  final int size;
  final List<int> route;
  final Map<int, int> turns, branches;
  late final List<int> solution, initial;
}

abstract final class PathLevels {
  static PathLevel at(int index) {
    if (index < all.length) return all[index];
    final ordinal = index - all.length;
    final random = Random(index);
    // A permutation of the 16 entry/exit pairs keeps nearby boards distinct.
    final pair = (ordinal * 7 + 6) % 16;
    var row = pair ~/ 4;
    final route = <int>[];
    for (var col = 0; col < 4; col++) {
      route.add(row * 4 + col);
      final target = col == 3 ? pair % 4 : random.nextInt(4);
      while (row != target) {
        row += (target - row).sign;
        route.add(row * 4 + col);
      }
    }
    // With no west-facing port at the entrance a board cannot start solved.
    final turns = <int, int>{route.first: route[1] < route.first ? 1 : 3};
    final others = route.skip(1).toList()..shuffle(random);
    for (final cell in others.take(2 + random.nextInt(4))) {
      turns[cell] = random.nextBool() ? 1 : 3;
    }
    for (var cell = 0; cell < 16; cell++) {
      if (!route.contains(cell) && random.nextBool()) turns[cell] = 1;
    }
    return PathLevel(4, route, turns);
  }

  static final all = [
    PathLevel(3, [3, 4, 5], {4: 1}),
    PathLevel(3, [0, 1, 4, 5], {1: 1, 4: 2}),
    PathLevel(3, [6, 3, 4, 1, 2], {6: 1, 4: 1, 1: 3}),
    PathLevel(3, [0, 3, 6, 7, 4, 5], {0: 2, 3: 1, 7: 3, 4: 1}),
    PathLevel(3, [3, 0, 1, 2, 5, 8], {3: 1, 0: 3, 2: 1, 5: 1}),
    PathLevel(
      3,
      [6, 7, 4, 3, 0, 1, 2, 5, 8],
      {7: 1, 4: 2, 3: 1, 0: 2, 2: 1, 8: 3},
    ),
    PathLevel(4, [4, 5, 9, 10, 6, 7], {4: 1, 5: 2, 9: 3, 10: 1, 6: 2}),
    PathLevel(
      4,
      [0, 4, 8, 9, 5, 6, 10, 11],
      {0: 1, 8: 2, 9: 1, 5: 3, 6: 1, 10: 2},
    ),
    PathLevel(
      4,
      [12, 8, 4, 5, 9, 10, 6, 2, 3],
      {12: 1, 4: 3, 5: 2, 9: 1, 10: 2, 6: 1, 2: 3},
      branches: {5: 2},
    ),
    PathLevel(
      4,
      [4, 0, 1, 2, 6, 5, 9, 10, 14, 15],
      {4: 1, 0: 2, 2: 3, 6: 1, 5: 2, 9: 3, 10: 1, 14: 2},
      branches: {6: 2, 9: 4},
    ),
    PathLevel(
      4,
      [8, 12, 13, 9, 5, 1, 2, 6, 10, 11],
      {8: 1, 12: 2, 13: 3, 9: 1, 5: 1, 1: 2, 2: 3, 10: 1},
      branches: {6: 10},
    ),
    PathLevel(
      4,
      [0, 1, 5, 4, 8, 9, 13, 14, 10, 6, 7, 11, 15],
      {0: 1, 1: 2, 5: 3, 4: 2, 8: 1, 9: 3, 13: 2, 14: 1, 10: 1, 7: 3, 15: 1},
      branches: {5: 2, 10: 10},
    ),
  ];
}

class PathsGame {
  PathsGame(this.level) : cells = List.of(level.initial);
  final PathLevel level;
  List<int> cells;
  final List<List<int>> _history = [];
  bool get canUndo => _history.isNotEmpty;
  Set<int> get connected {
    final first = level.route.first;
    if (cells[first] & 8 == 0) return {};
    final seen = <int>{first}, queue = [first];
    for (var i = 0; i < queue.length; i++) {
      final cell = queue[i], row = cell ~/ level.size, col = cell % level.size;
      for (final (dr, dc, port, opposite) in [
        (-1, 0, 1, 4),
        (0, 1, 2, 8),
        (1, 0, 4, 1),
        (0, -1, 8, 2),
      ]) {
        final r = row + dr, c = col + dc;
        if (r < 0 || c < 0 || r >= level.size || c >= level.size) continue;
        final next = r * level.size + c;
        if (cells[cell] & port != 0 &&
            cells[next] & opposite != 0 &&
            seen.add(next)) {
          queue.add(next);
        }
      }
    }
    return seen;
  }

  bool get solved =>
      cells[level.route.last] & 2 != 0 && connected.contains(level.route.last);
  void rotate(int index) {
    if (index < 0 || index >= cells.length || solved) return;
    _history.add(List.of(cells));
    cells[index] = rotatePorts(cells[index]);
  }

  void undo() {
    if (canUndo) cells = _history.removeLast();
  }

  void reset() {
    cells = List.of(level.initial);
    _history.clear();
  }

  void hint() {
    if (solved) return;
    final index = level.route.firstWhere(
      (i) => cells[i] != level.solution[i],
      orElse: () => -1,
    );
    if (index < 0) return;
    _history.add(List.of(cells));
    cells[index] = level.solution[index];
  }
}
