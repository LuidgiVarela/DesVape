import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/l10n/generated/app_localizations.dart';
import 'block_fit_round.dart';

class BlockFitPuzzle extends StatefulWidget {
  const BlockFitPuzzle({
    required this.onSolved,
    this.enabled = true,
    super.key,
  });
  final VoidCallback onSolved;
  final bool enabled;
  @override
  State<BlockFitPuzzle> createState() => _BlockFitPuzzleState();
}

class _BlockFitPuzzleState extends State<BlockFitPuzzle> {
  final _round = BlockFitRound();
  int? _selected;
  String? _feedback;
  void _place(int index, Cell cell) {
    if (!widget.enabled) return;
    final s = AppLocalizations.of(context);
    if (!_round.place(index, cell)) {
      setState(() => _feedback = s.blockNoFit);
      return;
    }
    setState(() {
      _selected = null;
      _feedback = _round.lastCleared.isEmpty ? s.blockPlaced : s.blockDone;
    });
    if (!MediaQuery.disableAnimationsOf(context)) {
      HapticFeedback.selectionClick();
    }
    if (_round.solved) widget.onSolved();
  }

  Widget _piece(int index) {
    final cells = _round.pieces[index].cells;
    final rows = cells.map((c) => c.$1).reduce((a, b) => a > b ? a : b) + 1;
    final cols = cells.map((c) => c.$2).reduce((a, b) => a > b ? a : b) + 1;
    return SizedBox(
      width: cols * 16,
      height: rows * 16,
      child: Stack(
        children: [
          for (final cell in cells)
            Positioned(
              left: cell.$2 * 16,
              top: cell.$1 * 16,
              width: 14,
              height: 14,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primary,
                  borderRadius: BorderRadius.circular(3),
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          '${s.blockRound} ${_round.stage + 1}/3 · ${_round.lines}/${_round.target}',
          style: Theme.of(context).textTheme.labelLarge,
        ),
        const SizedBox(height: 16),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: 25,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 5,
            mainAxisSpacing: 5,
            crossAxisSpacing: 5,
          ),
          itemBuilder: (_, index) {
            final cell = (index ~/ 5, index % 5);
            final filled = _round.occupied.contains(cell);
            return DragTarget<int>(
              onWillAcceptWithDetails: (d) =>
                  widget.enabled && _round.canPlace(d.data, cell),
              onAcceptWithDetails: (d) => _place(d.data, cell),
              builder: (_, candidates, _) => Semantics(
                label: '${s.fittingSlot} ${cell.$1 + 1}, ${cell.$2 + 1}',
                button: true,
                child: InkWell(
                  key: Key('block-cell-$index'),
                  onTap: widget.enabled && _selected != null
                      ? () => _place(_selected!, cell)
                      : null,
                  borderRadius: BorderRadius.circular(9),
                  child: AnimatedContainer(
                    duration: MediaQuery.disableAnimationsOf(context)
                        ? Duration.zero
                        : const Duration(milliseconds: 220),
                    decoration: BoxDecoration(
                      color: candidates.isNotEmpty
                          ? c.primary
                          : filled
                          ? c.primaryContainer
                          : c.surface,
                      border: Border.all(color: c.outlineVariant),
                      borderRadius: BorderRadius.circular(9),
                    ),
                    child: filled
                        ? Icon(
                            Icons.square_rounded,
                            size: 14,
                            color: c.primary.withValues(alpha: .45),
                          )
                        : null,
                  ),
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          alignment: WrapAlignment.center,
          children: [
            for (var i = 0; i < _round.pieces.length; i++)
              if (!_round.used.contains(i))
                Draggable<int>(
                  data: i,
                  maxSimultaneousDrags: widget.enabled && !_round.complete
                      ? 1
                      : 0,
                  feedback: Material(
                    elevation: 3,
                    color: c.surface,
                    borderRadius: BorderRadius.circular(12),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: _piece(i),
                    ),
                  ),
                  child: Semantics(
                    selected: _selected == i,
                    label: '${s.fittingPiece} ${i + 1}',
                    child: OutlinedButton(
                      key: Key('block-piece-$i'),
                      onPressed: widget.enabled && !_round.complete
                          ? () => setState(() => _selected = i)
                          : null,
                      style: OutlinedButton.styleFrom(
                        backgroundColor: _selected == i
                            ? c.primaryContainer
                            : c.surface,
                      ),
                      child: _piece(i),
                    ),
                  ),
                ),
          ],
        ),
        if (_feedback != null)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Semantics(
              liveRegion: true,
              child: Text(
                _feedback!,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
          ),
        if (_round.complete && !_round.solved)
          TextButton(
            key: const Key('blockNext'),
            onPressed: widget.enabled
                ? () => setState(() {
                    _round.next();
                    _feedback = null;
                  })
                : null,
            child: Text(s.blockNext),
          ),
        if (_round.stuck)
          TextButton(
            key: const Key('blockReset'),
            onPressed: widget.enabled
                ? () => setState(() {
                    _round.resetStage();
                    _selected = null;
                    _feedback = null;
                  })
                : null,
            child: Text(s.blockRetry),
          ),
      ],
    );
  }
}
