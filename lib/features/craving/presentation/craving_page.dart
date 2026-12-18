import '../../../core/l10n/localized_context.dart';

import 'dart:async';

import 'package:flutter/material.dart';

import '../../../core/observability/product_events.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/generated/app_localizations.dart';
import '../../../shared/widgets/app_page.dart';
import '../../profile/presentation/reasons_sheet.dart';
import '../../context/presentation/quick_context_ui.dart';
import '../../context/presentation/context_providers.dart';
import '../../../shared/widgets/journey_visuals.dart';
import '../../journey/presentation/journey_controller.dart';
import '../../gamification/presentation/recovery_rewards.dart';
import 'memory_puzzle.dart';
import 'block_fit_puzzle.dart';
import 'pause_dial.dart';
import 'support_activity.dart';
import '../../distractions/domain/activity_session.dart';
import '../../distractions/presentation/activity_providers.dart';

class CravingPage extends ConsumerStatefulWidget {
  const CravingPage({required this.activity, super.key});
  final SupportActivity activity;
  @override
  ConsumerState<CravingPage> createState() => _CravingPageState();
}

class _CravingPageState extends ConsumerState<CravingPage>
    with WidgetsBindingObserver {
  late final DateTime _startedAt;
  late final RecoveryRewards _rewards;
  late CompletionReward _reward;
  String? _contextId;
  Timer? _timer;
  int _elapsed = 0;
  bool _solved = false;
  bool _showAlternatives = false;
  int _levelIndex = 0;

  bool get _ready => widget.activity.ready(_elapsed, puzzleSolved: _solved);

  @override
  void initState() {
    super.initState();
    productTelemetry.event(ProductEvent.cravingActivitySelected);
    _startedAt = ref.read(clockProvider)();
    _rewards = ref.read(recoveryRewardsProvider);
    _reward = switch (widget.activity) {
      SupportActivity.breathing => _rewards.pause(),
      SupportActivity.puzzle => _rewards.puzzle(ActivityGame.garden),
      SupportActivity.fitting => _rewards.puzzle(ActivityGame.shapes),
    };
    Future.microtask(_prepareContext);
    WidgetsBinding.instance.addObserver(this);
    if (widget.activity != SupportActivity.fitting) {
      _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
    }
  }

  Future<void> _prepareContext() async {
    try {
      final session = await ref.read(activitySessionProvider.notifier).ensure();
      await ref
          .read(contextRepositoryProvider)
          .activity(session.id, widget.activity.name, _startedAt);
      if (mounted) setState(() => _contextId = session.id);
    } catch (_) {
      /* Retry remains available without losing the activity. */
    }
  }

  void _tick() {
    if (!mounted) return;
    final elapsed = widget.activity.elapsed(
      _startedAt,
      ref.read(clockProvider)(),
    );
    if (elapsed != _elapsed) setState(() => _elapsed = elapsed);
    if (_ready) {
      _timer?.cancel();
      if (widget.activity == SupportActivity.breathing) unawaited(_reward());
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _tick();
  }

  @override
  void dispose() {
    _timer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    final breathing = widget.activity == SupportActivity.breathing;
    final puzzle = widget.activity == SupportActivity.puzzle;
    final inhale = _elapsed % 10 < 4;
    final remaining = widget.activity.seconds - _elapsed;
    final title = breathing
        ? s.cravingHeading
        : puzzle
        ? s.memoryTitle
        : s.blockOption;
    return Scaffold(
      appBar: AppBar(title: Text(s.appName)),
      body: AppPage(
        children: [
          PageHeading(title: title),
          Text(
            breathing
                ? s.cravingBody
                : puzzle
                ? s.memoryInstruction
                : s.blockHint,
          ),
          SizedBox(height: !breathing && !puzzle ? 16 : 28),
          if (!breathing) ...[
            if (puzzle)
              MemoryPuzzle(
                enabled: !_ready,
                onSolved: () {
                  setState(() => _solved = true);
                  _timer?.cancel();
                  unawaited(_reward());
                },
              ),
            if (!puzzle && !_ready)
              BlockFitPuzzle(
                key: ValueKey(_levelIndex),
                levelIndex: _levelIndex,
                onSolved: () {
                  setState(() => _solved = true);
                  unawaited(_reward());
                },
              ),
            const SizedBox(height: 16),
            if (puzzle && !_ready)
              Text(s.secondsRemaining(remaining), textAlign: TextAlign.center),
          ] else ...[
            PauseDial(
              remaining: remaining,
              progress: _elapsed / widget.activity.seconds,
              label: s.secondsRemaining(remaining),
              breathing: breathing && !_ready,
              inhale: inhale,
            ),
            const SizedBox(height: 20),
            if (breathing && !_ready) ...[
              Text(
                inhale ? s.breatheIn : s.breatheOut,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 12),
              Text(
                s.breatheOwnPace,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ],
          const SizedBox(height: 24),
          AnimatedSize(
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : const Duration(milliseconds: 220),
            child: _ready
                ? Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: Semantics(
                      liveRegion: true,
                      child: Text(
                        puzzle
                            ? (_solved ? s.memoryFinished : s.memoryTimeUp)
                            : breathing
                            ? context.l10n.breakComplete
                            : s.blockEnd,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                    ),
                  )
                : const SizedBox.shrink(),
          ),
          if (_ready && !_showAlternatives && _contextId != null)
            AfterIntensityCheckIn(
              id: _contextId!,
              activity: widget.activity.name,
              onAnswer: (answer) async {
                final ok = await ref
                    .read(activitySessionProvider.notifier)
                    .answer(answer);
                if (!ok) throw StateError('Not saved');
                if (!context.mounted) return;
                ref.read(activitySessionProvider.notifier).abandon();
                if (answer == UrgeResult.passed) {
                  ScaffoldMessenger.of(context)
                      .showSnackBar(SnackBar(content: Text(s.cravingFeedback)));
                }
                context.go('/hoje');
              },
            ),
          if (_ready && _contextId == null)
            TextButton(
              onPressed: _prepareContext,
              child: Text(context.l10n.trySavingTheBreakAgain),
            ),
          if (_ready && !breathing && !puzzle && !_showAlternatives)
            TextButton(
              key: const Key('urgeNotYet'),
              onPressed: () => setState(() => _showAlternatives = true),
              child: Text(s.urgeNotYet),
            ),
          if (breathing || puzzle || !_ready || _showAlternatives)
            TextButton(
              key: const Key('backToSupport'),
              onPressed: () => context.go('/vontade'),
              child: Text(_ready ? s.chooseAnother : s.backToSupport),
            ),
          if (_showAlternatives) ...[
            TextButton(
              key: const Key('replayBlock'),
              onPressed: () => setState(() {
                _levelIndex++;
                _reward = _rewards.puzzle(ActivityGame.shapes);
                _solved = false;
                _showAlternatives = false;
                ref.read(activitySessionProvider.notifier).abandon();
                _contextId = null;
                _prepareContext();
              }),
              child: Text(s.blockRetry),
            ),
            TextButton(
              key: const Key('blockBreathing'),
              onPressed: () => context.pushReplacement('/vontade/respirar'),
              child: Text(s.breathingOption),
            ),
            TextButton(
              key: const Key('blockReasons'),
              onPressed: () => showReasons(context),
              child: Text(s.myReasons),
            ),
          ],
          TextButton(
            onPressed: () {
              ref.read(activitySessionProvider.notifier).abandon();
              context.go('/hoje');
            },
            child: Text(s.leavePause),
          ),
        ],
      ),
    );
  }
}
