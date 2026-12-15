import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/database/app_database.dart';
import '../../../core/design/app_tokens.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/observability/product_events.dart';
import '../../../shared/widgets/async_action_button.dart';
import '../../journey/domain/models.dart';
import '../../journey/domain/progress_calculator.dart';
import '../../journey/presentation/journey_controller.dart';
import '../../journey/presentation/journey_sync_tile.dart';
import '../../plans/presentation/subscription_controller.dart';
import '../data/onboarding_draft.dart';
import 'companion_landscape.dart';
import 'intro_previews.dart';

class OnboardingPage extends ConsumerWidget {
  const OnboardingPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final db = ref.watch(localDatabaseProvider);
    return _JourneySetup(key: ObjectKey(db), db: db);
  }
}

class _JourneySetup extends ConsumerStatefulWidget {
  const _JourneySetup({required this.db, super.key});
  final AppDatabase db;
  @override
  ConsumerState<_JourneySetup> createState() => _JourneySetupState();
}

class _JourneySetupState extends ConsumerState<_JourneySetup> {
  late OnboardingDraft draft;
  final _puffs = TextEditingController();
  final _target = TextEditingController();
  final _spend = TextEditingController();
  final _form = GlobalKey<FormState>();
  final _spending = ExpansibleController();
  bool _ready = false, _failed = false, _saving = false, _saveError = false;
  Future<void> _writes = Future.value();

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final data = await OnboardingDraft.load(widget.db);
      if (!mounted) return;
      draft = data;
      _puffs.text = data.puffs;
      _target.text = data.target;
      _spend.text = data.spend;
      for (final field in [_puffs, _spend, _target]) {
        field.addListener(_edit);
      }
      if (data.step == IntroStep.welcome) {
        productTelemetry.event(ProductEvent.onboardingStarted);
      }
      setState(() => _ready = true);
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  void _edit() {
    if (draft.puffs == _puffs.text &&
        draft.spend == _spend.text &&
        draft.target == _target.text) {
      return;
    }
    _change(() {
      if (draft.puffs != _puffs.text &&
          draft.limit == ProgressCalculator.suggestedTarget(draft.baseline)) {
        draft.target = '';
      }
      draft.puffs = _puffs.text;
      draft.spend = _spend.text;
      if (draft.step == IntroStep.plan) draft.target = _target.text;
    });
  }

  void _change(VoidCallback update) {
    if (_saving) return;
    setState(update);
    final db = widget.db;
    _writes = _writes
        .then((_) => draft.save(db))
        .then((_) {
          if (mounted && _saveError) setState(() => _saveError = false);
        })
        .catchError((Object error) {
          if (mounted) setState(() => _saveError = true);
        });
  }

  @override
  void dispose() {
    _spending.dispose();
    _puffs.dispose();
    _spend.dispose();
    _target.dispose();
    super.dispose();
  }

  void _move(int delta) {
    if (_saving) return;
    if (delta > 0 && !_form.currentState!.validate()) {
      if (draft.step == IntroStep.usage && draft.spendCents == null) {
        _spending.expand();
      }
      return;
    }
    if (delta > 0 && draft.step == IntroStep.usage) {
      if (!draft.validTarget || draft.target.isEmpty) {
        draft.target = ProgressCalculator.suggestedTarget(draft.baseline)
            .toString();
      }
      _target.text = draft.target;
    }
    FocusScope.of(context).unfocus();
    _change(() => draft.step = IntroStep.values[draft.step.index + delta]);
  }

  Future<bool> _finish() async {
    if (_saving || !draft.validUsage || !draft.validTarget) return false;
    setState(() => _saving = true);
    try {
      await _writes;
      if (!mounted || !identical(widget.db, ref.read(localDatabaseProvider))) {
        return false;
      }
      return await ref
          .read(journeyProvider.notifier)
          .onboard(
            OnboardingInput(
              goal: draft.goal!,
              puffs: draft.baseline,
              spendCents: draft.spendCents!,
              period: draft.period,
              reduceTarget: draft.goal == GoalType.reduce ? draft.limit : null,
            ),
          );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  String _periodLabel(AppLocalizations s, SpendPeriod p) => switch (p) {
    SpendPeriod.weekly => s.weekly,
    SpendPeriod.fortnightly => s.fortnightly,
    SpendPeriod.monthly => s.monthly,
  };

  String get _reason => switch (draft.motivation) {
    Motivation.freedom =>
      'Perceber quando você usa o vape é um passo para retomar suas escolhas.',
    Motivation.money =>
      draft.spendCents == 0
          ? 'Se quiser acompanhar seus gastos, volte à etapa de consumo e informe o valor de uma compra.'
          : 'Veja quanto o vape representa no seu orçamento a cada mês.',
    Motivation.people =>
      'Quando bater a vontade, lembre de quem você quer ter por perto.',
    Motivation.wellbeing =>
      'Reserve um momento do seu dia para cuidar de você.',
    null =>
      'Use a estimativa de hoje como referência para acompanhar seu progresso.',
  };

  String get _advice => switch (draft.difficulty) {
    Difficulty.urge => 'Quando a vontade vier forte, experimente um puzzle curto antes de decidir o que fazer.',
    Difficulty.stress =>
      'Em um dia tenso, experimente a pausa guiada para respirar no seu ritmo.',
    Difficulty.routine => 'Quando a mão for buscar o vape por hábito, tente ocupar esse momento com um puzzle.',
    Difficulty.social => 'Quando alguém usar vape perto de você, abra uma pausa discreta no celular.',
    null => 'Na tela Hoje, você pode fazer uma pausa guiada ou resolver puzzles com novas fases a cada partida.',
  };

  List<Widget> _choices<T>(
    T? selected,
    void Function(T?) set,
    List<(T, IconData, String, String?)> values,
  ) {
    return [
      for (final (value, icon, label, detail) in values)
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: _Choice(
            selected: value == selected,
            icon: icon,
            title: label,
            description: detail,
            onTap: () {
              if (!MediaQuery.disableAnimationsOf(context)) {
                HapticFeedback.selectionClick();
              }
              _change(
                () => set(
                  value == selected && draft.step != IntroStep.goal
                      ? null
                      : value,
                ),
              );
            },
          ),
        ),
    ];
  }

  List<Widget> _content(AppLocalizations s) {
    final text = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final reduce = draft.goal == GoalType.reduce;
    final amount = NumberFormat.currency(
      locale: 'pt_BR',
      symbol: 'R\$',
    ).format((draft.spendCents ?? 0) / 100 * 30 / draft.period.days);
    return switch (draft.step) {
      IntroStep.welcome => [
        const CompanionLandscape(),
        const SizedBox(height: 26),
        Align(
          alignment: Alignment.centerLeft,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 280),
            child: Text(s.welcomeTitle, style: text.headlineLarge),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'Um passo de cada vez para reduzir ou deixar o vape, com apoio nos momentos de vontade.',
          style: text.bodyLarge,
        ),
        const SizedBox(height: 20),
        Text(
          '${s.adultNotice} ${s.productNotice}',
          style: text.bodySmall?.copyWith(color: colors.onSurfaceVariant),
        ),
      ],
      IntroStep.goal => [
        const _Emblem(Icons.route_rounded),
        _Heading(
          s.goalQuestion,
          'Escolha o que faz sentido para você neste momento.',
        ),
        ..._choices(draft.goal, (v) => draft.goal = v, [
          (GoalType.quit, Icons.flag_outlined, s.quitGoal, s.quitExplanation),
          (
            GoalType.reduce,
            Icons.trending_down_rounded,
            s.reduceGoal,
            s.reduceExplanation,
          ),
        ]),
      ],
      IntroStep.usage => [
        const _Emblem(Icons.insights_rounded),
        _Heading(
          s.consumptionQuestion,
          '${s.estimateHint} Isso ajuda a definir seu ponto de partida.',
        ),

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
              return draft.validBaseline ? null : s.invalidPuffs;
            },
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        ExpansionTile(
          key: const Key('optionalSpend'),
          controller: _spending,
          title: Text(s.optionalSpend),
          shape: const Border(),
          collapsedShape: const Border(),
          maintainState: true,
          initiallyExpanded: _spend.text.isNotEmpty,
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
                    draft.spendCents == null ? s.invalidSpend : null,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            _OnboardingField(
              label: s.purchaseFrequency,
              child: DropdownButtonFormField<SpendPeriod>(
                initialValue: draft.period,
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
                  if (p != null) _change(() => draft.period = p);
                },
              ),
            ),
          ],
        ),
      ],

      IntroStep.motivation => [
        const _Heading(
          'O que mais te motiva?',
          'Escolha o motivo mais importante para você hoje.',
        ),
        ..._choices(draft.motivation, (v) => draft.motivation = v, [
          (
            Motivation.freedom,
            Icons.explore_outlined,
            'Ter mais liberdade',
            null,
          ),
          (
            Motivation.wellbeing,
            Icons.favorite_border_rounded,
            'Cuidar do meu bem-estar',
            null,
          ),
          (Motivation.money, Icons.savings_outlined, 'Gastar menos', null),
          (
            Motivation.people,
            Icons.people_outline_rounded,
            'Estar presente para quem amo',
            null,
          ),
        ]),
        Text(
          'Esta e as próximas duas perguntas são opcionais. As respostas ficam neste aparelho até concluir a configuração.',
          style: text.bodySmall?.copyWith(color: colors.onSurfaceVariant),
        ),
      ],
      IntroStep.difficulty => [
        const _Heading(
          'Quando é mais difícil ficar sem vape?',
          'Vamos escolher uma ferramenta para esse momento.',
        ),
        ..._choices(draft.difficulty, (v) => draft.difficulty = v, [
          (
            Difficulty.stress,
            Icons.air_rounded,
            'Quando estou sob estresse',
            null,
          ),
          (
            Difficulty.routine,
            Icons.repeat_rounded,
            'No automático, durante o dia',
            null,
          ),
          (
            Difficulty.urge,
            Icons.bolt_rounded,
            'Quando a vontade é intensa',
            null,
          ),
          (
            Difficulty.social,
            Icons.groups_outlined,
            'Perto de quem usa vape',
            null,
          ),
        ]),
      ],
      IntroStep.attempts => [
        const _Emblem(Icons.wb_twilight_rounded),
        const _Heading(
          'Você já tentou mudar seu uso de vape?',
          'Cada tentativa ajuda a descobrir o que funciona para você.',
        ),
        ..._choices(draft.attempts, (v) => draft.attempts = v, [
          (Attempts.first, Icons.wb_sunny_outlined, 'É a primeira vez', null),
          (Attempts.returning, Icons.route_outlined, 'Já tentei antes', null),
          (
            Attempts.restarting,
            Icons.refresh_rounded,
            'Estou retomando depois de uma pausa',
            null,
          ),
        ]),
      ],
      IntroStep.plan => [
        _Heading(s.summaryTitle, _reason),
        PlanPreview(draft: draft),
        const SizedBox(height: 18),
        if (reduce) ...[
          if (draft.baseline > 1) Text(s.targetHint),
          const SizedBox(height: AppSpacing.lg),
          _OnboardingField(
            label: s.dailyTarget,
            child: TextFormField(
              key: const Key('reduceTarget'),
              controller: _target,
              decoration: InputDecoration(
                prefixIcon: Icon(Icons.track_changes_rounded),
              ),
              keyboardType: TextInputType.number,
              validator: (_) => draft.validTarget ? null : s.invalidTarget,
            ),
          ),
        ],

        if (!reduce)
          Text(s.summaryPuffs(draft.baseline), style: text.titleMedium),
        if ((draft.spendCents ?? 0) > 0) ...[
          const SizedBox(height: 14),
          Text(
            'Seu gasto atual estimado em 30 dias é de $amount.',
            style: text.bodyLarge,
          ),
        ],
      ],
      IntroStep.tools => [
        _Heading('Uma pausa quando precisar', _advice),
        ToolsPreview(difficulty: draft.difficulty),
      ],
      IntroStep.rewards => [
        const _Heading(
          'Seu pinguim, seu estilo',
          'Toque nas peças para combinar acessórios.',
        ),
        const RewardPreview(),
      ],
      IntroStep.community => [
        _Heading('Sua jornada começa aqui', switch (draft.attempts) {
          Attempts.first => 'Comece com um registro na tela Hoje. Uma estimativa basta para dar o primeiro passo.',
          Attempts.returning => 'Leve com você o que funcionou antes. Nos dias difíceis, a pausa fica a um toque.',
          Attempts.restarting => 'Recomeçar também faz parte. Seus registros contam a história inteira.',
          null => 'Na tela Hoje, você acompanha seu progresso e encontra apoio quando a vontade aparece.',
        }),
        _NextSteps(
          goal: reduce
              ? s.summaryTarget(draft.limit)
              : 'Parar de usar vape a partir de hoje',
          support: draft.difficulty == Difficulty.stress
              ? 'Experimentar a pausa guiada'
              : 'Experimentar o puzzle Caminhos',
        ),
        const SizedBox(height: 24),
        Row(
          children: [
            Icon(Icons.groups_outlined, color: colors.primary, size: 28),
            const SizedBox(width: 10),
            Expanded(
              child: Text('Comunidade opcional', style: text.titleLarge),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          'A partir dos 18 anos, você pode entrar no ranking semanal com seu pinguim e um nome neutro. Só você vê seus registros de consumo.',
          style: text.bodyLarge,
        ),
        const SizedBox(height: 18),
        Text(
          ref.watch(hasAppAccessProvider)
              ? 'Ao concluir, você vai para a tela Hoje.'
              : 'Veja os preços e as condições antes de decidir. Salvar a meta não gera cobrança.',
          style: text.bodyMedium,
        ),
      ],
    };
  }

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    if (!_ready) {
      return Scaffold(
        body: Center(
          child: _failed
              ? TextButton(
                  onPressed: () {
                    setState(() => _failed = false);
                    _load();
                  },
                  child: Text(s.activityRetry),
                )
              : const CircularProgressIndicator(),
        ),
      );
    }
    final step = draft.step;
    final first = step == IntroStep.welcome;
    final last = step == IntroStep.community;
    final optional = switch (step) {
      IntroStep.motivation => draft.motivation == null,
      IntroStep.difficulty => draft.difficulty == null,
      IntroStep.attempts => draft.attempts == null,
      _ => false,
    };
    final reduced = MediaQuery.disableAnimationsOf(context);
    final colors = Theme.of(context).colorScheme;
    final duration = reduced
        ? Duration.zero
        : const Duration(milliseconds: 290);
    return PopScope(
      canPop: first,
      onPopInvokedWithResult: (popped, _) {
        if (!popped && !first && !_saving) _move(-1);
      },
      child: Scaffold(
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(14, 6, 22, 4),
                    child: Row(
                      children: [
                        if (!first)
                          IconButton(
                            tooltip: s.backButton,
                            onPressed: _saving ? null : () => _move(-1),
                            icon: const Icon(Icons.arrow_back_rounded),
                          )
                        else
                          const SizedBox(width: 10, height: 48),
                        if (MediaQuery.textScalerOf(context).scale(20) <= 26 &&
                            MediaQuery.sizeOf(context).width >= 340) ...[
                          Text(
                            s.appName,
                            style: Theme.of(context).textTheme.titleLarge
                                ?.copyWith(letterSpacing: -.8),
                          ),
                          const SizedBox(width: 18),
                        ],
                        Expanded(
                          child: TweenAnimationBuilder<double>(
                            duration: duration,
                            tween: Tween(
                              end: (step.index + 1) / IntroStep.values.length,
                            ),
                            builder: (_, v, _) => LinearProgressIndicator(
                              value: v,
                              minHeight: 5,
                              color: colors.primary,
                              backgroundColor: colors.outlineVariant,
                              borderRadius: BorderRadius.circular(9),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          '${step.index + 1}/${IntroStep.values.length}',
                          style: Theme.of(context).textTheme.labelLarge,
                          semanticsLabel:
                              'Etapa ${step.index + 1} de ${IntroStep.values.length}',
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: SingleChildScrollView(
                      key: ValueKey(step),
                      keyboardDismissBehavior:
                          ScrollViewKeyboardDismissBehavior.onDrag,
                      padding: EdgeInsets.fromLTRB(24, first ? 12 : 24, 24, 24),
                      child: TweenAnimationBuilder<double>(
                        tween: Tween(begin: 0, end: 1),
                        duration: duration,
                        curve: Curves.easeOutCubic,
                        builder: (_, t, child) => Transform.translate(
                          offset: Offset(0, 14 * (1 - t)),
                          child: child,
                        ),
                        child: Form(
                          key: _form,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: _content(s),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 6, 24, 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (_saveError)
                          Text(
                            'Não foi possível guardar esta etapa no aparelho.',
                            style: TextStyle(color: colors.error),
                          ),
                        if (last)
                          AsyncActionButton(
                            key: const Key('finishOnboarding'),
                            label: ref.watch(hasAppAccessProvider)
                                ? s.startJourney
                                : 'Salvar e ver planos',
                            action: _finish,
                          )
                        else
                          FilledButton(
                            key: const Key('onboardingNext'),
                            onPressed:
                                step == IntroStep.goal && draft.goal == null
                                ? null
                                : () => _move(1),
                            child: Text(
                              first
                                  ? s.startButton
                                  : optional
                                  ? 'Pular pergunta'
                                  : s.continueButton,
                            ),
                          ),
                        if (first) const JourneySyncTile(restore: true),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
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

class _Emblem extends StatelessWidget {
  const _Emblem(this.icon);
  final IconData icon;
  @override
  Widget build(BuildContext context) {
    if (MediaQuery.sizeOf(context).height < 670 ||
        MediaQuery.viewInsetsOf(context).bottom > 0) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Container(
          width: 72,
          height: 72,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xff407b6e), AppColors.hero],
            ),
            borderRadius: BorderRadius.circular(25),
          ),
          child: Icon(icon, color: AppColors.lime, size: 36),
        ),
      ),
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading(this.title, this.subtitle);
  final String title, subtitle;
  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            header: true,
            child: Text(title, style: text.headlineMedium),
          ),
          const SizedBox(height: 10),
          Text(subtitle, style: text.bodyLarge),
        ],
      ),
    );
  }
}

class _Choice extends StatelessWidget {
  const _Choice({
    required this.icon,
    required this.title,
    required this.description,
    required this.selected,
    required this.onTap,
  });
  final IconData icon;
  final String title;
  final String? description;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context), c = theme.colorScheme;
    return Semantics(
      selected: selected,
      button: true,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(22),
          child: AnimatedContainer(
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : const Duration(milliseconds: 190),
            padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 16),
            decoration: BoxDecoration(
              color: selected ? c.primaryContainer : c.surface,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(
                color: selected ? c.primary : c.outlineVariant,
                width: 1.4,
              ),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 21,
                  backgroundColor: selected ? c.primary : c.primaryContainer,
                  child: Icon(
                    icon,
                    size: 22,
                    color: selected ? c.onPrimary : c.onPrimaryContainer,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (description != null) ...[
                        const SizedBox(height: 4),
                        Text(description!),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Icon(
                  selected
                      ? Icons.check_circle_rounded
                      : Icons.radio_button_unchecked_rounded,
                  color: selected ? c.primary : c.outline,
                  size: 21,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NextSteps extends StatelessWidget {
  const _NextSteps({required this.goal, required this.support});
  final String goal, support;
  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      color: AppColors.hero,
      borderRadius: BorderRadius.circular(26),
    ),
    padding: const EdgeInsets.all(20),
    child: Column(
      children: [
        for (final (icon, label) in [
          (Icons.flag_outlined, goal),
          (Icons.air_rounded, support),
          (Icons.monetization_on_outlined, 'Ganhar moedas com missões diárias'),
        ])
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Row(
              children: [
                Icon(icon, color: AppColors.lime),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    label,
                    style: Theme.of(context).textTheme.titleMedium
                        ?.copyWith(color: AppColors.onHero),
                  ),
                ),
              ],
            ),
          ),
      ],
    ),
  );
}
