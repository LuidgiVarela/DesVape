import '../../../core/l10n/localized_context.dart';

import 'package:flutter/material.dart';

import '../../../shared/widgets/app_sheet.dart';
import '../domain/journey_evolution.dart';

class JourneyEvolutionCard extends StatelessWidget {
  const JourneyEvolutionCard({required this.evolution, super.key});
  final JourneyEvolution evolution;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    final ink = dark ? const Color(0xffedf5e9) : const Color(0xff173b39);
    final accent = dark ? const Color(0xffe0b778) : const Color(0xff936021);
    final s = evolution;
    final l = context.l10n;
    final stages = [
      l.progressFirstSteps,
      l.progressFindingPace,
      l.progressConsistency,
      l.progressSteady,
    ];
    final title = s.ready ? stages[s.stage] : l.progressGettingStarted;
    return Container(
      margin: const EdgeInsets.only(bottom: 24),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: dark
              ? const [Color(0xff224944), Color(0xff16332f)]
              : const [Color(0xffe5eee0), Color(0xfff3efe3)],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  context.l10n.yourHabitsDays,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: ink,
                    letterSpacing: 1.5,
                  ),
                ),
              ),
              IconButton(
                tooltip: context.l10n.howWeCalculateYourHabits,
                icon: Icon(Icons.info_outline_rounded, size: 19, color: ink),
                onPressed: () => showAppSheet(
                  context,
                  title: context.l10n.aLookAtYourJourney,
                  body: context.l10n.weUseTheLastFull,
                  closeLabel: context.l10n.gotIt,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            title,
            style: theme.textTheme.headlineSmall?.copyWith(
              color: ink,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            !s.ready
                ? context.l10n.eachDayHelpsRevealYour
                : s.stage == 3
                ? context.l10n.oneStepAtATime
                : context.l10n.yourJourneyContinuesOneDay,
            style: theme.textTheme.bodyMedium?.copyWith(color: ink),
          ),
          const SizedBox(height: 28),
          Semantics(
            label: s.ready
                ? context.l10n.recentHabitsArg(title)
                : context.l10n.waitingForThreeFullDays,
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: s.ready ? s.value : 0),
              duration: MediaQuery.disableAnimationsOf(context)
                  ? Duration.zero
                  : const Duration(milliseconds: 650),
              curve: Curves.easeOutCubic,
              builder: (context, value, _) => Column(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: LinearProgressIndicator(
                      value: value,
                      minHeight: 10,
                      color: accent,
                      backgroundColor: ink.withValues(alpha: .12),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      for (var i = 0; i < 4; i++)
                        Icon(
                          s.ready && s.stage >= i
                              ? Icons.radio_button_checked
                              : Icons.radio_button_unchecked,
                          size: 18,
                          color: s.ready && s.stage >= i
                              ? accent
                              : ink.withValues(alpha: .35),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            s.ready
                ? context.l10n.argOfDaysWithData(
                    s.observedDays,
                    s.stage < 3 ? l.progressNextStage(stages[s.stage + 1]) : '',
                  )
                : context.l10n.argOfDaysToReveal(s.observedDays),
            style: theme.textTheme.labelMedium?.copyWith(color: ink),
          ),
        ],
      ),
    );
  }
}
