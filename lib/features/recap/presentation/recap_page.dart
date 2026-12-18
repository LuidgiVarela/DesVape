import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/l10n/localized_context.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../shared/widgets/app_page.dart';
import '../../../shared/widgets/journey_view.dart';
import '../../../shared/widgets/metric_card.dart';
import '../../../shared/widgets/mascot_view.dart';
import '../domain/monthly_recap.dart';
import '../../gamification/presentation/gamification_providers.dart';

String monthName(DateTime month, [String locale = 'pt_BR']) =>
    (locale.startsWith("pt")
            ? DateFormat("MMMM yyyy", locale)
            : DateFormat.yMMMM(locale))
        .format(month);
String recapDuration(Duration duration, AppLocalizations s) =>
    duration.inDays > 0
    ? s.shortDays(duration.inDays)
    : '${duration.inHours}h ${duration.inMinutes % 60}min';

class RecapPage extends StatelessWidget {
  const RecapPage({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(context.l10n.monthlyRecaps)),
    body: JourneyView(
      builder: (context, data, now) {
        final recaps = MonthlyRecap.history(data, now);
        return AppPage(
          children: [
            if (recaps.isEmpty)
              MetricCard(
                title: context.l10n.yourMonthIsUnderway,
                child: Text(context.l10n.yourFirstRecapAppearsAt),
              ),
            for (final recap in recaps)
              MetricCard(
                title: monthName(recap.month, context.l10n.localeName),
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(context.l10n.reviewMyMonth),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => RecapStory(recap: recap),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    ),
  );
}

class RecapStory extends StatefulWidget {
  const RecapStory({required this.recap, super.key});
  final MonthlyRecap recap;
  @override
  State<RecapStory> createState() => _RecapStoryState();
}

class _RecapStoryState extends State<RecapStory> {
  final _controller = PageController();
  int _index = 0;
  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final r = widget.recap;
    final next = DateFormat(
      'MMMM',
      context.l10n.localeName,
    ).format(DateTime(r.month.year, r.month.month + 1));
    final slides = <({String title, String value, String detail})>[
      (
        title: context.l10n.yourArgOnDesvape(
          monthName(r.month, context.l10n.localeName),
        ),
        value: context.l10n.oneStepAtATime375,
        detail: context.l10n.aStoryToldThroughYour,
      ),
      if (r.recordedDays > 0)
        (
          title: context.l10n.puffsLogged,
          value: '${r.puffs}',
          detail: context.l10n.recapRecordedSummary(r.recordedDays),
        ),
      if (r.changePercent != null)
        (
          title: context.l10n.loggedDailyAverage,
          value:
              '${r.changePercent!.abs().toStringAsFixed(0)}% ${r.changePercent! <= 0 ? context.l10n.recapLower : context.l10n.recapHigher}',
          detail: context.l10n.comparedWithThePreviousMonth,
        ),
      if (r.cravings > 0)
        (
          title: context.l10n.totalCravingsLabel,
          value: '${r.cravings}',
          detail: context.l10n.breaksYouConfirmed,
        ),
      if (r.bestQuit > Duration.zero)
        (
          title: context.l10n.bestStreakThisMonth,
          value: recapDuration(r.bestQuit, context.l10n),
          detail: context.l10n.timeWithinThisMonthAll(
            recapDuration(r.totalQuit, context.l10n),
          ),
        ),
      if (r.bestReductionDays > 0)
        (
          title: context.l10n.consistencyThisMonth,
          value: context.l10n.shortDays(r.bestReductionDays),
          detail: context.l10n.yourLongestStreakOfLogged,
        ),
      if (r.dominant != null)
        (
          title: context.l10n.timeWithTheMostEntries,
          value: [
            context.l10n.puffTimingOvernight,
            context.l10n.puffTimingMorning,
            context.l10n.puffTimingAfternoon,
            context.l10n.puffTimingEvening,
          ][r.dominant!.index],
          detail: context.l10n.aTimeToNoticeWithout,
        ),
      (
        title: context.l10n.argStartsHere(next),
        value: context.l10n.oneStepAtATime394,
        detail: context.l10n.whatYouWentThroughIs,
      ),
    ];
    return Scaffold(
      appBar: AppBar(title: Text(monthName(r.month, context.l10n.localeName))),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: LinearProgressIndicator(
                value: (_index + 1) / slides.length,
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _controller,
                itemCount: slides.length,
                onPageChanged: (i) => setState(() => _index = i),
                itemBuilder: (context, i) {
                  final slide = slides[i];
                  return Center(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(28),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            slide.title,
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          const SizedBox(height: 28),
                          Text(
                            slide.value,
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.displaySmall
                                ?.copyWith(
                                  color: Theme.of(context).colorScheme.primary,
                                ),
                          ),
                          const SizedBox(height: 20),
                          Text(slide.detail, textAlign: TextAlign.center),
                          if (i == slides.length - 1 && _index == i)
                            Consumer(
                              builder: (_, ref, _) => MascotView(
                                equipment:
                                    ref.watch(equippedItemsProvider) ??
                                    const {},
                                size: 160,
                                state: MascotVisualState.positive,
                                soundEnabled: false,
                              ),
                            ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(24),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () => _index == slides.length - 1
                      ? showModalBottomSheet<void>(
                          context: context,
                          isScrollControlled: true,
                          useSafeArea: true,
                          builder: (_) => SingleChildScrollView(
                            child: MonthlyShareCard(recap: r),
                          ),
                        )
                      : _controller.nextPage(
                          duration: MediaQuery.disableAnimationsOf(context)
                              ? Duration.zero
                              : const Duration(milliseconds: 250),
                          curve: Curves.easeOut,
                        ),
                  child: Text(
                    _index == slides.length - 1
                        ? context.l10n.shareMyMonth
                        : context.l10n.continueButton,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Separate renderable surface: excludes name, email, photo and puff totals.
/// Can be wrapped in a RepaintBoundary by a future PNG/share adapter.
class MonthlyShareCard extends StatelessWidget {
  const MonthlyShareCard({required this.recap, super.key});
  final MonthlyRecap recap;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(24),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(context.l10n.previewSocialSharingIsNot),
        const SizedBox(height: 16),
        AspectRatio(
          aspectRatio: 9 / 16,
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(28),
            ),
            child: DefaultTextStyle(
              style: Theme.of(context).textTheme.titleLarge!.copyWith(
                color: Theme.of(context).colorScheme.onPrimaryContainer,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  const Text('DesVape'),
                  Text(
                    context.l10n.myArg(
                      monthName(recap.month, context.l10n.localeName),
                    ),
                    textAlign: TextAlign.center,
                  ),
                  if (recap.cravings > 0)
                    Text(
                      '${recap.cravings} ${recap.cravings == 1 ? 'vontade superada' : 'vontades superadas'}',
                      textAlign: TextAlign.center,
                    ),
                  if (recap.bestQuit > Duration.zero)
                    Text(
                      context.l10n.argMyBestStreak(
                        recapDuration(recap.bestQuit, context.l10n),
                      ),
                      textAlign: TextAlign.center,
                    ),
                  if (recap.bestReductionDays > 0)
                    Text(
                      context.l10n.recapConsistency(recap.bestReductionDays),
                      textAlign: TextAlign.center,
                    ),
                  Text(
                    context.l10n.oneStepAtATime401,
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    ),
  );
}
