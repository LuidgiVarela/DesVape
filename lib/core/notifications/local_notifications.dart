import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart' show Locale;
import 'package:timezone/data/latest.dart' as zones;
import 'package:timezone/timezone.dart' as tz;

import 'notification_plan.dart';
import 'notification_schedule.dart';
import '../l10n/app_language.dart';
import '../l10n/generated/app_localizations.dart';

/// Lazy adapter: the shell never requests permission or schedules notifications.
final localNotificationsProvider = Provider<LocalNotifications>((ref) {
  return LocalNotifications(
    FlutterLocalNotificationsPlugin(),
    locale: () => ref.read(appLocaleProvider),
  );
});

class LocalNotifications {
  LocalNotifications(this._plugin, {this.locale});

  static const _reminderChannelId = 'gentle_reminders';
  final FlutterLocalNotificationsPlugin _plugin;
  final Locale Function()? locale;
  Future<bool?>? _initialization;
  Future<void> _queue = Future.value();

  Future<void> cancelScheduled() => reschedule(NotificationFrequency.off);

  Future<void> reschedule(NotificationFrequency frequency) {
    final next = _queue.catchError((Object _) {}).then((_) async {
      await initialize();
      // Keep IDs scoped to this scheduler; do not remove unrelated notifications.
      for (var id = 4100; id < 4142; id++) {
        await _plugin.cancel(id: id);
      }
      final strings = lookupAppLocalizations(
        locale?.call() ?? const Locale('pt', 'BR'),
      );
      await _updateAndroidChannel(
        strings.reminderChannel,
        enabled: frequency != NotificationFrequency.off,
      );
      if (frequency == NotificationFrequency.off) return;
      zones.initializeTimeZones();
      final name = await const MethodChannel('desvape/app_settings')
          .invokeMethod<String>('timeZone');
      if (name == null) throw StateError('Timezone unavailable');
      final location = tz.getLocation(name);
      final now = tz.TZDateTime.now(location);
      try {
        for (final reminder in notificationSchedule(
          now,
          frequency,
          strings: strings,
        )) {
          final d = reminder.at;
          await _plugin.zonedSchedule(
            id: reminder.id,
            title: 'DesVape',
            body: reminder.body,
            scheduledDate: tz.TZDateTime(
              location,
              d.year,
              d.month,
              d.day,
              d.hour,
            ),
            notificationDetails: NotificationDetails(
              iOS: const DarwinNotificationDetails(),
              android: AndroidNotificationDetails(
                _reminderChannelId,
                strings.reminderChannel,
                importance: Importance.defaultImportance,
                priority: Priority.defaultPriority,
              ),
            ),
            androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          );
        }
      } catch (_) {
        for (var id = 4100; id < 4142; id++) {
          await _plugin.cancel(id: id);
        }
        rethrow;
      }
    });
    _queue = next;
    return next;
  }

  Future<void> _updateAndroidChannel(
    String name, {
    required bool enabled,
  }) async {
    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    if (android == null) return;
    if (!enabled) {
      final channels = await android.getNotificationChannels();
      if (channels == null ||
          !channels.any((channel) => channel.id == _reminderChannelId)) {
        return;
      }
    }
    // Registering the same ID updates its name and keeps the user's settings.
    await android.createNotificationChannel(
      AndroidNotificationChannel(_reminderChannelId, name),
    );
  }

  /// Called only after an explicit enable action, never during page load.
  Future<bool> requestPermission() async {
    await initialize();
    final ios = _plugin
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >();
    if (ios != null) {
      return await ios.requestPermissions(
            alert: true,
            badge: true,
            sound: true,
          ) ??
          false;
    }
    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    return await android?.requestNotificationsPermission() ?? false;
  }

  Future<bool?> initialize() => _initialization ??= _plugin.initialize(
    settings: const InitializationSettings(
      android: AndroidInitializationSettings('ic_notification'),
      iOS: DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      ),
    ),
  );
}
