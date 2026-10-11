import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/generated/app_localizations.dart';
import '../../../shared/widgets/async_action_button.dart';
import '../../journey/domain/models.dart';
import '../../journey/presentation/journey_controller.dart';

String appearanceLabel(AppLocalizations s, AppAppearance appearance) =>
    switch (appearance) {
      AppAppearance.system => s.appearanceSystem,
      AppAppearance.light => s.appearanceLight,
      AppAppearance.dark => s.appearanceDark,
    };

Future<void> editAppearance(BuildContext context, AppAppearance current) =>
    showModalBottomSheet<void>(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      builder: (_) => _AppearanceEditor(current: current),
    );

class _AppearanceEditor extends ConsumerStatefulWidget {
  const _AppearanceEditor({required this.current});
  final AppAppearance current;
  @override
  ConsumerState<_AppearanceEditor> createState() => _AppearanceEditorState();
}

class _AppearanceEditorState extends ConsumerState<_AppearanceEditor> {
  late AppAppearance _selected = widget.current;
  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              s.appearanceLabel,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 20),
            for (final mode in AppAppearance.values)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Semantics(
                  selected: _selected == mode,
                  child: OutlinedButton(
                    key: Key('theme-${mode.name}'),
                    onPressed: () => setState(() => _selected = mode),
                    child: Row(
                      children: [
                        Icon(
                          _selected == mode
                              ? Icons.radio_button_checked
                              : Icons.radio_button_unchecked,
                          size: 20,
                        ),
                        const SizedBox(width: 12),
                        Expanded(child: Text(appearanceLabel(s, mode))),
                      ],
                    ),
                  ),
                ),
              ),
            const SizedBox(height: 16),
            AsyncActionButton(
              key: const Key('saveAppearance'),
              label: s.saveAppearance,
              action: () =>
                  ref.read(journeyProvider.notifier).saveAppearance(_selected),
              onSuccess: () => Navigator.pop(context),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(s.cancelButton),
            ),
          ],
        ),
      ),
    );
  }
}
