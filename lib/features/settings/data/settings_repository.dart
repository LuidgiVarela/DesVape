import '../../../core/database/app_database.dart';
import '../../../core/notifications/notification_plan.dart';

class SettingsRepository {
  const SettingsRepository(this.db);
  final AppDatabase db;
  Future<NotificationFrequency> notificationFrequency() async {
    final row = await db
        .customSelect(
          'SELECT notification_frequency FROM support_preferences WHERE id = 1',
        )
        .getSingle();
    return NotificationFrequency.values[row.read<int>(
      'notification_frequency',
    )];
  }

  Future<void> saveFrequency(NotificationFrequency value) => db.customStatement(
    'UPDATE support_preferences SET notification_frequency = ? WHERE id = 1',
    [value.index],
  );
}
