import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';
import 'package:timezone/data/latest.dart' as zones;
import 'package:timezone/timezone.dart' as tz;

import 'notification_plan.dart';
import 'notification_schedule.dart';

/// Lazy adapter: the shell never requests permission or schedules notifications.
final localNotificationsProvider = Provider<LocalNotifications>((ref) {
  return LocalNotifications(FlutterLocalNotificationsPlugin());
});

class LocalNotifications {
  LocalNotifications(this._plugin);

  final FlutterLocalNotificationsPlugin _plugin;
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
      if (frequency == NotificationFrequency.off) return;
      zones.initializeTimeZones();
      final name = await const MethodChannel('desvape/app_settings')
          .invokeMethod<String>('timeZone');
      if (name == null) throw StateError('Timezone unavailable');
      final location = tz.getLocation(name);
      final now = tz.TZDateTime.now(location);
      try {
        for (final reminder in notificationSchedule(now, frequency)) {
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
            notificationDetails: const NotificationDetails(
              iOS: DarwinNotificationDetails(),
              android: AndroidNotificationDetails(
                'gentle_reminders',
                'Lembretes de pausa',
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
