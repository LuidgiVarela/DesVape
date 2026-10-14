import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/generated/app_localizations.dart';
import '../domain/support_preferences.dart';
import 'support_preferences_provider.dart';

Future<void> showReasons(BuildContext context) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  showDragHandle: true,
  builder: (_) => const _ReasonsSheet(),
);

class _ReasonsSheet extends ConsumerStatefulWidget {
  const _ReasonsSheet();
  @override
  ConsumerState<_ReasonsSheet> createState() => _ReasonsSheetState();
}

class _ReasonsSheetState extends ConsumerState<_ReasonsSheet> {
  final _fields = <TextEditingController>[];
  final _retired = <TextEditingController>[];
  bool _editing = false, _busy = false;
  String? _error;
  @override
  void dispose() {
    for (final field in [..._fields, ..._retired]) {
      field.dispose();
    }
    super.dispose();
  }

  void _edit(List<String> reasons) {
    _retired.addAll(_fields);
    _fields.clear();
    for (final reason in reasons) {
      _fields.add(TextEditingController(text: reason));
    }
    while (_fields.length < 2) {
      _fields.add(TextEditingController());
    }
    setState(() {
      _editing = true;
      _error = null;
    });
  }

  Future<void> _save() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final values = SupportPreferences.cleanReasons(
        _fields.map((f) => f.text),
      );
      await ref.read(supportPreferencesRepositoryProvider).saveReasons(values);
      ref.invalidate(supportPreferencesProvider);
      if (mounted) setState(() => _editing = false);
    } catch (_) {
      if (mounted) {
        setState(() => _error = AppLocalizations.of(context).saveError);
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context), theme = Theme.of(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(
        24,
        0,
        24,
        24 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(s.myReasons, style: theme.textTheme.headlineSmall),
            const SizedBox(height: 8),
            Text(s.reasonsPrivate, style: theme.textTheme.bodySmall),
            const SizedBox(height: 20),
            if (_editing) ...[
              for (var i = 0; i < _fields.length; i++)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _fields[i],
                          enabled: !_busy,
                          maxLength: 120,
                          textCapitalization: TextCapitalization.sentences,
                          decoration: InputDecoration(
                            labelText: '${s.reasonLabel} ${i + 1}',
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: s.removeReason,
                        onPressed: _busy
                            ? null
                            : () => setState(() {
                                _retired.add(_fields.removeAt(i));
                              }),
                        icon: const Icon(Icons.close_rounded),
                      ),
                    ],
                  ),
                ),
              if (_fields.length < 8)
                TextButton.icon(
                  onPressed: _busy
                      ? null
                      : () => setState(
                          () => _fields.add(TextEditingController()),
                        ),
                  icon: const Icon(Icons.add_rounded),
                  label: Text(s.addReason),
                ),
              FilledButton(
                onPressed: _busy ? null : _save,
                child: Text(_busy ? s.saving : s.saveReasons),
              ),
              TextButton(
                onPressed: _busy
                    ? null
                    : () => setState(() => _editing = false),
                child: Text(s.cancelButton),
              ),
            ] else
              ref
                  .watch(supportPreferencesProvider)
                  .when(
                    loading: () =>
                        const Center(child: CircularProgressIndicator()),
                    error: (_, _) => TextButton(
                      onPressed: () =>
                          ref.invalidate(supportPreferencesProvider),
                      child: Text(s.activityRetry),
                    ),
                    data: (data) => Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (data.reasons.isEmpty)
                          Text(
                            s.reasonsEmpty,
                            style: theme.textTheme.bodyLarge,
                          ),
                        for (final reason in data.reasons)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(
                                  Icons.favorite_border_rounded,
                                  size: 20,
                                  color: theme.colorScheme.primary,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    reason,
                                    style: theme.textTheme.titleMedium,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        const SizedBox(height: 16),
                        OutlinedButton(
                          onPressed: () => _edit(data.reasons),
                          child: Text(s.editReasons),
                        ),
                      ],
                    ),
                  ),
            if (_error != null)
              Semantics(liveRegion: true, child: Text(_error!)),
          ],
        ),
      ),
    );
  }
}
