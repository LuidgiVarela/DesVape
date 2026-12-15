import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../shared/widgets/mascot_view.dart';
import '../../mascot/domain/mascot_state.dart';

/// The static scenery stays behind one live 3D surface.
class CompanionLandscape extends StatelessWidget {
  const CompanionLandscape({
    super.key,
    this.equipment = const {},
    this.reaction = 0,
    this.compact = false,
  });
  final Map<String, String> equipment;
  final int reaction;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final reduced = MediaQuery.disableAnimationsOf(context);
    final height = compact
        ? 146.0
        : (MediaQuery.sizeOf(context).height * .35).clamp(210.0, 332.0);
    return ClipRRect(
      borderRadius: BorderRadius.circular(34),
      child: SizedBox(
        height: height,
        child: Stack(
          alignment: Alignment.center,
          fit: StackFit.expand,
          children: [
            RepaintBoundary(
              child: TweenAnimationBuilder<double>(
                duration: reduced
                    ? Duration.zero
                    : const Duration(milliseconds: 1200),
                curve: Curves.easeOutCubic,
                tween: Tween(begin: 0, end: 1),
                builder: (_, value, _) =>
                    CustomPaint(painter: _Landscape(value)),
              ),
            ),
            Center(
              child: MascotView(
                size: height * .96,
                soundEnabled: false,
                mood: MascotMood.bright,
                equipment: equipment,
                reaction: reaction,
                interactive: true,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Landscape extends CustomPainter {
  _Landscape(this.progress);
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    Offset at(double x, double y) => Offset(x * w, y * h);
    final paint = Paint();
    canvas.drawRect(
      Offset.zero & size,
      paint
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xff103633), Color(0xff4b8880), Color(0xfffad89a)],
          stops: [0, .57, .91],
        ).createShader(Offset.zero & size),
    );
    paint.shader = null;
    final sun = at(.78, .26 + .09 * (1 - progress));
    final r = math.min(w, h) * .113;
    canvas.drawCircle(
      sun,
      r * 2.7,
      paint
        ..shader = const RadialGradient(
          colors: [Color(0x75ffde9b), Color(0x00ffde9b)],
        ).createShader(Rect.fromCircle(center: sun, radius: r * 2.7)),
    );
    paint.shader = null;
    canvas.drawCircle(sun, r, paint..color = const Color(0xffffe8b5));
    for (final (x, y, scale) in const [
      (.11, .31, .6),
      (.22, .17, 1.0),
      (.16, .46, .4),
      (.33, .11, .38),
      (.59, .14, .35),
      (.88, .45, .75),
      (.94, .33, .3),
    ]) {
      final c = at(x, y);
      final d = scale * 7 * progress;
      final star = Path()..moveTo(c.dx, c.dy - d * 1.35);
      for (final (dx, dy) in const [(1, 0), (0, 1), (-1, 0), (0, -1)]) {
        star.quadraticBezierTo(c.dx, c.dy, c.dx + dx * d, c.dy + dy * d * 1.35);
      }
      canvas.drawPath(star, paint..color = const Color(0xfff9ebbf));
    }
    void ridge(int color, List<(double, double)> points) {
      final path = Path()..moveTo(0, h);
      for (final (x, y) in points) {
        path.lineTo(x * w, y * h);
      }
      path.lineTo(w, h);
      canvas.drawPath(path..close(), paint..color = Color(color));
    }

    ridge(0xff88b7a8, const [
      (0, .52),
      (.09, .43),
      (.34, .67),
      (.59, .62),
      (.8, .45),
      (.86, .52),
      (1, .4),
    ]);
    ridge(0xff467e72, const [
      (0, .47),
      (.15, .56),
      (.2, .55),
      (.41, .72),
      (.69, .65),
      (.89, .53),
      (1, .57),
    ]);
    ridge(0xff24584f, const [
      (0, .58),
      (.18, .62),
      (.38, .75),
      (.77, .71),
      (.9, .65),
      (1, .61),
    ]);
    void pine(double x, double y, double scale) {
      final tip = at(x, y);
      final t = scale * h;
      for (var i = 0; i < 4; i++) {
        final dy = t * i * .17;
        final d = t * (.125 + .039 * i);
        canvas.drawPath(
          Path()
            ..moveTo(tip.dx, tip.dy + dy)
            ..lineTo(tip.dx + d, tip.dy + dy + t * .42)
            ..lineTo(tip.dx - d, tip.dy + dy + t * .42)
            ..close(),
          paint..color = const Color(0xff153f39),
        );
      }
    }

    for (final (x, y, k) in const [
      (.018, .49, .35),
      (.1, .57, .29),
      (.174, .63, .21),
      (.223, .69, .14),
      (.821, .66, .19),
      (.92, .54, .29),
      (.978, .49, .34),
    ]) {
      pine(x, y, k);
    }
    canvas.drawPath(
      Path()
        ..moveTo(0, .75 * h)
        ..quadraticBezierTo(.33 * w, .84 * h, .67 * w, .76 * h)
        ..lineTo(w, .71 * h)
        ..lineTo(w, h)
        ..lineTo(0, h)
        ..close(),
      paint..color = const Color(0xff153f39),
    );
    canvas.drawOval(
      Rect.fromCenter(center: at(.51, 1.09), width: w * 1.61, height: h * .58),
      paint..color = const Color(0xff82b1a1),
    );
    canvas.drawOval(
      Rect.fromCenter(center: at(.46, 1.13), width: w * 1.55, height: h * .60),
      paint..color = const Color(0xffbcdbca),
    );
    canvas.drawOval(
      Rect.fromCenter(center: at(.51, .867), width: w * .4, height: h * .057),
      paint..color = const Color(0x4523463b),
    );
  }

  @override
  bool shouldRepaint(_Landscape old) => old.progress != progress;
}
