import 'package:flutter/material.dart';

import '../../journey/presentation/journey_sync_tile.dart';

import '../../../core/observability/product_events.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/design/app_tokens.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../../../shared/widgets/app_page.dart';
import '../../../shared/widgets/async_action_button.dart';
import '../../../shared/widgets/metric_card.dart';
import '../../../shared/widgets/journey_orbit.dart';
import '../../../shared/widgets/journey_visuals.dart';
import '../../journey/domain/models.dart';
import '../../journey/domain/progress_calculator.dart';
import '../../journey/presentation/journey_controller.dart';

class OnboardingPage extends ConsumerStatefulWidget {
  const OnboardingPage({super.key});
  @override
  ConsumerState<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends ConsumerState<OnboardingPage> {
  @override
  void initState() {
    super.initState();
    productTelemetry.event(ProductEvent.onboardingStarted);
  }

  int _step = 0;
  GoalType? _goal;
  SpendPeriod _period = SpendPeriod.monthly;
  final _puffs = TextEditingController();
  final _spend = TextEditingController();
  final _target = TextEditingController();
  final _form = GlobalKey<FormState>();
  @override
  void dispose() {
    _puffs.dispose();
    _spend.dispose();
    _target.dispose();
    super.dispose();
  }

  int? get _spendCents {
    final value = _spend.text.trim().replaceAll(',', '.');
    if (value.isEmpty) return 0;
    if (!RegExp(r'^\d{1,7}(\.\d{1,2})?$').hasMatch(value)) return null;
    final parts = value.split('.');
    return int.parse(parts.first) * 100 +
        (parts.length == 1 ? 0 : int.parse(parts.last.padRight(2, '0')));
  }

  String _periodLabel(AppLocalizations s, SpendPeriod p) => switch (p) {
    SpendPeriod.weekly => s.weekly,
    SpendPeriod.fortnightly => s.fortnightly,
    SpendPeriod.monthly => s.monthly,
  };
  void _next() {
    if (_step == 2 && !_form.currentState!.validate()) {
      return;
    }
    if (_step == 2 &&
        (_target.text.isEmpty ||
            (int.tryParse(_target.text) ?? 0) > int.parse(_puffs.text))) {
      _target.text =
          '${ProgressCalculator.suggestedTarget(int.parse(_puffs.text))}';
    }
    setState(() => _step++);
  }

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final goalLabel = _goal == GoalType.quit ? s.quitGoal : s.reduceGoal;
    final titles = [
      s.welcomeTitle,
      s.goalQuestion,
      s.consumptionQuestion,
      s.summaryTitle,
    ];
    final contents = <Widget>[
      if (_step == 0) ...[
        Text(s.welcomeBody, style: text.bodyLarge),
        const SizedBox(height: AppSpacing.lg),
        Text(s.adultNotice),
        Text(s.productNotice),
      ],
      if (_step == 1) ...[
        _GoalChoice(
          icon: Icons.north_east_rounded,
          title: s.quitGoal,
          description: s.quitExplanation,
          selected: _goal == GoalType.quit,
          onTap: () => setState(() => _goal = GoalType.quit),
        ),
        _GoalChoice(
          icon: Icons.tune_rounded,
          title: s.reduceGoal,
          description: s.reduceExplanation,
          selected: _goal == GoalType.reduce,
          onTap: () => setState(() => _goal = GoalType.reduce),
        ),
      ],
      if (_step == 2) ...[
        Text(s.estimateHint),
        const SizedBox(height: AppSpacing.lg),
        _OnboardingField(
          label: s.puffsPerDay,
          child: TextFormField(
            key: const Key('estimatedPuffs'),
            controller: _puffs,
            decoration: InputDecoration(
              prefixIcon: Icon(Icons.equalizer_rounded),
            ),
            keyboardType: TextInputType.number,
            validator: (v) {
              final n = int.tryParse(v ?? '');
              return n == null || n < 1 || n > 100000 ? s.invalidPuffs : null;
            },
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        ExpansionTile(
          key: const Key('optionalSpend'),
          title: Text(s.optionalSpend),
          shape: const Border(),
          collapsedShape: const Border(),
          maintainState: true,
          children: [
            _OnboardingField(
              label: s.spendPerPurchase,
              child: TextFormField(
                key: const Key('estimatedSpend'),
                controller: _spend,
                decoration: InputDecoration(
                  prefixIcon: Icon(Icons.account_balance_wallet_outlined),
                  prefixText: 'R\$ ',
                ),
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                validator: (_) =>
                    _spendCents == null || _spendCents! > 100000000
                    ? s.invalidSpend
                    : null,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            _OnboardingField(
              label: s.purchaseFrequency,
              child: DropdownButtonFormField<SpendPeriod>(
                initialValue: _period,
                isExpanded: true,
                decoration: InputDecoration(
                  prefixIcon: Icon(Icons.calendar_today_outlined),
                ),
                items: SpendPeriod.values
                    .map(
                      (p) => DropdownMenuItem(
                        value: p,
                        child: Text(_periodLabel(s, p)),
                      ),
                    )
                    .toList(),
                onChanged: (p) {
                  if (p != null) setState(() => _period = p);
                },
              ),
            ),
          ],
        ),
      ],
      if (_step == 3 && _goal == GoalType.reduce) ...[
        Text(s.targetHint),
        const SizedBox(height: AppSpacing.lg),
        _OnboardingField(
          label: s.dailyTarget,
          child: TextFormField(
            key: const Key('reduceTarget'),
            controller: _target,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              prefixIcon: Icon(Icons.track_changes_rounded),
            ),
            keyboardType: TextInputType.number,
            validator: (v) {
              final n = int.tryParse(v ?? '');
              return n == null || n < 1 || n > int.parse(_puffs.text)
                  ? s.invalidTarget
                  : null;
            },
          ),
        ),
      ],
      if (_step == 3)
        MetricCard(
          title: goalLabel,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              DetailRow(
                icon: Icons.equalizer_rounded,
                label: s.summaryPuffs(int.parse(_puffs.text)),
              ),
              DetailRow(
                icon: Icons.track_changes_rounded,
                label: _goal == GoalType.reduce
                    ? s.summaryTarget(int.tryParse(_target.text) ?? 0)
                    : s.quitExplanation,
              ),
              if ((_spendCents ?? 0) > 0)
                DetailRow(
                  icon: Icons.account_balance_wallet_outlined,
                  label: s.summarySpend(
                    NumberFormat.currency(
                      locale: 'pt_BR',
                      symbol: 'R\$',
                    ).format((_spendCents ?? 0) / 100),
                    _periodLabel(s, _period),
                  ),
                ),
              DetailRow(
                icon: Icons.calendar_today_outlined,
                label: s.summaryDate(s.startNow),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(s.estimateHint),
            ],
          ),
        ),
    ];
    return PopScope(
      canPop: _step == 0,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && _step > 0) setState(() => _step--);
      },
      child: Scaffold(
        body: AppPage(
          key: ValueKey(_step),
          children: [
            Text(s.appName, style: text.titleLarge),
            const SizedBox(height: AppSpacing.lg),
            Semantics(
              label: s.onboardingStep(_step + 1),
              child: Row(
                children: List.generate(
                  4,
                  (index) => Expanded(
                    child: Container(
                      height: 4,
                      margin: const EdgeInsets.only(right: 6),
                      decoration: BoxDecoration(
                        color: index <= _step
                            ? Theme.of(context).colorScheme.primary
                            : Theme.of(context).colorScheme.outlineVariant,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            if (_step == 0) ...[
              Center(child: JourneyOrbit()),
              const SizedBox(height: AppSpacing.xl),
            ],
            Text(titles[_step], style: text.headlineLarge),
            const SizedBox(height: AppSpacing.lg),
            Form(
              key: _form,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: contents,
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            if (_step < 3)
              FilledButton(
                key: const Key('onboardingNext'),
                onPressed: _step == 1 && _goal == null ? null : _next,
                child: Text(_step == 0 ? s.startButton : s.continueButton),
              ),
            if (_step == 0) const JourneySyncTile(restore: true),
            if (_step == 3)
              AsyncActionButton(
                key: const Key('finishOnboarding'),
                label: s.startJourney,
                action: () async {
                  if (!_form.currentState!.validate()) return false;
                  return ref
                      .read(journeyProvider.notifier)
                      .onboard(
                        OnboardingInput(
                          goal: _goal!,
                          puffs: int.parse(_puffs.text),
                          spendCents: _spendCents!,
                          period: _period,
                          // null means the repository resolves "now" atomically.
                          quitDate: null,
                          reduceTarget: _goal == GoalType.reduce
                              ? int.parse(_target.text)
                              : null,
                        ),
                      );
                },
              ),
            if (_step > 0)
              TextButton(
                onPressed: () => setState(() => _step--),
                child: Text(s.backButton),
              ),
          ],
        ),
      ),
    );
  }
}

/// Labels stay outside the filled surface so long copy can wrap without
/// intersecting the input border, including at larger accessibility sizes.
class _OnboardingField extends StatelessWidget {
  const _OnboardingField({required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      ExcludeSemantics(
        child: Text(label, style: Theme.of(context).textTheme.titleSmall),
      ),
      const SizedBox(height: AppSpacing.sm),
      Semantics(label: label, child: child),
    ],
  );
}

class _GoalChoice extends StatelessWidget {
  const _GoalChoice({
    required this.title,
    required this.description,
    required this.selected,
    required this.onTap,
    required this.icon,
  });
  final String title;
  final String description;
  final bool selected;
  final VoidCallback onTap;
  final IconData icon;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.md),
    child: Semantics(
      selected: selected,
      child: OutlinedButton(
        onPressed: onTap,
        style: OutlinedButton.styleFrom(
          alignment: Alignment.centerLeft,
          side: BorderSide(
            color: selected
                ? Theme.of(context).colorScheme.primary
                : Theme.of(context).colorScheme.outlineVariant,
            width: selected ? 2 : 1,
          ),
          padding: const EdgeInsets.all(AppSpacing.lg),
          backgroundColor: selected
              ? Theme.of(context).colorScheme.primaryContainer
              : Theme.of(context).colorScheme.surface,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  icon,
                  color: Theme.of(context).colorScheme.primary,
                  size: 28,
                ),
                const Spacer(),
                Icon(
                  selected
                      ? Icons.check_circle_rounded
                      : Icons.radio_button_unchecked,
                  color: selected
                      ? Theme.of(context).colorScheme.primary
                      : Theme.of(context).colorScheme.onSurfaceVariant,
                  size: 22,
                ),
              ],
            ),
            const SizedBox(height: 20),
            Text(title, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: AppSpacing.sm),
            Text(description),
          ],
        ),
      ),
    ),
  );
}
