typedef Cell = (int, int);

class BlockPiece {
  const BlockPiece(this.cells, this.solution);
  final List<Cell> cells;
  final Cell solution;
}

/// Finite placement puzzle: no falling pieces, score, currency or endless loop.
class BlockFitRound {
  static const size = 5;
  static const layouts = [
    [
      BlockPiece([(0, 0), (0, 1)], (0, 0)),
      BlockPiece([(0, 0), (0, 1), (0, 2)], (1, 2)),
      BlockPiece([(0, 0), (1, 0), (1, 1)], (2, 0)),
      BlockPiece([(0, 0), (0, 1)], (4, 1)),
    ],
    [
      BlockPiece([(0, 0), (1, 0), (2, 0), (2, 1)], (0, 0)),
      BlockPiece([(0, 0), (0, 1), (1, 0), (1, 1)], (1, 3)),
      BlockPiece([(0, 0), (0, 1), (0, 2), (1, 1)], (3, 1)),
    ],
    [
      BlockPiece([(0, 0), (1, 0), (1, 1), (2, 1)], (0, 0)),
      BlockPiece([(0, 0), (0, 1), (0, 2)], (0, 2)),
      BlockPiece([(0, 0), (1, 0)], (2, 4)),
      BlockPiece([(0, 0), (0, 1), (1, 0), (1, 1)], (3, 0)),
      BlockPiece([(0, 0), (0, 1)], (4, 3)),
    ],
  ];
  int stage = 0;
  int lines = 0;
  final Set<Cell> occupied = {};
  final Set<int> used = {};
  Set<Cell> lastCleared = {};
  List<BlockPiece> get pieces => layouts[stage];
  int get target => stage + 2;
  bool get complete => lines >= target;
  bool get solved => stage == 2 && complete;
  bool get stuck =>
      !complete &&
      ![
        for (var i = 0; i < pieces.length; i++)
          if (!used.contains(i)) i,
      ].any(
        (i) => [
          for (var r = 0; r < size; r++)
            for (var c = 0; c < size; c++) (r, c),
        ].any((cell) => canPlace(i, cell)),
      );
  BlockFitRound() {
    resetStage();
  }
  void resetStage() {
    occupied.clear();
    used.clear();
    lines = 0;
    lastCleared = {};
    for (var r = 0; r < size; r++) {
      for (var c = 0; c < size; c++) {
        occupied.add((r, c));
      }
    }
    for (final piece in pieces) {
      for (final cell in piece.cells) {
        occupied.remove((
          piece.solution.$1 + cell.$1,
          piece.solution.$2 + cell.$2,
        ));
      }
    }
  }

  bool canPlace(int index, Cell anchor) {
    if (complete ||
        index < 0 ||
        index >= pieces.length ||
        used.contains(index)) {
      return false;
    }
    return pieces[index].cells.every((cell) {
      final row = anchor.$1 + cell.$1, col = anchor.$2 + cell.$2;
      return row >= 0 &&
          row < size &&
          col >= 0 &&
          col < size &&
          !occupied.contains((row, col));
    });
  }

  bool place(int index, Cell anchor) {
    if (!canPlace(index, anchor)) return false;
    for (final cell in pieces[index].cells) {
      occupied.add((anchor.$1 + cell.$1, anchor.$2 + cell.$2));
    }
    used.add(index);
    final rows = [
      for (var r = 0; r < size; r++)
        if (List.generate(
          size,
          (c) => occupied.contains((r, c)),
        ).every((v) => v))
          r,
    ];
    lastCleared = {
      for (final cell in occupied)
        if (rows.contains(cell.$1)) cell,
    };
    occupied.removeAll(lastCleared);
    lines += rows.length;
    return true;
  }

  bool next() {
    if (!complete || solved) return false;
    stage++;
    resetStage();
    return true;
  }
}
