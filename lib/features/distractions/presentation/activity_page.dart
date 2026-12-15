import 'dart:async';

import 'package:flutter/material.dart';

import '../../../core/observability/product_events.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/generated/app_localizations.dart';
import '../../../shared/widgets/app_page.dart';
import '../../profile/presentation/reasons_sheet.dart';
import '../../profile/presentation/support_preferences_provider.dart';
import '../../../shared/widgets/mascot_view.dart';
import '../../craving/presentation/block_fit_puzzle.dart';
import '../../craving/presentation/memory_puzzle.dart';
import '../domain/activity_session.dart';
import 'activity_providers.dart';
import 'details_puzzle.dart';
import 'game_catalog.dart';
import 'paths_puzzle.dart';
import '../../context/presentation/quick_context_ui.dart';
import '../../context/presentation/context_providers.dart';
import '../../journey/presentation/journey_controller.dart';
import '../../gamification/presentation/recovery_rewards.dart';
import '../../gamification/presentation/gamification_providers.dart';

class ActivityPage extends ConsumerStatefulWidget {
  const ActivityPage({required this.game, super.key});
  final ActivityGame game;
  @override
  ConsumerState<ActivityPage> createState() => _ActivityPageState();
}

class _ActivityPageState extends ConsumerState<ActivityPage> {
  int? _level;
  String? _contextId;
  int _attempt = 0;
  late final RecoveryRewards _rewards;
  late CompletionReward _reward;
  bool _busy = false, _boundary = false, _checkIn = false, _skipped = false;
  String? _error;
  UrgeResult? _answer;
  String get _attemptId =>
      '${widget.game.name}-$_level-$_attempt-${identityHashCode(this)}';
  @override
  void initState() {
    super.initState();
    _rewards = ref.read(recoveryRewardsProvider);
    _reward = _rewards.puzzle(widget.game);
    productTelemetry.event(ProductEvent.cravingActivitySelected);
    Future.microtask(_load);
  }

  Future<void> _load() async {
    try {
      final session = await ref.read(activitySessionProvider.notifier).ensure();
      _contextId = session.id;
      await ref
          .read(contextRepositoryProvider)
          .activity(session.id, widget.game.name, ref.read(clockProvider)());
      final progress = await ref.read(activityProgressProvider.future);
      final level = progress[widget.game]!.current;
      await ref
          .read(activityProgressProvider.notifier)
          .visit(widget.game, level);
      if (mounted) {
        setState(() {
          _level = level;
          _error = null;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() => _error = AppLocalizations.of(context).activitySaveError);
      }
    }
  }

  Future<void> _finish({bool skipped = false}) async {
    if (_busy || _boundary || _level == null) return;
    setState(() {
      _busy = true;
      _error = null;
      _skipped = skipped;
    });
    try {
      await ref
          .read(activityProgressProvider.notifier)
          .advance(widget.game, _level!, completed: !skipped);
      if (!mounted) return;
      final check = ref
          .read(activitySessionProvider.notifier)
          .boundary(_attemptId);
      setState(() {
        _boundary = true;
        _checkIn = check;
      });
    } catch (_) {
      if (mounted) {
        setState(() => _error = AppLocalizations.of(context).activitySaveError);
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _next() {
    setState(() {
      _level = _level! + 1;
      _attempt++;
      _reward = _rewards.puzzle(widget.game);
      _boundary = false;
      _checkIn = false;
      _answer = null;
      _error = null;
    });
  }

  Future<void> _respond(UrgeResult answer) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final ok = await ref
          .read(activitySessionProvider.notifier)
          .answer(answer);
      if (!mounted) return;
      if (!ok) {
        setState(() => _error = AppLocalizations.of(context).activitySaveError);
        return;
      }
      if (answer == UrgeResult.passed) {
        context.go('/hoje');
      } else {
        setState(() => _answer = answer);
      }
    } catch (_) {
      if (mounted) {
        setState(() => _error = AppLocalizations.of(context).activitySaveError);
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  // Only puzzle callbacks signal a solution. Skip and persistence retries
  // also call _finish, but must never create reward requests.
  VoidCallback get _onSolved {
    final reward = _reward;
    return () {
      if (!mounted || !identical(reward, _reward) || _busy || _boundary) return;
      unawaited(reward());
      unawaited(_finish());
    };
  }

  Widget _game() => switch (widget.game) {
    ActivityGame.paths => PathsPuzzle(
      key: ValueKey(_attemptId),
      level: _level!,
      onSolved: _onSolved,
    ),
    ActivityGame.shapes => BlockFitPuzzle(
      key: ValueKey(_attemptId),
      levelIndex: _level!,
      onSolved: _onSolved,
    ),
    ActivityGame.garden => MemoryPuzzle(
      key: ValueKey(_attemptId),
      levelIndex: _level!,
      onSolved: _onSolved,
    ),
    ActivityGame.details => DetailsPuzzle(
      key: ValueKey(_attemptId),
      level: _level!,
      onSolved: _onSolved,
    ),
  };
  Future<void> _levels() async {
    final progress = ref
        .read(activityProgressProvider)
        .requireValue[widget.game]!;
    final level = await showModalBottomSheet<int>(
      context: context,
      useSafeArea: true,
      builder: (context) => Padding(
        padding: const EdgeInsets.all(24),
        child: GridView.builder(
          shrinkWrap: true,
          itemCount: progress.unlocked + 1,
          gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
            maxCrossAxisExtent: 124,
            mainAxisExtent: 62,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
          ),
          itemBuilder: (context, index) {
            final i = progress.unlocked - index;
            return OutlinedButton(
              style: OutlinedButton.styleFrom(padding: const EdgeInsets.all(6)),
              onPressed: () => Navigator.pop(context, i),
              child: FittedBox(
                child: Text(
                  '${progress.completed.contains(i) ? '✓ ' : ''}${i + 1}',
                ),
              ),
            );
          },
        ),
      ),
    );
    if (level == null || !mounted) return;
    try {
      await ref
          .read(activityProgressProvider.notifier)
          .visit(widget.game, level);
      if (mounted) {
        setState(() {
          _level = level;
          _error = null;
          _attempt++;
          _reward = _rewards.puzzle(widget.game);
          _boundary = false;
          _checkIn = false;
          _answer = null;
        });
      }
    } catch (_) {
      if (mounted) {
        // A failed level selection is not a failed completion.
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context).activitySaveError),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context), theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(gameTitle(s, widget.game)),
        leading: IconButton(
          tooltip: s.backToSupport,
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.go('/vontade'),
        ),
        actions: [
          if (_level != null && !_busy && !_checkIn)
            TextButton(onPressed: _levels, child: Text(s.activityLevels)),
        ],
      ),
      body: AppPage(
        children: [
          if (_level == null) ...[
            if (_error == null)
              const Center(child: CircularProgressIndicator())
            else
              TextButton(onPressed: _load, child: Text(s.activityRetry)),
          ] else ...[
            Text(
              s.activityPhase(_level! + 1),
              style: theme.textTheme.labelLarge,
            ),
            const SizedBox(height: 8),
            if (!_boundary) ...[
              Text(
                gameDescription(s, widget.game),
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: 24),
              AbsorbPointer(absorbing: _busy || _error != null, child: _game()),
              const SizedBox(height: 16),
              TextButton(
                key: const Key('gameSkip'),
                onPressed: _busy || _error != null
                    ? null
                    : () => _finish(skipped: true),
                child: Text(s.activitySkip),
              ),
              TextButton(
                onPressed: () {
                  ref.read(activitySessionProvider.notifier).abandon();
                  context.go('/hoje');
                },
                child: Text(s.leavePause),
              ),
            ] else ...[
              if (!_skipped)
                Center(
                  child: MascotView(
                    equipment: ref.watch(equippedItemsProvider) ?? const {},
                    size: 120,
                    state: MascotVisualState.positive,
                    soundEnabled:
                        ref
                            .watch(supportPreferencesProvider)
                            .value
                            ?.soundEnabled ??
                        false,
                  ),
                )
              else
                Icon(
                  Icons.arrow_forward_rounded,
                  size: 56,
                  color: theme.colorScheme.primary,
                ),
              const SizedBox(height: 16),
              Text(
                _skipped ? s.activitySkipped : s.activityComplete,
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineSmall,
              ),
              const SizedBox(height: 24),
              if (!_checkIn) ...[
                FilledButton(
                  key: const Key('nextLevel'),
                  onPressed: _next,
                  child: Text(s.activityNext),
                ),
                TextButton(
                  onPressed: () => setState(() => _checkIn = true),
                  child: Text(s.activityFinishSession),
                ),
              ] else if (_answer == null) ...[
                FilledButton(
                  key: const Key('nextLevel'),
                  onPressed: _busy
                      ? null
                      : () {
                          ref.read(activitySessionProvider.notifier).extend();
                          _next();
                        },
                  child: Text(s.activityNext),
                ),
                AfterIntensityCheckIn(
                  id: _contextId!,
                  activity: widget.game.name,
                  onAnswer: _respond,
                ),
              ] else ...[
                if (_answer == UrgeResult.reduced)
                  FilledButton(
                    onPressed: () {
                      ref
                          .read(activitySessionProvider.notifier)
                          .extend(onePhase: true);
                      _next();
                    },
                    child: Text(s.activityOneMore),
                  ),
                OutlinedButton(
                  key: const Key('backToSupport'),
                  onPressed: () {
                    ref.read(activitySessionProvider.notifier).extend();
                    context.go('/vontade');
                  },
                  child: Text(s.activityOtherGame),
                ),
                TextButton(
                  onPressed: () => context.go('/vontade/respirar'),
                  child: Text(s.breathingOption),
                ),
                TextButton(
                  key: const Key('blockReasons'),
                  onPressed: () => showReasons(context),
                  child: Text(s.myReasons),
                ),
                TextButton(
                  onPressed: () {
                    ref.read(activitySessionProvider.notifier).abandon();
                    context.go('/hoje');
                  },
                  child: Text(s.leavePause),
                ),
              ],
            ],
          ],
          if (_busy) const Center(child: CircularProgressIndicator()),
          if (_error != null) ...[
            Semantics(liveRegion: true, child: Text(_error!)),
            if (_level != null && !_boundary)
              TextButton(
                onPressed: _busy ? null : () => _finish(skipped: _skipped),
                child: Text(s.activityRetry),
              ),
          ],
        ],
      ),
    );
  }
}
