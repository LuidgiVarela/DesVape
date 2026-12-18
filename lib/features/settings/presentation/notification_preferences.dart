import '../../../core/l10n/localized_context.dart';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/notifications/local_notifications.dart';
import '../../../core/notifications/notification_plan.dart';
import '../../journey/presentation/journey_controller.dart';
import '../data/settings_repository.dart';

final settingsRepositoryProvider = Provider(
  (ref) => SettingsRepository(ref.watch(localDatabaseProvider)),
);
final notificationFrequencyProvider = FutureProvider(
  (ref) => ref.watch(settingsRepositoryProvider).notificationFrequency(),
);

class NotificationPreferences extends ConsumerStatefulWidget {
  const NotificationPreferences({super.key});
  @override
  ConsumerState<NotificationPreferences> createState() =>
      _NotificationPreferencesState();
}

class _NotificationPreferencesState
    extends ConsumerState<NotificationPreferences> {
  bool _busy = false;
  bool _denied = false;
  String? _error;
  Future<void> _select(NotificationFrequency next) async {
    if (_busy) return;
    final repo = ref.read(settingsRepositoryProvider);
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final granted =
          next == NotificationFrequency.off ||
          await ref.read(localNotificationsProvider).requestPermission();
      if (!mounted || !identical(repo, ref.read(settingsRepositoryProvider))) {
        return;
      }
      // Never display an enabled preference following denial.
      await ref
          .read(localNotificationsProvider)
          .reschedule(granted ? next : NotificationFrequency.off);
      await repo.saveFrequency(granted ? next : NotificationFrequency.off);
      ref.invalidate(notificationFrequencyProvider);
      if (mounted) setState(() => _denied = !granted);
    } catch (_) {
      if (mounted) {
        setState(() => _error = context.l10n.couldNotSaveTryAgain);
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => ref
      .watch(notificationFrequencyProvider)
      .when(
        loading: () => const LinearProgressIndicator(),
        error: (_, _) => TextButton(
          onPressed: () => ref.invalidate(notificationFrequencyProvider),
          child: Text(context.l10n.activityRetry),
        ),
        data: (value) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 8,
              children: [
                for (final option in NotificationFrequency.values)
                  ChoiceChip(
                    label: Text(
                      option.index == 0
                          ? context.l10n.off
                          : context.l10n.argPerDay(option.index),
                    ),
                    selected: value == option,
                    onSelected: _busy ? null : (_) => _select(option),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Text(context.l10n.remindersAtAmPmAnd),
            if (_busy) const LinearProgressIndicator(),
            if (_error != null) Text(_error!),
            if (_denied) ...[
              Text(context.l10n.notificationsWereNotAuthorizedYou),
              TextButton(
                onPressed: () async {
                  try {
                    await const MethodChannel('desvape/app_settings')
                        .invokeMethod<void>('openSettings');
                  } catch (_) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            context.l10n.openSettingsDesvapeNotifications,
                          ),
                        ),
                      );
                    }
                  }
                },
                child: Text(context.l10n.openSettings),
              ),
            ],
          ],
        ),
      );
}
