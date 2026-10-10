import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/design/app_tokens.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../../../shared/widgets/app_page.dart';
import '../../../shared/widgets/async_action_button.dart';
import '../../../shared/widgets/metric_card.dart';
import '../../journey/domain/models.dart';
import '../../journey/domain/progress_calculator.dart';
import '../../journey/presentation/journey_controller.dart';

class OnboardingPage extends ConsumerStatefulWidget {
  const OnboardingPage({super.key});
  @override
  ConsumerState<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends ConsumerState<OnboardingPage> {
  int _step = 0;
  GoalType? _goal;
  SpendPeriod _period = SpendPeriod.monthly;
  DateTime? _quitDate;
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
    if ((_step == 2 || (_step == 3 && _goal == GoalType.reduce)) &&
        !_form.currentState!.validate()) {
      return;
    }
    if (_step == 2 && _target.text.isEmpty) {
      _target.text =
          '${ProgressCalculator.suggestedTarget(int.parse(_puffs.text))}';
    }
    setState(() => _step++);
  }

  Future<void> _chooseDate() async {
    final now = ref.read(clockProvider)().toLocal();
    final tomorrow = DateTime(now.year, now.month, now.day + 1);
    final date = await showDatePicker(
      context: context,
      firstDate: tomorrow,
      lastDate: DateTime(now.year + 1, now.month, now.day),
      initialDate: _quitDate != null && !_quitDate!.isBefore(tomorrow)
          ? _quitDate
          : tomorrow,
    );
    if (date != null && mounted) setState(() => _quitDate = date);
  }

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final goalLabel = _goal == GoalType.quit ? s.quitGoal : s.reduceGoal;
    final date = DateFormat.yMd('pt_BR')
        .format((_quitDate ?? ref.read(clockProvider)()).toLocal());
    final titles = [
      s.welcomeTitle,
      s.goalQuestion,
      s.consumptionQuestion,
      _goal == GoalType.quit ? s.startQuestion : s.targetQuestion,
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
          title: s.quitGoal,
          description: s.quitExplanation,
          selected: _goal == GoalType.quit,
          onTap: () => setState(() => _goal = GoalType.quit),
        ),
        _GoalChoice(
          title: s.reduceGoal,
          description: s.reduceExplanation,
          selected: _goal == GoalType.reduce,
          onTap: () => setState(() => _goal = GoalType.reduce),
        ),
      ],
      if (_step == 2) ...[
        Text(s.estimateHint),
        const SizedBox(height: AppSpacing.lg),
        TextFormField(
          key: const Key('estimatedPuffs'),
          controller: _puffs,
          decoration: InputDecoration(labelText: s.puffsPerDay),
          keyboardType: TextInputType.number,
          validator: (v) {
            final n = int.tryParse(v ?? '');
            return n == null || n < 1 || n > 100000 ? s.invalidPuffs : null;
          },
        ),
        const SizedBox(height: AppSpacing.lg),
        TextFormField(
          key: const Key('estimatedSpend'),
          controller: _spend,
          decoration: InputDecoration(
            labelText: s.spendPerPurchase,
            prefixText: 'R\$ ',
          ),
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          validator: (_) => _spendCents == null || _spendCents! > 100000000
              ? s.invalidSpend
              : null,
        ),
        const SizedBox(height: AppSpacing.lg),
        DropdownButtonFormField<SpendPeriod>(
          initialValue: _period,
          decoration: InputDecoration(labelText: s.purchaseFrequency),
          items: SpendPeriod.values
              .map(
                (p) =>
                    DropdownMenuItem(value: p, child: Text(_periodLabel(s, p))),
              )
              .toList(),
          onChanged: (p) {
            if (p != null) setState(() => _period = p);
          },
        ),
      ],
      if (_step == 3 && _goal == GoalType.quit) ...[
        _GoalChoice(
          title: s.startNow,
          description: s.startNowHint,
          selected: _quitDate == null,
          onTap: () => setState(() => _quitDate = null),
        ),
        _GoalChoice(
          title: s.chooseDate,
          description: _quitDate == null ? s.futureDateHint : date,
          selected: _quitDate != null,
          onTap: _chooseDate,
        ),
      ],
      if (_step == 3 && _goal == GoalType.reduce) ...[
        Text(s.targetHint),
        const SizedBox(height: AppSpacing.lg),
        TextFormField(
          key: const Key('reduceTarget'),
          controller: _target,
          decoration: InputDecoration(labelText: s.dailyTarget),
          keyboardType: TextInputType.number,
          validator: (v) {
            final n = int.tryParse(v ?? '');
            return n == null || n < 1 || n > int.parse(_puffs.text)
                ? s.invalidTarget
                : null;
          },
        ),
      ],
      if (_step == 4)
        MetricCard(
          title: goalLabel,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(s.summaryPuffs(_puffs.text)),
              Text(
                _goal == GoalType.reduce
                    ? s.summaryTarget(_target.text)
                    : s.quitExplanation,
              ),
              Text(
                s.summarySpend(
                  NumberFormat.currency(
                    locale: 'pt_BR',
                    symbol: 'R\$',
                  ).format((_spendCents ?? 0) / 100),
                  _periodLabel(s, _period),
                ),
              ),
              Text(
                s.summaryDate(
                  _goal == GoalType.reduce || _quitDate == null
                      ? s.startNow
                      : date,
                ),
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
          children: [
            Text(s.appName, style: text.titleLarge),
            const SizedBox(height: AppSpacing.lg),
            LinearProgressIndicator(
              value: (_step + 1) / 5,
              semanticsLabel: s.onboardingStep(_step + 1),
            ),
            const SizedBox(height: AppSpacing.xl),
            Text(titles[_step], style: text.headlineMedium),
            const SizedBox(height: AppSpacing.lg),
            Form(
              key: _form,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: contents,
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            if (_step < 4)
              FilledButton(
                key: const Key('onboardingNext'),
                onPressed: _step == 1 && _goal == null ? null : _next,
                child: Text(_step == 0 ? s.startButton : s.continueButton),
              ),
            if (_step == 4)
              AsyncActionButton(
                key: const Key('finishOnboarding'),
                label: s.startJourney,
                action: () => ref
                    .read(journeyProvider.notifier)
                    .onboard(
                      OnboardingInput(
                        goal: _goal!,
                        puffs: int.parse(_puffs.text),
                        spendCents: _spendCents!,
                        period: _period,
                        quitDate: _goal == GoalType.quit ? _quitDate : null,
                        reduceTarget: _goal == GoalType.reduce
                            ? int.parse(_target.text)
                            : null,
                      ),
                    ),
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

class _GoalChoice extends StatelessWidget {
  const _GoalChoice({
    required this.title,
    required this.description,
    required this.selected,
    required this.onTap,
  });
  final String title;
  final String description;
  final bool selected;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.md),
    child: Semantics(
      selected: selected,
      child: OutlinedButton(
        onPressed: onTap,
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.all(AppSpacing.lg),
          backgroundColor: selected
              ? Theme.of(context).colorScheme.primaryContainer
              : null,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: AppSpacing.sm),
            Text(description),
          ],
        ),
      ),
    ),
  );
}
