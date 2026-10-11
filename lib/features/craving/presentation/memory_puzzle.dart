import 'dart:async';

import 'package:flutter/material.dart';

import '../../../core/l10n/generated/app_localizations.dart';
import 'memory_round.dart';

class MemoryPuzzle extends StatefulWidget {
  const MemoryPuzzle({required this.onSolved, this.enabled = true, super.key});
  final VoidCallback onSolved;
  final bool enabled;
  @override
  State<MemoryPuzzle> createState() => _MemoryPuzzleState();
}

class _MemoryPuzzleState extends State<MemoryPuzzle> {
  final _round = MemoryRound();
  Timer? _hide;
  static const _icons = [
    Icons.circle_outlined,
    Icons.square_outlined,
    Icons.change_history_rounded,
    Icons.star_outline_rounded,
    Icons.diamond_outlined,
    Icons.hexagon_outlined,
    Icons.add_rounded,
    Icons.waves_rounded,
  ];

  void _reveal(int index) {
    if (!widget.enabled || !_round.reveal(index)) return;
    setState(() {});
    if (_round.solved) widget.onSolved();
    if (_round.waiting) {
      _hide = Timer(const Duration(milliseconds: 900), () {
        if (mounted) setState(_round.hideMismatch);
      });
    }
  }

  @override
  void dispose() {
    _hide?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: 16,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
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
        );
      },
    );
  }
}
