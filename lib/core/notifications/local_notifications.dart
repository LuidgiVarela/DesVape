import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Lazy adapter: the shell never requests permission or schedules notifications.
final localNotificationsProvider = Provider<LocalNotifications>((ref) {
  return LocalNotifications(FlutterLocalNotificationsPlugin());
});

class LocalNotifications {
  LocalNotifications(this._plugin);

  final FlutterLocalNotificationsPlugin _plugin;
  Future<bool?>? _initialization;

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
