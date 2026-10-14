import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/l10n/generated/app_localizations.dart';
import '../domain/paths_game.dart';
import 'activity_controls.dart';

class PathsPuzzle extends StatefulWidget {
  const PathsPuzzle({required this.level, required this.onSolved, super.key});
  final int level;
  final VoidCallback onSolved;
  @override
  State<PathsPuzzle> createState() => _PathsPuzzleState();
}

class _PathsPuzzleState extends State<PathsPuzzle> {
  late final game = PathsGame(PathLevels.all[widget.level]);
  Timer? _finish;
  void _change(VoidCallback action) {
    if (game.solved) return;
    setState(action);
    if (!MediaQuery.disableAnimationsOf(context)) {
      HapticFeedback.selectionClick();
    }
    if (game.solved) {
      _finish = Timer(
        MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 500),
        widget.onSolved,
      );
    }
  }

  @override
  void dispose() {
    _finish?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme, s = AppLocalizations.of(context);
    final connected = game.connected, size = game.level.size;
    return Column(
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            const rail = 36.0, gap = 6.0;
            final board = constraints.maxWidth - rail * 2;
            final cell = (board - gap * (size - 1)) / size;
            Widget portal(bool entry) {
              final row =
                  (entry ? game.level.route.first : game.level.route.last) ~/
                  size;
              return SizedBox(
                width: rail,
                height: board,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Positioned(
                      top: row * (cell + gap) + cell / 2 - 15,
                      left: 3,
                      child: Tooltip(
                        message: entry ? s.activityEntry : s.activityExit,
                        triggerMode: TooltipTriggerMode.tap,
                        child: Semantics(
                          label: entry ? s.activityEntry : s.activityExit,
                          child: AnimatedContainer(
                            key: Key(entry ? 'path-entry' : 'path-exit'),
                            duration: MediaQuery.disableAnimationsOf(context)
                                ? Duration.zero
                                : const Duration(milliseconds: 220),
                            width: 30,
                            height: 30,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: entry || game.solved
                                  ? c.primary
                                  : c.surfaceContainerHighest,
                              border: Border.all(color: c.primary, width: 2),
                              boxShadow: game.solved
                                  ? [
                                      BoxShadow(
                                        color: c.primary.withValues(alpha: .25),
                                        blurRadius: 12,
                                        spreadRadius: 2,
                                      ),
                                    ]
                                  : null,
                            ),
                            child: Icon(
                              game.solved && !entry
                                  ? Icons.check_rounded
                                  : Icons.arrow_forward_rounded,
                              size: 20,
                              color: entry || game.solved
                                  ? c.onPrimary
                                  : c.primary,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }

            return Row(
              children: [
                portal(true),
                Expanded(
                  child: GridView.builder(
                    padding: EdgeInsets.zero,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: game.cells.length,
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: size,
                      crossAxisSpacing: 6,
                      mainAxisSpacing: 6,
                    ),
                    itemBuilder: (_, i) => Semantics(
                      label: s.pathCell(i ~/ size + 1, i % size + 1),
                      button: true,
                      child: InkWell(
                        key: Key('path-cell-$i'),
                        onTap: game.solved
                            ? null
                            : () => _change(() => game.rotate(i)),
                        borderRadius: BorderRadius.circular(16),
                        child: AnimatedContainer(
                          duration: MediaQuery.disableAnimationsOf(context)
                              ? Duration.zero
                              : const Duration(milliseconds: 180),
                          decoration: BoxDecoration(
                            color: connected.contains(i)
                                ? (game.solved ? c.primary : c.primaryContainer)
                                : c.surfaceContainerHighest,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: CustomPaint(
                            painter: _PipePainter(
                              game.cells[i],
                              connected.contains(i)
                                  ? (game.solved ? c.onPrimary : c.primary)
                                  : c.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                portal(false),
              ],
            );
          },
        ),
        const SizedBox(height: 16),
        ActivityControls(
          undo: game.canUndo && !game.solved ? () => setState(game.undo) : null,
          reset: game.solved ? null : () => setState(game.reset),
          hint: game.solved ? null : () => _change(game.hint),
        ),
      ],
    );
  }
}

class _PipePainter extends CustomPainter {
  const _PipePainter(this.ports, this.color);
  final int ports;
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final paint = Paint()
      ..color = color
      ..strokeWidth = size.width * .12
      ..strokeCap = StrokeCap.round;
    for (final (port, end) in [
      (1, Offset(center.dx, 0)),
      (2, Offset(size.width, center.dy)),
      (4, Offset(center.dx, size.height)),
      (8, Offset(0, center.dy)),
    ]) {
      if (ports & port != 0) canvas.drawLine(center, end, paint);
    }
    canvas.drawCircle(center, size.width * .07, paint);
  }

  @override
  bool shouldRepaint(_PipePainter old) =>
      old.ports != ports || old.color != color;
}
