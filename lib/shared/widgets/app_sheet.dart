import 'package:flutter/material.dart';

Future<bool?> showAppSheet(
  BuildContext context, {
  required String title,
  required String body,
  required String closeLabel,
  String? confirmLabel,
}) => showModalBottomSheet<bool>(
  context: context,
  useSafeArea: true,
  isScrollControlled: true,
  constraints: const BoxConstraints(maxWidth: 640),
  builder: (context) => SafeArea(
    top: false,
    child: SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        24,
        8,
        24,
        24 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(title, style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 16),
          Text(body, style: Theme.of(context).textTheme.bodyLarge),
          const SizedBox(height: 28),
          FilledButton(
            onPressed: () => Navigator.pop(context, confirmLabel != null),
            child: Text(confirmLabel ?? closeLabel),
          ),
          if (confirmLabel != null)
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(closeLabel),
            ),
        ],
      ),
    ),
  ),
);
