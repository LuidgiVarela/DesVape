import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/generated/app_localizations.dart';
import 'support_preferences_provider.dart';

class MascotSoundToggle extends ConsumerStatefulWidget {
  const MascotSoundToggle({super.key});
  @override
  ConsumerState<MascotSoundToggle> createState() => _MascotSoundToggleState();
}

class _MascotSoundToggleState extends ConsumerState<MascotSoundToggle> {
  bool _saving = false;
  @override
  Widget build(BuildContext context) {
    final prefs = ref.watch(supportPreferencesProvider);
    final s = AppLocalizations.of(context);
    return SwitchListTile.adaptive(
      contentPadding: EdgeInsets.zero,
      title: Text(s.mascotSoundLabel),
      subtitle: Text(s.mascotSoundHint),
      value: prefs.value?.soundEnabled ?? false,
      onChanged: _saving || !prefs.hasValue
          ? null
          : (enabled) async {
              setState(() => _saving = true);
              try {
                await ref
                    .read(supportPreferencesRepositoryProvider)
                    .saveSound(enabled);
                ref.invalidate(supportPreferencesProvider);
              } catch (_) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context)
                      .showSnackBar(SnackBar(content: Text(s.saveError)));
                }
              } finally {
                if (mounted) setState(() => _saving = false);
              }
            },
    );
  }
}
