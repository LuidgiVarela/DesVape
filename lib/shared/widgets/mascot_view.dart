import 'package:flutter/material.dart';

enum MascotVisualState { idle, positive, neutral }

/// Adapter for an approved image/SVG/Rive/Lottie renderer.
/// Animated renderers must honor [animate]. No asset is bundled yet.
typedef MascotAssetRenderer = Widget Function(
  BuildContext context,
  MascotVisualState state,
  bool animate,
);

class MascotView extends StatelessWidget {
  const MascotView({
    this.renderer,
    this.state = MascotVisualState.idle,
    super.key,
  });
  final MascotAssetRenderer? renderer;
  final MascotVisualState state;
  @override
  Widget build(BuildContext context) {
    if (renderer == null) return const SizedBox.shrink();
    final animate =
        !MediaQuery.disableAnimationsOf(context) &&
        TickerMode.valuesOf(context).enabled;
    return ExcludeSemantics(child: renderer!(context, state, animate));
  }
}
