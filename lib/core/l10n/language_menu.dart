import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app_language.dart';
import 'generated/app_localizations.dart';

class LanguageMenu extends ConsumerWidget {
  const LanguageMenu({super.key, this.compact = false});

  final bool compact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = AppLocalizations.of(context);
    final selected = ref.watch(appLanguageProvider);
    String label(AppLanguage value) => switch (value) {
      AppLanguage.automatic => s.appearanceSystem,
      AppLanguage.brazilianPortuguese => 'Português (Brasil)',
      AppLanguage.english => 'English',
    };
    return PopupMenuButton<AppLanguage>(
      key: const Key('appLanguage'),
      tooltip: s.language,
      initialValue: selected,
      onSelected: (value) async {
        try {
          await ref.read(appLanguageProvider.notifier).select(value);
        } catch (_) {
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(AppLocalizations.of(context).saveError)),
            );
          }
        }
      },
      itemBuilder: (_) => [
        for (final value in AppLanguage.values)
          PopupMenuItem(value: value, child: Text(label(value))),
      ],
      icon: compact ? const Icon(Icons.language) : null,
      child: compact
          ? null
          : ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(s.language),
              subtitle: Text(label(selected)),
              trailing: const Icon(Icons.arrow_drop_down),
            ),
    );
  }
}
