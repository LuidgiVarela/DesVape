import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n/generated/app_localizations.dart';
import '../../features/journey/domain/models.dart';
import '../../features/journey/presentation/journey_controller.dart';

/// Refreshes clock-derived UI, including midnight, and when the app resumes.
class JourneyView extends ConsumerStatefulWidget {
  const JourneyView({required this.builder, super.key});
  final Widget Function(BuildContext, JourneySnapshot, DateTime) builder;
  @override
  ConsumerState<JourneyView> createState() => _JourneyViewState();
}

class _JourneyViewState extends ConsumerState<JourneyView>
    with WidgetsBindingObserver {
  Timer? _timer;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) setState(() {});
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
        data: (data) =>
            widget.builder(context, data, ref.read(clockProvider)()),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => Center(
          child: TextButton(
            onPressed: () => ref.invalidate(journeyProvider),
            child: Text(AppLocalizations.of(context).loadRetry),
          ),
        ),
      );
}
