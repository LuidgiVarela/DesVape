import '../../../core/l10n/localized_context.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/generated/app_localizations.dart';
import '../../context/presentation/quick_context_ui.dart';
import '../../journey/domain/models.dart';
import '../../journey/presentation/journey_controller.dart';

/// Intent/deep links only navigate here. The user explicitly confirms the write
/// against the current account, using the same controller/transaction as Home.
class QuickPuffPage extends ConsumerStatefulWidget {
  const QuickPuffPage({super.key});
  @override
  ConsumerState<QuickPuffPage> createState() => _QuickPuffPageState();
}

class _QuickPuffPageState extends ConsumerState<QuickPuffPage> {
  bool _saving = false;
  bool _saved = false;
  String? _error;

  Future<void> _confirm() async {
    if (_saving || _saved) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final saved = await ref.read(journeyProvider.notifier).recordPuff();
      if (!mounted) return;
      if (!saved) {
        setState(() => _error = context.l10n.waitAMomentAndTry);
        return;
      }
      // Mark before optional context; closing a sheet must never repeat a write.
      setState(() => _saved = true);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(context.l10n.logged)));
      await askPuffTrigger(context, ref);
      if (mounted) context.go('/hoje');
    } catch (_) {
      if (mounted) {
        setState(() => _error = context.l10n.couldNotLogThisEntry);
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    final profile = ref.watch(journeyProvider).value?.profile;
    final quit = profile?.goalType == GoalType.quit;
    final start = profile?.quitStartDate;
    final started = start != null && !start.isAfter(ref.read(clockProvider)());
    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.logPuff),
        leading: IconButton(
          tooltip: context.l10n.backButton,
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: _saving ? null : () => context.go('/hoje'),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Text(
              quit ? s.relapseTitle : context.l10n.logAPuffNow,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 12),
            Text(
              quit
                  ? (started ? s.relapseBody : s.beforeStartUse)
                  : context.l10n.thisEntryWillBeAdded,
            ),
            const SizedBox(height: 24),
            if (_error != null) ...[
              Text(_error!, semanticsLabel: _error),
              const SizedBox(height: 16),
            ],
            FilledButton(
              key: const Key('quickPuffConfirm'),
              onPressed: _saving || _saved || profile == null ? null : _confirm,
              child: _saving && !_saved
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(
                      _saved
                          ? context.l10n.logged
                          : quit && started
                          ? s.relapseConfirm
                          : s.recordPuff,
                    ),
            ),
            TextButton(
              onPressed: _saving ? null : () => context.go('/hoje'),
              child: Text(_saved ? context.l10n.backButton : s.cancelButton),
            ),
          ],
        ),
      ),
    );
  }
}
