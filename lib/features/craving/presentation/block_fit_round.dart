import 'dart:math';

typedef Cell = (int, int);

class BlockPiece {
  const BlockPiece(this.cells);
  final List<Cell> cells;

  // A rotated L can have an empty upper-left corner. Only painted board
  // cells receive taps, so use the leftmost cell of the piece's top row.
  Cell anchorForTap(Cell tap) {
    final offset = cells.where((c) => c.$1 == 0).map((c) => c.$2).reduce(min);
    return (tap.$1, tap.$2 - offset);
  }
}

class FitLevel {
  const FitLevel(this.rows, this.pieces, this.solution);
  final List<String> rows;
  final List<BlockPiece> pieces;
  final List<Cell> solution;
  Set<Cell> get targets => {
    for (var r = 0; r < rows.length; r++)
      for (var c = 0; c < rows[r].length; c++)
        if (rows[r][c] == '#') (r, c),
  };
}

/// Authored silhouettes and solutions, independently checked by tests.
/// Whole-board transformations preserve the authored tiling.
abstract final class FitLevels {
  static FitLevel at(int index) {
    if (index < all.length) return all[index];
    final base = all[index % all.length];
    final variant = (index ~/ all.length + index % all.length) % 8;
    Cell transform(Cell cell) {
      var (r, c) = cell;
      if (variant >= 4) c = 4 - c;
      for (var i = 0; i < variant % 4; i++) {
        (r, c) = (c, 4 - r);
      }
      return (r, c);
    }

    final order = List.generate(base.pieces.length, (i) => i)
      ..shuffle(Random(index));
    final pieces = <BlockPiece>[];
    final anchors = <Cell>[];
    final rows = List.generate(5, (_) => List.filled(5, '.'));
    for (final i in order) {
      final (r, c) = base.solution[i];
      final cells = [
        for (final (dy, dx) in base.pieces[i].cells)
          transform((r + dy, c + dx)),
      ];
      final y = cells.map((p) => p.$1).reduce(min);
      final x = cells.map((p) => p.$2).reduce(min);
      anchors.add((y, x));
      pieces.add(BlockPiece([for (final (a, b) in cells) (a - y, b - x)]));
      for (final (a, b) in cells) {
        rows[a][b] = '#';
      }
    }
    return FitLevel([for (final row in rows) row.join()], pieces, anchors);
  }

  static const h2 = BlockPiece([(0, 0), (0, 1)]);
  static const h3 = BlockPiece([(0, 0), (0, 1), (0, 2)]);
  static const v2 = BlockPiece([(0, 0), (1, 0)]);
  static const v3 = BlockPiece([(0, 0), (1, 0), (2, 0)]);
  static const corner = BlockPiece([(0, 0), (1, 0), (1, 1)]);
  static const square = BlockPiece([(0, 0), (0, 1), (1, 0), (1, 1)]);
  static const all = [
    FitLevel(['.###.', '.....', '##.#.', '##.#.', '.....'], [h3, square, v2], [
      (0, 1),
      (2, 0),
      (2, 3),
    ]),
    FitLevel(['#.###', '##...', '.##..', '.....', '.....'], [corner, h3, h2], [
      (0, 0),
      (0, 2),
      (2, 1),
    ]),
    FitLevel(['.##..', '.##.#', '....#', '###.#', '.....'], [square, v3, h3], [
      (0, 1),
      (1, 4),
      (3, 0),
    ]),
    FitLevel(
      ['##...', '..#..', '#.##.', '#....', '#.##.'],
      [h2, corner, v3, h2],
      [(0, 0), (1, 2), (2, 0), (4, 2)],
    ),
    FitLevel(
      ['#.##.', '#.##.', '#....', '.#.##', '.##..'],
      [v3, square, corner, h2],
      [(0, 0), (0, 2), (3, 1), (3, 3)],
    ),
    FitLevel(
      ['###.#', '....#', '.##..', '.###.', '...##'],
      [h3, v2, square, corner],
      [(0, 0), (0, 4), (2, 1), (3, 3)],
    ),
    FitLevel(
      ['.#...', '.##..', '#####', '##..#', '....#'],
      [corner, square, h3, v2],
      [(0, 1), (2, 0), (2, 2), (3, 4)],
    ),
    FitLevel(
      ['.###.', '#....', '##.##', '.#.##', '.#...'],
      [h3, corner, square, v2],
      [(0, 1), (1, 0), (2, 3), (3, 1)],
    ),
    FitLevel(
      ['##.#.', '...#.', '#..##', '##.##', '.###.'],
      [h2, v2, corner, square, h3],
      [(0, 0), (0, 3), (2, 0), (2, 3), (4, 1)],
    ),
    FitLevel(
      ['.###.', '#.##.', '#.##.', '#..#.', '##.##'],
      [h3, v3, square, corner, h2],
      [(0, 1), (1, 0), (1, 2), (3, 3), (4, 0)],
    ),
    FitLevel(
      ['#####', '##..#', '.#..#', '.##.#', '..##.'],
      [square, h3, corner, v3, h2],
      [(0, 0), (0, 2), (2, 1), (1, 4), (4, 2)],
    ),
    FitLevel(
      ['#..##', '#.##.', '#.##.', '#....', '#####'],
      [v3, h2, square, corner, h3],
      [(0, 0), (0, 3), (1, 2), (3, 0), (4, 2)],
    ),
  ];
}

class BlockFitRound {
  BlockFitRound({int levelIndex = 0}) : level = FitLevels.at(levelIndex);
  static const size = 5;
  final FitLevel level;
  final Map<int, Cell> _placements = {};
  final List<Map<int, Cell>> _history = [];
  bool get canUndo => _history.isNotEmpty;
  List<BlockPiece> get pieces => level.pieces;
  Map<int, Cell> get placements => Map.unmodifiable(_placements);
  Set<Cell> get occupied => {
    for (final entry in _placements.entries)
      ...footprint(entry.key, entry.value),
  };
  bool get solved =>
      _placements.length == pieces.length &&
      occupied.length == level.targets.length &&
      occupied.containsAll(level.targets);

  Set<Cell> footprint(int index, Cell anchor) => {
    for (final c in pieces[index].cells) (anchor.$1 + c.$1, anchor.$2 + c.$2),
  };

  int? pieceAt(Cell cell) {
    for (final entry in _placements.entries) {
      if (footprint(entry.key, entry.value).contains(cell)) return entry.key;
    }
    return null;
  }

  bool canPlace(int index, Cell anchor) {
    if (index < 0 || index >= pieces.length) return false;
    final cells = footprint(index, anchor);
    return cells.every(
      (c) =>
          c.$1 >= 0 &&
          c.$1 < size &&
          c.$2 >= 0 &&
          c.$2 < size &&
          level.targets.contains(c) &&
          (pieceAt(c) == null || pieceAt(c) == index),
    );
  }

  bool place(int index, Cell anchor) {
    if (!canPlace(index, anchor)) return false;
    _history.add(Map.of(_placements));
    _placements[index] = anchor;
    return true;
  }

  /// Nearest valid footprint to the dragged piece's bounding-box center.
  /// Coordinates and tolerance are in grid-cell units, independent of pixels.
  Cell? snap(int index, double row, double col, {double tolerance = .8}) {
    if (index < 0 || index >= pieces.length || !row.isFinite || !col.isFinite) {
      return null;
    }
    final cells = pieces[index].cells;
    final height = cells.map((c) => c.$1).reduce((a, b) => a > b ? a : b) + 1;
    final width = cells.map((c) => c.$2).reduce((a, b) => a > b ? a : b) + 1;
    Cell? best;
    var distance = tolerance * tolerance;
    for (var r = 0; r < size; r++) {
      for (var c = 0; c < size; c++) {
        if (!canPlace(index, (r, c))) continue;
        final dy = row - (r + height / 2);
        final dx = col - (c + width / 2);
        final d = dx * dx + dy * dy;
        if (d <= distance) {
          best = (r, c);
          distance = d;
        }
      }
    }
    return best;
  }

  bool remove(int index) {
    if (!_placements.containsKey(index)) return false;
    _history.add(Map.of(_placements));
    _placements.remove(index);
    return true;
  }

  void undo() {
    if (!canUndo) return;
    _placements
      ..clear()
      ..addAll(_history.removeLast());
  }

  void reset() {
    _placements.clear();
    _history.clear();
  }

  void hint() {
    if (solved) return;
    final i = List.generate(
      pieces.length,
      (i) => i,
    ).firstWhere((i) => _placements[i] != level.solution[i]);
    _history.add(Map.of(_placements));
    final target = footprint(i, level.solution[i]);
    _placements.removeWhere(
      (j, anchor) =>
          j == i || footprint(j, anchor).intersection(target).isNotEmpty,
    );
    _placements[i] = level.solution[i];
  }
}
