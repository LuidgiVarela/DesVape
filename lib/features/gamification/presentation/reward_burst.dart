import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/design/app_tokens.dart';

/// A short overlay. Keeping the animation outside the viewer preserves its
/// platform view, animation mixer and gesture targets throughout the effect.
class RewardBurst extends StatelessWidget {
  const RewardBurst({super.key});

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return const SizedBox.shrink();
    return IgnorePointer(
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: const Duration(milliseconds: 720),
        builder: (_, progress, _) => CustomPaint(painter: _Sparkles(progress)),
      ),
    );
  }
}

class _Sparkles extends CustomPainter {
  const _Sparkles(this.progress);
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    if (progress == 1) return;
    final travel = Curves.easeOutCubic.transform(progress);
    final center = size.center(Offset.zero);
    final paint = Paint();
    for (var i = 0; i < 12; i++) {
      final angle = math.pi * i / 6 + .17;
      final distance = .24 + travel * (i.isEven ? .24 : .18);
      final position =
          center +
          Offset(
            math.cos(angle) * size.width * distance,
            math.sin(angle) * size.height * distance,
          );
      paint.color = (i.isEven ? AppColors.lime : AppColors.onHero).withValues(
        alpha: math.sin(progress * math.pi),
      );
      final radius =
          (size.shortestSide * .044).clamp(3.0, 10.0) * (1 - progress * .45);
      if (i.isOdd) {
        canvas.drawCircle(position, radius * .42, paint);
        continue;
      }
      canvas.save();
      canvas.translate(position.dx, position.dy);
      canvas.rotate(progress * .8);
      final sparkle = Path()..moveTo(0, -radius);
      for (var j = 1; j < 8; j++) {
        final r = j.isOdd ? radius * .32 : radius;
        sparkle.lineTo(
          math.sin(j * math.pi / 4) * r,
          -math.cos(j * math.pi / 4) * r,
        );
      }
      canvas.drawPath(sparkle..close(), paint);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_Sparkles oldDelegate) => oldDelegate.progress != progress;
}
