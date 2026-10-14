import 'package:flutter/material.dart';

import '../../core/l10n/generated/app_localizations.dart';

class AsyncActionButton extends StatefulWidget {
  const AsyncActionButton({
    required this.label,
    required this.action,
    this.onSuccess,
    this.secondary = false,
    this.tonal = false,
    this.tertiary = false,
    this.enabled = true,
    super.key,
  });
  final String label;
  final Future<bool> Function() action;
  final VoidCallback? onSuccess;
  final bool secondary;
  final bool tonal;
  final bool tertiary;
  final bool enabled;
  @override
  State<AsyncActionButton> createState() => _AsyncActionButtonState();
}

class _AsyncActionButtonState extends State<AsyncActionButton> {
  bool _busy = false;
  Future<void> _run() async {
    setState(() => _busy = true);
    try {
      final success = await widget.action();
      if (mounted && success) widget.onSuccess?.call();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context).saveError)),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final label = Text(
      _busy ? AppLocalizations.of(context).saving : widget.label,
    );
    final callback = _busy || !widget.enabled ? null : _run;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: widget.tertiary
          ? TextButton(onPressed: callback, child: label)
          : widget.tonal
          ? FilledButton.tonal(onPressed: callback, child: label)
          : widget.secondary
          ? OutlinedButton(onPressed: callback, child: label)
          : FilledButton(onPressed: callback, child: label),
    );
  }
}
