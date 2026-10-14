import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Short idle gestures separated by stillness; no continuously scheduled frames.
class MascotMotion extends StatefulWidget {
  const MascotMotion({required this.child, required this.positive, super.key});
  final Widget child;
  final bool positive;
  @override
  State<MascotMotion> createState() => _MascotMotionState();
}

class _MascotMotionState extends State<MascotMotion>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late final _motion = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2400),
  );
  Timer? _idle;
  bool _resumed = true, _enabled = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _resumed =
        WidgetsBinding.instance.lifecycleState == null ||
        WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(MascotMotion oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.positive && !oldWidget.positive && _enabled) {
      _motion.forward(from: 0);
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _resumed = state == AppLifecycleState.resumed;
    _sync();
  }

  void _sync() {
    final enabled =
        _resumed &&
        !MediaQuery.disableAnimationsOf(context) &&
        TickerMode.valuesOf(context).enabled;
    if (enabled == _enabled) return;
    _enabled = enabled;
    _idle?.cancel();
    _motion.stop();
    if (!enabled) {
      _motion.value = 0;
      return;
    }
    _idle = Timer.periodic(const Duration(seconds: 6), (_) {
      if (mounted && _enabled) _motion.forward(from: 0);
    });
    if (widget.positive) _motion.forward(from: 0);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _idle?.cancel();
    _motion.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _motion,
    child: widget.child,
    builder: (_, child) {
      final wave = math.sin(_motion.value * math.pi);
      return Transform.translate(
        key: const Key('mascot-motion'),
        offset: Offset(0, -3 * wave),
        child: Transform.rotate(
          angle: .025 * math.sin(_motion.value * math.pi * 2),
          child: Transform.scale(
            scale: 1 + wave * (widget.positive ? .035 : .012),
            child: child,
          ),
        ),
      );
    },
  );
}
