import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/account/presentation/account_controller.dart';
import '../../features/settings/presentation/notification_preferences.dart';
import '../observability/product_events.dart';
import 'local_notifications.dart';
import '../l10n/app_language.dart';

/// No permission prompt on launch/resume. Only an explicit settings action
/// requests authorization. Refreshes a finite horizon using saved consent.
final notificationMaintenanceProvider = FutureProvider<void>((ref) async {
  final scope = ref.watch(accountProvider).localScope;
  ref.watch(appLocaleProvider);
  final scheduler = ref.watch(localNotificationsProvider);
  if (scope == 'locked') {
    try {
      await scheduler.cancelScheduled();
    } catch (_) {
      /* Retry next resume. */
    }
    return;
  }
  final value = await ref.watch(notificationFrequencyProvider.future);
  if (!ref.mounted) return;
  try {
    await scheduler.reschedule(value);
  } catch (_) {
    productTelemetry.failure(FailureArea.notifications);
  }
});
