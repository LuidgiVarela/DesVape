import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/database/app_database.dart';
import '../../../core/design/app_tokens.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/observability/product_events.dart';
import '../../../shared/widgets/app_sheet.dart';
import '../../../shared/widgets/async_action_button.dart';
import '../../account/presentation/account_controller.dart';
import '../../account/presentation/auth_feedback.dart';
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

  Future<bool> _signOut(AppLocalizations s) async {
    final confirmed = await showAppSheet(
      context,
      title: s.signOut,
      body: s.logoutHint,
      closeLabel: s.cancelButton,
      confirmLabel: s.signOut,
    );
    if (confirmed != true || !mounted) return false;
    try {
      await ref.read(accountProvider.notifier).signOut();
      return true;
    } catch (error) {
      if (mounted) {
        await showAppSheet(
          context,
          title: s.signOut,
          body: authFeedback(error, s),
          closeLabel: s.backButton,
        );
      }
      return false;
    }
  }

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

  void _tryAccessory(IntroCosmetic item) {
    _change(() {
      if (draft.accessories[item.slot] == item) {
        draft.accessories.remove(item.slot);
      } else {
        draft.accessories[item.slot] = item;
      }
    });
  }

  String get _motivationAction => switch (draft.motivation) {
    Motivation.freedom => 'Registre quando usar o vape para perceber em quais momentos ele entra na rotina.',
    Motivation.money =>
      (draft.spendCents ?? 0) > 0
          ? 'Acompanhe a estimativa de gastos na aba Progresso.'
          : 'Use seus registros para perceber como o consumo muda ao longo do tempo.',
    Motivation.people =>
      'Passe a pausa fazendo algo com alguém que você quer ter por perto.',
    Motivation.wellbeing =>
      'Separe uma pausa do dia para observar como você se sente.',
    null =>
      'Use seus registros para acompanhar pequenas mudanças ao longo dos dias.',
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
        _Heading(
          s.goalQuestion,
          'Vamos ajustar o acompanhamento ao que você quer fazer agora.',
          withCompanion: true,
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
      IntroStep.rewards => [
        const _Heading(
          'Um pinguim pra chamar de seu',
          'Experimente os acessórios do seu companheiro de jornada.',
        ),
        RewardPreview(draft: draft, onTryAccessory: _tryAccessory),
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
          'Escolha o motivo que você quer levar para o seu plano.',
          withCompanion: true,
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
          'Resposta opcional, guardada neste aparelho até você concluir.',
          style: text.bodySmall?.copyWith(color: colors.onSurfaceVariant),
        ),
      ],
      IntroStep.tools => [
        const _Heading(
          'O que ajuda na hora da vontade?',
          'Experimente as duas opções e deixe aberta a que quer tentar primeiro.',
          withCompanion: true,
        ),
        ToolsPreview(
          tool: draft.preferredTool,
          onChanged: (tool) => _change(() => draft.tool = tool),
        ),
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
      IntroStep.summary => [
        _Heading(
          reduce ? 'Seu plano para reduzir' : 'Seu plano para deixar o vape',
          _motivationAction,
        ),
        CompanionLandscape(compact: true, equipment: draft.equipment),
        const SizedBox(height: 16),
        _NextSteps(
          goal: reduce
              ? '${draft.limit} puffs por dia'
              : 'Contador a partir de hoje',
          tracking: reduce
              ? 'Registre em Hoje e acompanhe o consumo em relação à sua meta.'
              : 'Acompanhe seu tempo sem vape e seus registros na aba Progresso.',
          tool: draft.preferredTool,
        ),
        const SizedBox(height: 16),
        const _BenefitRow(
          icon: Icons.groups_outlined,
          title: 'Comunidade opcional',
          detail: 'Ranking de XP para maiores de 18 anos. Você escolhe participar e pode usar um nome neutro. Seus registros ficam privados.',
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
    final account = ref.watch(accountProvider);
    final last = step == IntroStep.summary;
    final optional = step == IntroStep.motivation && draft.motivation == null;
    final hasAccess = last && ref.watch(hasAppAccessProvider);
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
                            children: [
                              ..._content(s),
                              if (first && (account.signedIn || account.guest))
                                AsyncActionButton(
                                  key: const Key('onboardingSignOut'),
                                  label: s.signOut,
                                  secondary: true,
                                  action: () => _signOut(s),
                                ),
                            ],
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
                        if (last && !hasAccess)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Text(
                              'Confira os valores e as condições antes de decidir. Salvar o plano não gera cobrança.',
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(color: colors.onSurfaceVariant),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        if (last)
                          AsyncActionButton(
                            key: const Key('finishOnboarding'),
                            label: hasAccess
                                ? s.startJourney
                                : 'Salvar meu plano e ver assinatura',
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
  const _Heading(this.title, this.subtitle, {this.withCompanion = false});
  final String title, subtitle;
  final bool withCompanion;
  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(title, style: text.headlineMedium),
                ),
              ),
              if (withCompanion) ...[
                const SizedBox(width: 10),
                Image.asset(
                  'assets/mascot3d/companion-still.png',
                  width: 58,
                  height: 58,
                  excludeFromSemantics: true,
                ),
              ],
            ],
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
  const _NextSteps({
    required this.goal,
    required this.tracking,
    required this.tool,
  });

  final String goal, tracking;
  final IntroTool tool;

  @override
  Widget build(BuildContext context) {
    final breathing = tool == IntroTool.breathing;
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          _BenefitRow(
            icon: Icons.track_changes_rounded,
            title: goal,
            detail: tracking,
          ),
          const Divider(height: 22),
          _BenefitRow(
            icon: breathing ? Icons.air_rounded : Icons.extension_outlined,
            title: breathing
                ? 'Respiração para a primeira pausa'
                : 'Caminhos para a primeira pausa',
            detail: breathing
                ? 'Abra a pausa guiada em Hoje. Se preferir mudar de foco, os puzzles ficam no mesmo lugar.'
                : 'Abra Caminhos em Hoje. Você pode jogar novos desafios quando quiser.',
          ),
          const Divider(height: 22),
          const _BenefitRow(
            icon: Icons.monetization_on_outlined,
            title: 'Missões que viram acessórios',
            detail: 'Ganhe moedas com puzzles e pausas. Escolha novas peças para o seu pinguim.',
          ),
        ],
      ),
    );
  }
}

class _BenefitRow extends StatelessWidget {
  const _BenefitRow({
    required this.icon,
    required this.title,
    required this.detail,
  });

  final IconData icon;
  final String title, detail;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: colors.primaryContainer,
            borderRadius: BorderRadius.circular(13),
          ),
          child: Icon(icon, color: colors.onPrimaryContainer, size: 20),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: theme.textTheme.titleMedium),
              const SizedBox(height: 3),
              Text(detail, style: theme.textTheme.bodyMedium),
            ],
          ),
        ),
      ],
    );
  }
}
