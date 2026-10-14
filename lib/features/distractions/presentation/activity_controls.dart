import 'package:flutter/material.dart';

import '../../../core/l10n/generated/app_localizations.dart';

class ActivityControls extends StatelessWidget {
  const ActivityControls({this.undo, this.reset, this.hint, super.key});
  final VoidCallback? undo, reset, hint;
  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 4,
      children: [
        TextButton.icon(
          key: const Key('gameUndo'),
          onPressed: undo,
          icon: const Icon(Icons.undo_rounded, size: 18),
          label: Text(s.activityUndo),
        ),
        TextButton.icon(
          key: const Key('gameReset'),
          onPressed: reset,
          icon: const Icon(Icons.refresh_rounded, size: 18),
          label: Text(s.activityReset),
        ),
        TextButton.icon(
          key: const Key('gameHint'),
          onPressed: hint,
          icon: const Icon(Icons.lightbulb_outline, size: 18),
          label: Text(s.activityHint),
        ),
      ],
    );
  }
}
