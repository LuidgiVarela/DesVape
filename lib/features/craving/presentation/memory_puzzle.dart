import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/l10n/generated/app_localizations.dart';
import 'memory_round.dart';

class MemoryPuzzle extends StatefulWidget {
  const MemoryPuzzle({
    required this.onSolved,
    this.enabled = true,
    this.levelIndex,
    super.key,
  });
  final int? levelIndex;
  final VoidCallback onSolved;
  final bool enabled;
  @override
  State<MemoryPuzzle> createState() => _MemoryPuzzleState();
}

class _MemoryPuzzleState extends State<MemoryPuzzle> {
  late MemoryRound _round = _newRound();
  int get _pairs => widget.levelIndex == null
      ? 8
      : [3, 3, 4, 4, 5, 5, 6, 6, 7, 7, 8, 8][widget.levelIndex!];
  MemoryRound _newRound() => MemoryRound(
    pairs: _pairs,
    random: widget.levelIndex == null ? null : Random(73 + widget.levelIndex!),
  );
  Timer? _hide;
  Timer? _finish;
  static const _icons = [
    Icons.eco_outlined,
    Icons.local_florist_outlined,
    Icons.spa_outlined,
    Icons.grass_rounded,
    Icons.forest_outlined,
    Icons.filter_vintage_outlined,
    Icons.park_outlined,
    Icons.agriculture_outlined,
  ];

  void _reveal(int index) {
    if (!widget.enabled || !_round.reveal(index)) return;
    setState(() {});
    if (_round.matched.contains(index) &&
        !MediaQuery.disableAnimationsOf(context)) {
      HapticFeedback.selectionClick();
    }
    if (_round.solved) {
      _finish = Timer(
        MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 450),
        widget.onSolved,
      );
    }
    if (_round.waiting) {
      _hide = Timer(const Duration(milliseconds: 900), () {
        if (mounted) setState(_round.hideMismatch);
      });
    }
  }

  @override
  void dispose() {
    _hide?.cancel();
    _finish?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    return Column(
      children: [
        if (widget.levelIndex != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Text(s.gardenPairs(_round.matched.length ~/ 2, _pairs)),
          ),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: _round.cards.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: _pairs == 3 ? 3 : 4,
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
          ),
          itemBuilder: (context, index) {
            final visible = _round.visible(index);
            final matched = _round.matched.contains(index);
            final label = matched
                ? s.memoryMatched(_round.cards[index] + 1)
                : visible
                ? s.memoryVisible(index + 1, _round.cards[index] + 1)
                : s.memoryHidden(index + 1);
            return Semantics(
              label: label,
              button: true,
              enabled: widget.enabled && !visible && !_round.waiting,
              onTap: widget.enabled && !visible && !_round.waiting
                  ? () => _reveal(index)
                  : null,
              child: ExcludeSemantics(
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    key: Key('memoryTile-$index'),
                    borderRadius: BorderRadius.circular(16),
                    onTap: widget.enabled && !visible && !_round.waiting
                        ? () => _reveal(index)
                        : null,
                    child: AnimatedContainer(
                      duration: MediaQuery.disableAnimationsOf(context)
                          ? Duration.zero
                          : const Duration(milliseconds: 180),
                      decoration: BoxDecoration(
                        color: matched
                            ? Theme.of(context).colorScheme.primaryContainer
                            : visible
                            ? Theme.of(context).colorScheme.primary
                            : Theme.of(context).colorScheme.surface,
                        border: Border.all(
                          color: matched
                              ? Theme.of(context).colorScheme.primary
                              : Theme.of(context).colorScheme.outlineVariant,
                        ),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: AnimatedScale(
                        scale: matched ? .92 : 1,
                        duration: MediaQuery.disableAnimationsOf(context)
                            ? Duration.zero
                            : const Duration(milliseconds: 180),
                        child: Center(
                          child: Icon(
                            visible
                                ? _icons[_round.cards[index]]
                                : Icons.more_horiz_rounded,
                            size: 28,
                            color: visible && !matched
                                ? Theme.of(context).colorScheme.onPrimary
                                : Theme.of(context).colorScheme.primary,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
        if (widget.levelIndex != null)
          TextButton.icon(
            onPressed: _round.solved
                ? null
                : () {
                    _hide?.cancel();
                    setState(() => _round = _newRound());
                  },
            icon: const Icon(Icons.refresh_rounded),
            label: Text(s.activityReset),
          ),
      ],
    );
  }
}
