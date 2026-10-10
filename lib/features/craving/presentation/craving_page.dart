import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/design/app_tokens.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../../../shared/widgets/app_page.dart';
import '../../../shared/widgets/async_action_button.dart';
import '../../journey/presentation/journey_controller.dart';

class CravingPage extends ConsumerStatefulWidget {
  const CravingPage({super.key});
  @override
  ConsumerState<CravingPage> createState() => _CravingPageState();
}

class _CravingPageState extends ConsumerState<CravingPage>
    with WidgetsBindingObserver {
  late final DateTime _startedAt;
  late final String _completionId;
  Timer? _timer;
  int _elapsed = 0;

  @override
  void initState() {
    super.initState();
    _startedAt = ref.read(clockProvider)();
    _completionId = 'pause-${_startedAt.microsecondsSinceEpoch}';
    WidgetsBinding.instance.addObserver(this);
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  void _tick() {
    if (!mounted) return;
    // Recompute from timestamps so backgrounding doesn't freeze the countdown.
    final elapsed = ref
        .read(clockProvider)()
        .difference(_startedAt)
        .inSeconds
        .clamp(0, 60);
    if (elapsed != _elapsed) setState(() => _elapsed = elapsed);
    if (elapsed == 60) _timer?.cancel();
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
    final inhale = _elapsed % 10 < 4;
    return Scaffold(
      appBar: AppBar(title: Text(s.appName)),
      body: AppPage(
        children: [
          Text(
            s.cravingHeading,
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: AppSpacing.md),
          Text(s.cravingBody),
          const SizedBox(height: AppSpacing.xl),
          Center(
            child: AnimatedContainer(
              duration: MediaQuery.disableAnimationsOf(context)
                  ? Duration.zero
                  : const Duration(milliseconds: 600),
              padding: EdgeInsets.all(inhale ? AppSpacing.xl : AppSpacing.lg),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Theme.of(context).colorScheme.primaryContainer,
              ),
              child: Icon(
                Icons.spa_outlined,
                size: 64,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            s.secondsRemaining(60 - _elapsed),
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            _elapsed == 60
                ? s.cravingReady
                : inhale
                ? s.breatheIn
                : s.breatheOut,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.md),
          LinearProgressIndicator(
            value: _elapsed / 60,
            semanticsLabel: s.secondsRemaining(60 - _elapsed),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(s.breatheOwnPace),
          const SizedBox(height: AppSpacing.xl),
          AsyncActionButton(
            key: const Key('completeCraving'),
            label: s.cravingDone,
            enabled: _elapsed == 60,
            action: () => ref
                .read(journeyProvider.notifier)
                .completeCraving(_completionId),
            onSuccess: () {
              ScaffoldMessenger.of(context)
                  .showSnackBar(SnackBar(content: Text(s.cravingFeedback)));
              context.go('/hoje');
            },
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
