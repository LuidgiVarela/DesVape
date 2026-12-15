import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/l10n/generated/app_localizations.dart';
import '../domain/details_game.dart';
import 'game_catalog.dart';

class DetailsPuzzle extends StatefulWidget {
  const DetailsPuzzle({required this.level, required this.onSolved, super.key});
  final int level;
  final VoidCallback onSolved;
  @override
  State<DetailsPuzzle> createState() => _DetailsPuzzleState();
}

class _DetailsPuzzleState extends State<DetailsPuzzle> {
  late final game = DetailsGame(DetailScenes.at(widget.level));
  final _transform = TransformationController();
  SceneTarget? _hint;
  Timer? _hide, _finish;
  void _tap(double x, double y) {
    if (game.solved || game.tap(x, y) == null) return;
    setState(() {});
    if (!MediaQuery.disableAnimationsOf(context)) {
      HapticFeedback.selectionClick();
    }
    if (game.solved) {
      _finish = Timer(
        MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 450),
        widget.onSolved,
      );
    }
  }

  @override
  void dispose() {
    _hide?.cancel();
    _finish?.cancel();
    _transform.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context), c = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: AspectRatio(
            aspectRatio: 1,
            child: InteractiveViewer(
              transformationController: _transform,
              minScale: 1,
              maxScale: 3,
              child: LayoutBuilder(
                builder: (_, box) => GestureDetector(
                  key: const Key('detailScene'),
                  onTapUp: (d) => _tap(
                    d.localPosition.dx / box.maxWidth,
                    d.localPosition.dy / box.maxHeight,
                  ),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Transform.flip(
                        flipX: game.scene.mirrored,
                        child: Image.asset(
                          game.scene.asset,
                          fit: BoxFit.fill,
                          semanticLabel: s.detailsSceneLabel,
                          errorBuilder: (_, _, _) =>
                              Center(child: Text(s.activityAssetError)),
                        ),
                      ),
                      for (final target in game.scene.targets)
                        if (game.found.contains(target.id) || _hint == target)
                          Positioned(
                            left: target.x * box.maxWidth,
                            top: target.y * box.maxHeight,
                            width: target.width * box.maxWidth,
                            height: target.height * box.maxHeight,
                            child: IgnorePointer(
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  border: Border.all(
                                    color: Colors.white,
                                    width: 3,
                                  ),
                                  borderRadius: BorderRadius.circular(12),
                                  color: game.found.contains(target.id)
                                      ? c.primary.withValues(alpha: .35)
                                      : Colors.white.withValues(alpha: .25),
                                ),
                                child: game.found.contains(target.id)
                                    ? const Icon(
                                        Icons.check_rounded,
                                        color: Colors.white,
                                      )
                                    : null,
                              ),
                            ),
                          ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final target in game.scene.targets)
              Chip(
                avatar: Icon(
                  game.found.contains(target.id)
                      ? Icons.check_circle_outline
                      : Icons.search,
                  size: 18,
                ),
                label: Text(targetLabel(s, target.id)),
                backgroundColor: game.found.contains(target.id)
                    ? c.primaryContainer
                    : null,
              ),
          ],
        ),
        Text(s.detailsZoom, style: Theme.of(context).textTheme.bodySmall),
        TextButton.icon(
          key: const Key('gameHint'),
          onPressed: game.solved
              ? null
              : () {
                  _hide?.cancel();
                  _transform.value = Matrix4.identity();
                  setState(() => _hint = game.hint);
                  _hide = Timer(const Duration(seconds: 2), () {
                    if (mounted) setState(() => _hint = null);
                  });
                },
          icon: const Icon(Icons.lightbulb_outline),
          label: Text(s.activityHint),
        ),
      ],
    );
  }
}
