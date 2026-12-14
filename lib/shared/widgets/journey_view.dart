import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n/generated/app_localizations.dart';
import '../../features/journey/domain/models.dart';
import '../../features/journey/presentation/journey_controller.dart';
import '../../features/mascot/domain/mascot_state.dart';

/// Refreshes clock-derived UI, including midnight, and when the app resumes.
class JourneyView extends ConsumerStatefulWidget {
  const JourneyView({required this.builder, this.liveClock = true, super.key});
  final bool liveClock;
  final Widget Function(BuildContext, JourneySnapshot, DateTime) builder;
  @override
  ConsumerState<JourneyView> createState() => _JourneyViewState();
}

class _JourneyViewState extends ConsumerState<JourneyView>
    with WidgetsBindingObserver {
  Timer? _timer;
  bool _visible = false;
  bool _resumed = true;
  DateTime? _displayed, _nextMoodChange;
  bool _usesSeconds = false;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    final state = WidgetsBinding.instance.lifecycleState;
    _resumed = state == null || state == AppLifecycleState.resumed;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _visible = TickerMode.valuesOf(context).enabled;
    _updateClock();
  }

  @override
  void didUpdateWidget(JourneyView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.liveClock != oldWidget.liveClock) _updateClock();
  }

  void _updateClock() {
    if (!_visible || !_resumed || !widget.liveClock) {
      _timer?.cancel();
      _timer = null;
      return;
    }
    _timer ??= Timer.periodic(const Duration(seconds: 1), (_) {
      final previous = _displayed;
      if (previous == null) return;
      final now = ref.read(clockProvider)();
      // Quit savings use seconds. Reduction needs minute changes and the
      // precise start and end of the mascot's response to the last tap.
      if (_usesSeconds ||
          now.isBefore(previous) ||
          now.millisecondsSinceEpoch ~/ 60000 !=
              previous.millisecondsSinceEpoch ~/ 60000 ||
          (_nextMoodChange != null && !now.isBefore(_nextMoodChange!))) {
        setState(() {});
      }
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _resumed = state == AppLifecycleState.resumed;
    _updateClock();
    if (_visible && _resumed && widget.liveClock) setState(() {});
  }

  @override
  void dispose() {
    _timer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ref
      .watch(journeyProvider)
      .when(
        skipLoadingOnReload: false,
        skipLoadingOnRefresh: false,
        data: (data) {
          final now = ref.read(clockProvider)();
          _displayed = now;
          _usesSeconds = data.profile?.goalType == GoalType.quit;
          _nextMoodChange = null;
          if (widget.liveClock && !_usesSeconds && _visible) {
            for (final day in data.days) {
              final at = day.lastPuffAt;
              if (at == null || day.puffCount == 0) continue;
              final change = at.isAfter(now)
                  ? at
                  : at.add(MascotState.recentPuffWindow);
              if (change.isAfter(now) &&
                  (_nextMoodChange == null ||
                      change.isBefore(_nextMoodChange!))) {
                _nextMoodChange = change;
              }
            }
          }
          return widget.builder(context, data, now);
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => Center(
          child: TextButton(
            onPressed: () => ref.invalidate(journeyProvider),
            child: Text(AppLocalizations.of(context).loadRetry),
          ),
        ),
      );
}
