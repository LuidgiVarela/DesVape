import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/l10n/localized_context.dart';

import 'package:flutter/material.dart';

import '../../../core/observability/product_events.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../distractions/domain/activity_session.dart';
import '../../distractions/presentation/activity_providers.dart';
import '../../profile/presentation/reasons_sheet.dart';
import '../../journey/presentation/journey_controller.dart';
import '../domain/quick_context.dart';
import 'context_providers.dart';

String intensityLabel(UrgeIntensity value, AppLocalizations s) =>
    [s.mild, s.moderate, s.strong][value.index];
String triggerLabel(PuffTrigger value, AppLocalizations s) => [
  s.boredom,
  s.anxiety,
  s.stress,
  s.afterEating,
  s.withFriends,
  s.alcohol,
  s.workOrStudy,
  s.habit,
  s.other,
][value.index];

Future<void> openCravingReasons(BuildContext context, WidgetRef ref) async {
  productTelemetry.event(ProductEvent.cravingActivitySelected);
  final session = await ref.read(activitySessionProvider.notifier).ensure();
  final repo = ref.read(contextRepositoryProvider);
  await repo.activity(session.id, 'reasons', ref.read(clockProvider)());
  if (!context.mounted) return;
  await showReasons(context);
  if (!context.mounted) return;
  await showModalBottomSheet<void>(
    context: context,
    useSafeArea: true,
    isScrollControlled: true,
    builder: (sheet) => SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: AfterIntensityCheckIn(
        id: session.id,
        activity: 'reasons',
        onAnswer: (answer) async {
          final ok = await ref
              .read(activitySessionProvider.notifier)
              .answer(answer);
          if (!ok) throw StateError('Not saved');
          if (!context.mounted) return;
          Navigator.pop(sheet);
          ref.read(activitySessionProvider.notifier).abandon();
          context.go('/hoje');
        },
      ),
    ),
  );
}

Future<void> askIntensityBefore(
  BuildContext context,
  WidgetRef ref,
  String id,
) async {
  final repo = ref.read(contextRepositoryProvider);
  if (await repo.find(id) != null || !context.mounted) return;
  final now = ref.read(clockProvider)();
  final result = await showModalBottomSheet<UrgeIntensity>(
    context: context,
    useSafeArea: true,
    isScrollControlled: true,
    builder: (sheet) => SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            context.l10n.activityCheckIn,
            style: Theme.of(sheet).textTheme.headlineSmall,
          ),
          const SizedBox(height: 20),
          for (final intensity in UrgeIntensity.values)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: OutlinedButton(
                key: Key('before-${intensity.name}'),
                onPressed: () => Navigator.pop(sheet, intensity),
                child: Padding(
                  padding: const EdgeInsets.all(10),
                  child: Text(intensityLabel(intensity, context.l10n)),
                ),
              ),
            ),
          TextButton(
            key: const Key('skipIntensityBefore'),
            onPressed: () => Navigator.pop(sheet),
            child: Text(context.l10n.skip),
          ),
        ],
      ),
    ),
  );
  if (!context.mounted ||
      !identical(repo, ref.read(contextRepositoryProvider))) {
    return;
  }
  await repo.start(id, now, result);
  ref.invalidate(contextDataProvider);
}

Future<void> askPuffTrigger(BuildContext context, WidgetRef ref) async {
  final repo = ref.read(contextRepositoryProvider);
  try {
    final id = await repo.latestPuffId();
    if (id == null ||
        !context.mounted ||
        !identical(repo, ref.read(contextRepositoryProvider))) {
      return;
    }
    await showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      useSafeArea: true,
      isScrollControlled: true,
      builder: (_) =>
          _TriggerSheet(save: (trigger) => repo.trigger(id, trigger)),
    );
    if (context.mounted) ref.invalidate(contextDataProvider);
  } catch (_) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.yourPuffWasLoggedCould)),
      );
    }
  }
}

class _TriggerSheet extends StatefulWidget {
  const _TriggerSheet({required this.save});
  final Future<void> Function(PuffTrigger?) save;
  @override
  State<_TriggerSheet> createState() => _TriggerSheetState();
}

class _TriggerSheetState extends State<_TriggerSheet> {
  bool _busy = false;
  String? _error;
  Future<void> _save(PuffTrigger trigger) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await widget.save(trigger);
      if (mounted) Navigator.pop(context);
    } catch (_) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = context.l10n.yourPuffIsSavedTry;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: const EdgeInsets.all(24),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          context.l10n.whatTriggeredItThisTime,
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 20),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final trigger in PuffTrigger.values)
              ActionChip(
                key: Key('trigger-${trigger.name}'),
                label: Text(triggerLabel(trigger, context.l10n)),
                onPressed: _busy ? null : () => _save(trigger),
              ),
          ],
        ),
        if (_busy) const LinearProgressIndicator(),
        if (_error != null) Text(_error!),
        TextButton(
          key: const Key('skipTrigger'),
          onPressed: _busy ? null : () => Navigator.pop(context),
          child: Text(context.l10n.skip),
        ),
      ],
    ),
  );
}

/// An intensity is not success. The optional checkbox explicitly confirms it.
class AfterIntensityCheckIn extends ConsumerStatefulWidget {
  const AfterIntensityCheckIn({
    required this.id,
    required this.activity,
    required this.onAnswer,
    super.key,
  });
  final String id, activity;
  final Future<void> Function(UrgeResult) onAnswer;
  @override
  ConsumerState<AfterIntensityCheckIn> createState() =>
      _AfterIntensityCheckInState();
}

class _AfterIntensityCheckInState extends ConsumerState<AfterIntensityCheckIn> {
  bool _handled = false, _busy = false;
  String? _error;
  Future<void> _finish(UrgeIntensity? intensity) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    final repo = ref.read(contextRepositoryProvider);
    try {
      final now = ref.read(clockProvider)();
      await repo.activity(widget.id, widget.activity, now);
      await repo.finish(widget.id, now, intensity);
      final record = await repo.find(widget.id);
      if (!mounted || !identical(repo, ref.read(contextRepositoryProvider))) {
        return;
      }
      ref.invalidate(contextDataProvider);
      if (record?.improved == true) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(context.l10n.yourCravingEased)));
      }
      await widget.onAnswer(
        _handled
            ? UrgeResult.passed
            : record?.improved == true
            ? UrgeResult.reduced
            : UrgeResult.strong,
      );
    } catch (_) {
      if (mounted) {
        setState(() => _error = context.l10n.couldNotSaveTryAgain);
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(
        context.l10n.howDoYouFeelNow,
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.titleLarge,
      ),
      const SizedBox(height: 12),
      CheckboxListTile(
        key: const Key('cravingPassed'),
        contentPadding: EdgeInsets.zero,
        value: _handled,
        onChanged: _busy ? null : (v) => setState(() => _handled = v ?? false),
        title: Text(context.l10n.cravingDone),
      ),
      for (final intensity in UrgeIntensity.values)
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: OutlinedButton(
            key: Key('after-${intensity.name}'),
            onPressed: _busy ? null : () => _finish(intensity),
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: Text(intensityLabel(intensity, context.l10n)),
            ),
          ),
        ),
      TextButton(
        key: const Key('skipIntensityAfter'),
        onPressed: _busy ? null : () => _finish(null),
        child: Text(context.l10n.skip),
      ),
      if (_busy) const LinearProgressIndicator(),
      if (_error != null) Text(_error!),
    ],
  );
}
