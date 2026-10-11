import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/generated/app_localizations.dart';
import '../../../shared/widgets/app_page.dart';
import '../../../shared/widgets/async_action_button.dart';
import '../../../shared/widgets/journey_visuals.dart';
import '../../journey/presentation/journey_controller.dart';
import 'memory_puzzle.dart';
import 'block_fit_puzzle.dart';
import 'pause_dial.dart';
import 'support_activity.dart';

class CravingPage extends ConsumerStatefulWidget {
  const CravingPage({required this.activity, super.key});
  final SupportActivity activity;
  @override
  ConsumerState<CravingPage> createState() => _CravingPageState();
}

class _CravingPageState extends ConsumerState<CravingPage>
    with WidgetsBindingObserver {
  late final DateTime _startedAt;
  late final String _completionId;
  Timer? _timer;
  int _elapsed = 0;
  bool _solved = false;

  bool get _ready => widget.activity.ready(_elapsed, puzzleSolved: _solved);

  @override
  void initState() {
    super.initState();
    _startedAt = ref.read(clockProvider)();
    // Stable for retries in this visit; distinct even when two visits share a clock tick.
    _completionId =
        'pause-${_startedAt.microsecondsSinceEpoch}-${widget.activity.name}-${UniqueKey()}';
    WidgetsBinding.instance.addObserver(this);
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  void _tick() {
    if (!mounted) return;
    final elapsed = widget.activity.elapsed(
      _startedAt,
      ref.read(clockProvider)(),
    );
    if (elapsed != _elapsed) setState(() => _elapsed = elapsed);
    if (_ready) _timer?.cancel();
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
        : s.blockTitle;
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
          const SizedBox(height: 28),
          if (!breathing) ...[
            if (puzzle)
              MemoryPuzzle(
                enabled: !_ready,
                onSolved: () {
                  setState(() => _solved = true);
                  _timer?.cancel();
                },
              ),
            if (!puzzle)
              BlockFitPuzzle(
                enabled: !_ready,
                onSolved: () {
                  setState(() => _solved = true);
                  _timer?.cancel();
                },
              ),
            const SizedBox(height: 16),
            if (!_ready)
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
                            ? s.urgePassed
                            : s.blockEnd,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                    ),
                  )
                : const SizedBox.shrink(),
          ),
          AsyncActionButton(
            key: const Key('completeCraving'),
            label: s.cravingDone,
            enabled: _ready,
            action: () async {
              if (!_ready) return false;
              return ref
                  .read(journeyProvider.notifier)
                  .completeCraving(_completionId);
            },
            onSuccess: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  duration: const Duration(seconds: 7),
                  content: Row(
                    children: [
                      const Icon(
                        Icons.check_circle_outline_rounded,
                        color: Colors.white,
                        size: 24,
                      ),
                      const SizedBox(width: 10),
                      Expanded(child: Text(s.cravingFeedback)),
                    ],
                  ),
                ),
              );
              context.go('/hoje');
            },
          ),
          TextButton(
            key: const Key('backToSupport'),
            onPressed: () => context.go('/vontade'),
            child: Text(_ready ? s.chooseAnother : s.backToSupport),
          ),
          if (_ready && !breathing && !puzzle)
            TextButton(
              key: const Key('replayBlock'),
              onPressed: () => context.pushReplacement(
                '/vontade/encaixar?round=${DateTime.now().microsecondsSinceEpoch}',
              ),
              child: Text(s.blockRetry),
            ),
          TextButton(
            onPressed: () => context.go('/hoje'),
            child: Text(s.leavePause),
          ),
        ],
      ),
    );
  }
}
