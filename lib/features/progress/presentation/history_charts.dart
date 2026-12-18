import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/l10n/generated/app_localizations.dart';
import '../../../shared/widgets/metric_card.dart';
import '../../../shared/widgets/app_sheet.dart';
import '../../journey/domain/models.dart';
import '../../journey/presentation/journey_format.dart';
import 'history_series.dart';

class HistoryCharts extends StatelessWidget {
  const HistoryCharts({
    required this.data,
    required this.now,
    this.showWeek = true,
    this.showMap = true,
    super.key,
  });
  final JourneySnapshot data;
  final DateTime now;
  final bool showWeek;
  final bool showMap;

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    final quit = data.profile!.goalType == GoalType.quit;
    final points = historySeries(data, now);
    final weeks = historyWeeks(points);
    final dark = Theme.of(context).brightness == Brightness.dark;
    final barColor = dark ? const Color(0xFF59C9C3) : const Color(0xFF207F7B);
    final week = points.sublist(points.length - 7);
    final maximum = week.fold<double>(
      1,
      (max, point) => math.max(
        max,
        math.max(point.value ?? 0, quit ? 0 : (point.target ?? 0).toDouble()),
      ),
    );
    final intensityMax = math
        .max(1, data.profile!.estimatedPuffsPerDay)
        .toDouble();
    String detail(HistoryPoint point) {
      final value = point.value == null
          ? s.noRecord
          : quit
          ? '${point.value!.toInt()} ${point.value == 1 ? 'puff' : 'puffs'}'
          : s.dayRecord(point.value!.toInt(), point.target ?? 0);
      final today = dayKey(point.date) == dayKey(now);
      final state = today
          ? s.dayInProgress
          : !quit && point.value != null
          ? (data.day(point.date)!.completedGoal
                ? s.withinTarget
                : s.aboveTarget)
          : null;
      return '${dayText(dayKey(point.date), s.localeName)}: $value${state == null ? '' : ' · $state'}';
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (showWeek)
          MetricCard(
            title: s.lastSevenDays,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    for (final point in week)
                      Expanded(
                        child: Semantics(
                          label: detail(point),
                          child: Tooltip(
                            message: detail(point),
                            triggerMode: TooltipTriggerMode.tap,
                            child: ExcludeSemantics(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 3,
                                ),
                                child: Column(
                                  children: [
                                    FittedBox(
                                      child: Text(
                                        point.value == null
                                            ? ''
                                            : '${point.value!.toInt()}',
                                        style: Theme.of(context)
                                            .textTheme
                                            .labelMedium,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    SizedBox(
                                      height: 104,
                                      child: Stack(
                                        alignment: Alignment.bottomCenter,
                                        children: [
                                          const SizedBox(
                                            width: 28,
                                            height: 104,
                                          ),
                                          Positioned(
                                            left: 0,
                                            right: 0,
                                            bottom: 0,
                                            child: Container(
                                              height: 1,
                                              color: Theme.of(context)
                                                  .colorScheme
                                                  .outlineVariant,
                                            ),
                                          ),
                                          if (point.value != null)
                                            AnimatedContainer(
                                              duration:
                                                  MediaQuery.disableAnimationsOf(
                                                    context,
                                                  )
                                                  ? Duration.zero
                                                  : const Duration(
                                                      milliseconds: 300,
                                                    ),
                                              width: 22,
                                              height: math.max(
                                                6,
                                                104 * point.value! / maximum,
                                              ),
                                              decoration: BoxDecoration(
                                                color: point.value == 0
                                                    ? Theme.of(context)
                                                          .colorScheme
                                                          .primary
                                                    : barColor,
                                                borderRadius:
                                                    BorderRadius.circular(8),
                                              ),
                                            ),
                                          if (!quit &&
                                              point.target != null &&
                                              point.value != null)
                                            Positioned(
                                              bottom:
                                                  (104 *
                                                          point.target! /
                                                          maximum)
                                                      .clamp(0, 102),
                                              child: Container(
                                                width: 28,
                                                height: 2,
                                                color: Theme.of(context)
                                                    .colorScheme
                                                    .tertiary,
                                              ),
                                            ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    FittedBox(
                                      child: Text(
                                        dayKey(point.date) == dayKey(now)
                                            ? s.todayTab
                                            : DateFormat.E(s.localeName)
                                                  .format(point.date)
                                                  .replaceAll('.', ''),
                                        style: Theme.of(context)
                                            .textTheme
                                            .labelSmall,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        quit ? s.chartQuitShort : s.chartReduceShort,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ),
                    IconButton(
                      key: const Key('chartInfo'),
                      tooltip: s.chartDetails,
                      onPressed: () => showAppSheet(
                        context,
                        title: s.chartDetails,
                        body:
                            '${quit ? s.quitChartHint : s.puffChartHint}\n\n${quit ? s.heatmapQuitLegend : s.heatmapPuffLegend}',
                        closeLabel: s.backButton,
                      ),
                      icon: const Icon(Icons.info_outline_rounded, size: 18),
                    ),
                  ],
                ),
              ],
            ),
          ),
        if (showMap)
          MetricCard(
            title: s.historyMap,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(s.mapShort, style: Theme.of(context).textTheme.bodySmall),
                const SizedBox(height: 16),
                // Weekdays run down; calendar weeks advance left to right.
                for (var row = 0; row < 7; row++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 32,
                          child: Text(
                            DateFormat.E(s.localeName)
                                .format(DateTime(2026, 10, 12 + row))
                                .replaceAll('.', ''),
                            style: Theme.of(context).textTheme.labelSmall,
                          ),
                        ),
                        for (final point in weeks.map((week) => week[row]))
                          if (point == null)
                            const Expanded(child: SizedBox())
                          else
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 3,
                                ),
                                child: Semantics(
                                  label: detail(point),
                                  child: Tooltip(
                                    message: detail(point),
                                    triggerMode: TooltipTriggerMode.tap,
                                    child: AspectRatio(
                                      aspectRatio: 1.8,
                                      child: Container(
                                        decoration: BoxDecoration(
                                          color: point.value == null
                                              ? Theme.of(context)
                                                    .scaffoldBackgroundColor
                                              : Color.lerp(
                                                  Theme.of(context)
                                                      .colorScheme
                                                      .surfaceContainerHighest,
                                                  Theme.of(context)
                                                      .colorScheme
                                                      .primary,
                                                  (1 -
                                                          point.value! /
                                                              intensityMax)
                                                      .clamp(0.0, 1.0),
                                                ),
                                          borderRadius: BorderRadius.circular(
                                            5,
                                          ),
                                          border: Border.all(
                                            color:
                                                dayKey(point.date) ==
                                                    dayKey(now)
                                                ? Theme.of(context)
                                                      .colorScheme
                                                      .onSurface
                                                : Theme.of(context)
                                                      .colorScheme
                                                      .outlineVariant,
                                            width:
                                                dayKey(point.date) ==
                                                    dayKey(now)
                                                ? 2
                                                : 1,
                                          ),
                                        ),
                                        child: point.value == 0
                                            ? Center(
                                                child: Icon(
                                                  Icons.check_rounded,
                                                  size: 14,
                                                  color: Theme.of(context)
                                                      .colorScheme
                                                      .onPrimary,
                                                ),
                                              )
                                            : null,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                      ],
                    ),
                  ),
                const SizedBox(height: 10),
                Text(
                  '${dayText(dayKey(points.first.date), s.localeName)} — ${dayText(dayKey(points.last.date), s.localeName)}',
                  style: Theme.of(context).textTheme.labelMedium,
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 5,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      s.lessIntensity,
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                    for (var level = 0; level < 5; level++)
                      Container(
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(
                          color: Color.lerp(
                            Theme.of(context).colorScheme.primary,
                            Theme.of(context)
                                .colorScheme
                                .surfaceContainerHighest,
                            level / 4,
                          ),
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                    Text(
                      s.moreIntensity,
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  s.chartEmptyKey,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
      ],
    );
  }
}
