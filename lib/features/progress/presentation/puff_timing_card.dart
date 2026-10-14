import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../../core/l10n/generated/app_localizations.dart';
import '../../../shared/widgets/metric_card.dart';
import '../domain/puff_distribution.dart';

class PuffTimingCard extends StatelessWidget {
  const PuffTimingCard({required this.timestamps, super.key});
  final List<DateTime> timestamps;

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final data = PuffDistribution(timestamps);
    final names = [
      s.puffTimingOvernight,
      s.puffTimingMorning,
      s.puffTimingAfternoon,
      s.puffTimingEvening,
    ];
    final sentences = [
      s.puffTimingOvernightBody,
      s.puffTimingMorningBody,
      s.puffTimingAfternoonBody,
      s.puffTimingEveningBody,
    ];
    // Same period mapping in both themes, with deeper pigments on light surfaces.
    final colors = theme.brightness == Brightness.dark
        ? const [
            Color(0xFFB6A0E5),
            Color(0xFF65BCEB),
            Color(0xFFEBC05C),
            Color(0xFFF08089),
          ]
        : const [
            Color(0xFF7960AF),
            Color(0xFF267CAF),
            Color(0xFFA16B12),
            Color(0xFFBB4F62),
          ];
    final dominant = data.dominant;
    final summary = PuffPeriod.values
        .map(
          (period) =>
              '${names[period.index]}: ${(data.fraction(period) * 100).round()}%',
        )
        .join(', ');
    return MetricCard(
      title: s.puffTimingTitle,
      child: !data.hasEnoughData
          ? Text(
              s.puffTimingEmpty,
              key: const Key('puffTimingEmpty'),
              style: theme.textTheme.bodyMedium,
            )
          : Column(
              children: [
                Text(s.puffTimingScope, style: theme.textTheme.bodySmall),
                const SizedBox(height: 20),
                Semantics(
                  label: summary,
                  image: true,
                  child: ExcludeSemantics(
                    child: SizedBox(
                      width: 192,
                      height: 192,
                      child: CustomPaint(
                        key: const Key('puffTimingDonut'),
                        painter: _DonutPainter(
                          fractions: [
                            for (final p in PuffPeriod.values) data.fraction(p),
                          ],
                          colors: colors,
                        ),
                        child: Center(
                          child: SizedBox(
                            width: 140,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  dominant == null
                                      ? s.puffTimingBalanced
                                      : names[dominant.index],
                                  textAlign: TextAlign.center,
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    color: dominant == null
                                        ? null
                                        : colors[dominant.index],
                                  ),
                                ),
                                if (dominant != null)
                                  Text(
                                    '${(data.fraction(dominant) * 100).round()}%',
                                    style: theme.textTheme.headlineMedium,
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  dominant == null
                      ? s.puffTimingBalancedBody
                      : sentences[dominant.index],
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium,
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 16,
                  runSpacing: 8,
                  alignment: WrapAlignment.center,
                  children: [
                    for (final p in PuffPeriod.values)
                      Tooltip(
                        message: '${(data.fraction(p) * 100).round()}%',
                        triggerMode: TooltipTriggerMode.tap,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 10,
                              height: 10,
                              decoration: BoxDecoration(
                                color: colors[p.index],
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              names[p.index],
                              style: theme.textTheme.labelSmall,
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ],
            ),
    );
  }
}

class _DonutPainter extends CustomPainter {
  const _DonutPainter({required this.fractions, required this.colors});
  final List<double> fractions;
  final List<Color> colors;
  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).deflate(12);
    var angle = -math.pi / 2;
    for (var i = 0; i < fractions.length; i++) {
      final sweep = fractions[i] * math.pi * 2;
      if (sweep > 0) {
        final gap = fractions[i] == 1 ? 0.0 : math.min(.025, sweep / 4);
        canvas.drawArc(
          rect,
          angle + gap / 2,
          sweep - gap,
          false,
          Paint()
            ..color = colors[i]
            ..style = PaintingStyle.stroke
            ..strokeWidth = 18,
        );
      }
      angle += sweep;
    }
  }

  @override
  bool shouldRepaint(covariant _DonutPainter oldDelegate) =>
      !listEquals(fractions, oldDelegate.fractions) ||
      !listEquals(colors, oldDelegate.colors);
}
