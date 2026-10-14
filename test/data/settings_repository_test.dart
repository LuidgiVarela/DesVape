import 'dart:io';

import 'package:desvape/core/database/app_database.dart';
import 'package:desvape/core/notifications/notification_plan.dart';
import 'package:desvape/features/settings/data/settings_repository.dart';
import 'package:desvape/features/profile/data/support_preferences_repository.dart';
import 'package:drift/native.dart';
import 'package:test/test.dart';

void main() {
  test(
    'notification frequency survives reopen without changing sound/reasons',
    () async {
      final dir = await Directory.systemTemp.createTemp('desvape-settings-');
      final file = File('${dir.path}/settings.sqlite');
      var db = AppDatabase(NativeDatabase(file));
      try {
        expect(
          await SettingsRepository(db).notificationFrequency(),
          NotificationFrequency.off,
        );
        await SupportPreferencesRepository(db).saveSound(false);
        await SupportPreferencesRepository(db).saveReasons(['Meu tempo']);
        await SettingsRepository(db).saveFrequency(NotificationFrequency.twice);
        await db.close();
        db = AppDatabase(NativeDatabase(file));
        expect(
          await SettingsRepository(db).notificationFrequency(),
          NotificationFrequency.twice,
        );
        expect(
          (await SupportPreferencesRepository(db).load()).soundEnabled,
          isFalse,
        );
        expect((await SupportPreferencesRepository(db).load()).reasons, [
          'Meu tempo',
        ]);
        await SettingsRepository(db).saveFrequency(NotificationFrequency.off);
        expect(
          await SettingsRepository(db).notificationFrequency(),
          NotificationFrequency.off,
        );
      } finally {
        await db.close();
        await dir.delete(recursive: true);
      }
    },
  );
  test('v6 migration keeps existing preferences and defaults off', () async {
    final dir = await Directory.systemTemp.createTemp('desvape-v6-');
    final file = File('${dir.path}/v6.sqlite');
    var db = AppDatabase(NativeDatabase(file));
    try {
      await SupportPreferencesRepository(db).saveSound(false);
      await db.customStatement(
        'ALTER TABLE support_preferences DROP COLUMN notification_frequency',
      );
      await db.customStatement('DROP TABLE craving_context');
      await db.customStatement('ALTER TABLE puff_events DROP COLUMN trigger');
      await db.customStatement('ALTER TABLE puff_events DROP COLUMN context');
      await db.customStatement('PRAGMA user_version = 6');
      await db.close();
      db = AppDatabase(NativeDatabase(file));
      expect(
        await SettingsRepository(db).notificationFrequency(),
        NotificationFrequency.off,
      );
      expect(
        (await SupportPreferencesRepository(db).load()).soundEnabled,
        isFalse,
      );
    } finally {
      await db.close();
      await dir.delete(recursive: true);
    }
  });
}
