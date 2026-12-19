import 'package:flutter/material.dart';

import 'mascot_3d_view.dart';
import 'mascot_3d_config.dart';
import '../../features/mascot/domain/mascot_state.dart';

enum MascotVisualState { idle, positive, neutral }

/// Optional renderer override; the production default is an animated GLB.
/// Animated renderers must honor [animate].
typedef MascotAssetRenderer = Widget Function(
  BuildContext context,
  MascotVisualState state,
  bool animate,
);

class MascotView extends StatelessWidget {
  const MascotView({
    this.renderer,
    this.state = MascotVisualState.idle,
    this.size = 80,
    this.asset = defaultAsset,
    this.reaction = 0,
    this.attention = 0,
    this.interactive = false,
    this.matchDisplayToAnimation = false,
    this.limitFrameRateWhileScrolling = false,
    this.soundEnabled = true,
    this.mood = MascotMood.calm,
    this.milestones = 0,
    this.equipment = const {},
    super.key,
  });
  final MascotAssetRenderer? renderer;
  final MascotVisualState state;
  static const defaultAsset = Mascot3dConfig.model;
  final String? asset;
  final double size;
  final int reaction;
  final int attention;
  final bool interactive;
  final bool matchDisplayToAnimation;
  final bool limitFrameRateWhileScrolling;
  final bool soundEnabled;
  final MascotMood mood;
  final int milestones;
  final Map<String, String> equipment;
  @override
  Widget build(BuildContext context) {
    if (renderer == null && asset == null) return const SizedBox.shrink();
    final animate =
        !MediaQuery.disableAnimationsOf(context) &&
        TickerMode.valuesOf(context).enabled;
    return ExcludeSemantics(
      excluding: !interactive,
      child: renderer != null
          ? renderer!(context, state, animate)
          : SizedBox(
              width: size,
              height: size,
              child: Mascot3dView(
                key: ValueKey(asset),
                modelAsset: asset!,
                equipment: equipment,
                attention: attention,
                interactive: interactive,
                matchDisplayToAnimation: matchDisplayToAnimation,
                limitFrameRateWhileScrolling: limitFrameRateWhileScrolling,
                soundEnabled: soundEnabled,
                mood: mood,
                milestones: milestones,
                celebrateOnLoad: state == MascotVisualState.positive,
                reaction:
                    reaction + (state == MascotVisualState.positive ? 1 : 0),
              ),
            ),
    );
  }
}
