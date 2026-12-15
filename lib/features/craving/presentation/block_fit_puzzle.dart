import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/l10n/generated/app_localizations.dart';
import 'block_fit_round.dart';
import '../../distractions/presentation/activity_controls.dart';

class BlockFitPuzzle extends StatefulWidget {
  const BlockFitPuzzle({
    required this.onSolved,
    this.levelIndex = 0,
    this.enabled = true,
    super.key,
  });
  final VoidCallback onSolved;
  final int levelIndex;
  final bool enabled;
  @override
  State<BlockFitPuzzle> createState() => _BlockFitPuzzleState();
}

class _BlockFitPuzzleState extends State<BlockFitPuzzle> {
  late final _round = BlockFitRound(levelIndex: widget.levelIndex);
  late final _trayKeys = List.generate(
    _round.pieces.length,
    (_) => GlobalKey(),
  );
  int? _selected;
  int? _dragging;
  int? _returning;
  Cell? _hover;
  final _boardKey = GlobalKey();

  double get _pitch {
    final box = _boardKey.currentContext?.findRenderObject() as RenderBox?;
    return box == null || !box.hasSize ? 27 : (box.size.width + 6) / 5;
  }

  void _dragAt(int index, Offset global) {
    final box = _boardKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || !widget.enabled || _round.solved) return;
    final local = box.globalToLocal(global);
    final next = _round.snap(
      index,
      (local.dy + 3) / _pitch,
      (local.dx + 3) / _pitch,
    );
    if (next != _hover) setState(() => _hover = next);
  }

  Timer? _flashTimer;
  OverlayEntry? _returnOverlay;
  Timer? _returnTimer;
  String? _feedback;

  @override
  void didUpdateWidget(covariant BlockFitPuzzle oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.enabled) {
      _hover = null;
    }
  }

  @override
  void dispose() {
    _flashTimer?.cancel();
    _returnTimer?.cancel();
    _returnOverlay?.remove();
    super.dispose();
  }

  void _place(int index, Cell cell) {
    if (!widget.enabled || _round.solved) return;
    final s = AppLocalizations.of(context);
    if (!_round.place(index, cell)) {
      setState(() => _feedback = s.blockNoFit);
      return;
    }
    _afterMove();
  }

  void _afterMove() {
    final s = AppLocalizations.of(context);
    _flashTimer?.cancel();
    setState(() {
      _selected = null;
      _hover = null;
      _feedback = _round.solved ? s.blockDone : null;
    });
    if (!MediaQuery.disableAnimationsOf(context)) {
      HapticFeedback.selectionClick();
    }
    if (_round.solved) {
      _flashTimer = Timer(
        MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 450),
        () {
          if (mounted) widget.onSolved();
        },
      );
    }
  }

  // The dragged preview returns to its tray slot on rejection, never teleports
  // into the board. The game remains unchanged until a valid drop.
  void _returnPiece(int index, Offset from) {
    if (!mounted) return;
    setState(() => _feedback = AppLocalizations.of(context).blockNoFit);
    if (MediaQuery.disableAnimationsOf(context)) return;
    final overlay = Overlay.of(context);
    final overlayBox = overlay.context.findRenderObject()! as RenderBox;
    final tray =
        _trayKeys[index].currentContext?.findRenderObject() as RenderBox?;
    if (tray == null) return;
    final start = overlayBox.globalToLocal(from);
    final piece = _piece(index);
    final end = overlayBox.globalToLocal(
      tray.localToGlobal(
        Offset(
          (tray.size.width - piece.width!) / 2,
          (tray.size.height - piece.height!) / 2,
        ),
      ),
    );
    _returnTimer?.cancel();
    _returnOverlay?.remove();
    setState(() => _returning = index);
    _returnOverlay = OverlayEntry(
      builder: (_) => TweenAnimationBuilder<Offset>(
        tween: Tween(begin: start, end: end),
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOutCubic,
        child: piece,
        builder: (_, offset, child) => Positioned(
          left: offset.dx,
          top: offset.dy,
          child: IgnorePointer(child: child!),
        ),
      ),
    );
    overlay.insert(_returnOverlay!);
    _returnTimer = Timer(const Duration(milliseconds: 210), () {
      _returnOverlay?.remove();
      _returnOverlay = null;
      if (mounted) setState(() => _returning = null);
    });
  }

  SizedBox _piece(int index, {double step = 27, double gap = 3}) {
    final cells = _round.pieces[index].cells;
    final rows = cells.map((c) => c.$1).reduce((a, b) => a > b ? a : b) + 1;
    final cols = cells.map((c) => c.$2).reduce((a, b) => a > b ? a : b) + 1;
    return SizedBox(
      width: cols * step,
      height: rows * step,
      child: Stack(
        children: [
          for (final cell in cells)
            Positioned(
              left: cell.$2 * step,
              top: cell.$1 * step,
              width: step - gap,
              height: step - gap,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primary,
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    final c = Theme.of(context).colorScheme;
    final motion = !MediaQuery.disableAnimationsOf(context);
    final targets = _round.level.targets;
    final ghost = _hover != null && _selected != null
        ? _round.footprint(_selected!, _hover!).intersection(targets)
        : <Cell>{};
    final valid =
        _hover != null &&
        _selected != null &&
        _round.canPlace(_selected!, _hover!);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ActivityControls(
          undo: _round.canUndo && !_round.solved
              ? () => setState(() {
                  _round.undo();
                  _selected = null;
                  _hover = null;
                })
              : null,
          reset: _round.solved
              ? null
              : () => setState(() {
                  _round.reset();
                  _selected = null;
                  _hover = null;
                  _feedback = null;
                }),
          hint: _round.solved
              ? null
              : () {
                  _round.hint();
                  _afterMove();
                },
        ),
        const SizedBox(height: 8),
        GridView.builder(
          key: _boardKey,
          padding: EdgeInsets.zero,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: 25,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 5,
            mainAxisSpacing: 6,
            crossAxisSpacing: 6,
          ),
          itemBuilder: (_, index) {
            final cell = (index ~/ 5, index % 5);
            // Preserve grid geometry, but holes have no paint, ink, semantics
            // or drop target. An invalid footprint must never reveal them.
            if (!targets.contains(cell)) {
              return SizedBox.shrink(key: Key('block-void-$index'));
            }
            final filled = _round.occupied.contains(cell);
            final preview = ghost.contains(cell);
            final anchor = _selected == null
                ? cell
                : _round.pieces[_selected!].anchorForTap(cell);
            final available =
                widget.enabled &&
                _selected != null &&
                _round.canPlace(_selected!, anchor);
            return Semantics(
              label: '${s.fittingSlot} ${cell.$1 + 1}, ${cell.$2 + 1}',
              value: filled ? s.blockOccupied : s.blockEmpty,
              button: true,
              child: InkWell(
                key: Key('block-cell-$index'),
                onTap:
                    widget.enabled &&
                        !_round.solved &&
                        _dragging == null &&
                        (filled || _selected != null)
                    ? () {
                        final owner = _round.pieceAt(cell);
                        if (owner != null &&
                            (_selected == null || _selected == owner)) {
                          setState(() {
                            _round.remove(owner);
                            _selected = owner;
                            _feedback = null;
                          });
                        } else if (_selected != null) {
                          _place(_selected!, anchor);
                        }
                      }
                    : null,
                borderRadius: BorderRadius.circular(10),
                child: AnimatedContainer(
                  key: Key(
                    preview ? 'block-ghost-$index' : 'block-surface-$index',
                  ),
                  duration: motion
                      ? const Duration(milliseconds: 140)
                      : Duration.zero,
                  decoration: BoxDecoration(
                    color: preview
                        ? (valid
                              ? c.primary.withValues(alpha: .45)
                              : c.outlineVariant)
                        : filled
                        ? c.primary
                        : c.surfaceContainerHighest,
                    border: Border.all(
                      color: preview
                          ? (valid ? c.primary : c.outline)
                          : available
                          ? c.primary.withValues(alpha: .3)
                          : !filled
                          ? c.outlineVariant
                          : Colors.transparent,
                      width: preview ? 2 : 1,
                    ),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: preview
                      ? Icon(
                          valid ? Icons.add_rounded : Icons.close_rounded,
                          color: valid
                              ? c.onPrimaryContainer
                              : c.onSurfaceVariant,
                          size: 18,
                        )
                      : _round.solved && filled
                      ? Icon(Icons.check_rounded, color: c.onPrimary, size: 18)
                      : null,
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 16),
        LayoutBuilder(
          builder: (context, constraints) => Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (var i = 0; i < _round.pieces.length; i++) ...[
                SizedBox(
                  width:
                      (constraints.maxWidth -
                          (_round.pieces.length > 3 ? 8 : 16)) /
                      (_round.pieces.length > 3 ? 2 : 3),
                  child: Draggable<int>(
                    key: _trayKeys[i],
                    data: i,
                    dragAnchorStrategy: (_, _, _) {
                      final piece = _piece(i, step: _pitch);
                      return Offset(piece.width! / 2, piece.height! / 2);
                    },
                    maxSimultaneousDrags:
                        widget.enabled && !_round.solved && _dragging == null
                        ? 1
                        : 0,
                    onDragStarted: () => setState(() {
                      _selected = i;
                      _dragging = i;
                    }),
                    onDragUpdate: (details) =>
                        _dragAt(i, details.globalPosition),
                    onDragEnd: (details) {
                      if (mounted) {
                        final target = _hover;
                        if (target != null &&
                            widget.enabled &&
                            !_round.solved) {
                          _place(i, target);
                        } else {
                          _returnPiece(i, details.offset);
                        }
                        setState(() {
                          _hover = null;
                          _dragging = null;
                        });
                      }
                    },
                    feedback: Opacity(
                      opacity: .75,
                      child: Builder(
                        builder: (_) => _piece(i, step: _pitch, gap: 6),
                      ),
                    ),
                    childWhenDragging: Container(
                      height: 104,
                      decoration: BoxDecoration(
                        color: c.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: Semantics(
                      selected: _selected == i,
                      label: '${s.fittingPiece} ${i + 1}',
                      child: InkWell(
                        key: Key('block-piece-$i'),
                        onTap:
                            widget.enabled &&
                                !_round.solved &&
                                _dragging == null
                            ? () => setState(() {
                                _selected = i;
                                _hover = null;
                                _feedback = null;
                              })
                            : null,
                        borderRadius: BorderRadius.circular(16),
                        child: AnimatedContainer(
                          height: 104,
                          duration: motion
                              ? const Duration(milliseconds: 160)
                              : Duration.zero,
                          decoration: BoxDecoration(
                            color: _selected == i
                                ? c.primaryContainer
                                : c.surfaceContainerLow,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: _selected == i
                                  ? c.primary
                                  : Colors.transparent,
                              width: 2,
                            ),
                          ),
                          child: Center(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Padding(
                                padding: const EdgeInsets.all(6),
                                child: Stack(
                                  children: [
                                    Opacity(
                                      opacity: _returning == i
                                          ? 0
                                          : _round.placements.containsKey(i)
                                          ? .4
                                          : 1,
                                      child: _piece(i),
                                    ),
                                    if (_round.placements.containsKey(i))
                                      Positioned(
                                        right: 0,
                                        bottom: 0,
                                        child: Icon(
                                          Icons.check_circle,
                                          size: 20,
                                          color: c.primary,
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 10),
        if (_selected != null &&
            _round.placements.containsKey(_selected) &&
            !_round.solved)
          TextButton(
            onPressed: () => setState(() {
              _round.remove(_selected!);
            }),
            child: Text(s.blockRemove),
          ),
        Semantics(
          liveRegion: true,
          child: Text(
            _feedback ?? s.blockTapHint,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ),
      ],
    );
  }
}
