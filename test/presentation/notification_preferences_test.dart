import 'package:desvape/core/l10n/generated/app_localizations.dart';
import 'package:desvape/core/database/app_database.dart';
import 'package:desvape/core/notifications/local_notifications.dart';
import 'package:desvape/core/notifications/notification_plan.dart';
import 'package:desvape/features/settings/data/settings_repository.dart';
import 'package:desvape/features/settings/presentation/notification_preferences.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class FakePermission extends LocalNotifications {
  FakePermission() : super(FlutterLocalNotificationsPlugin());
  int requests = 0;
  bool granted = true;
  NotificationFrequency scheduled = NotificationFrequency.off;
  @override
  Future<void> reschedule(NotificationFrequency value) async {
    scheduled = value;
  }

  @override
  Future<bool> requestPermission() async {
    requests++;
    return granted;
  }
}

void main() {
  for (final granted in [true, false]) {
    testWidgets('permission only on enable, granted=$granted', (tester) async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final repository = SettingsRepository(db);
      final permission = FakePermission()..granted = granted;
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            settingsRepositoryProvider.overrideWithValue(repository),
            localNotificationsProvider.overrideWithValue(permission),
          ],
          child: const MaterialApp(
            locale: Locale('pt', 'BR'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(body: NotificationPreferences()),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(permission.requests, 0);
      await tester.tap(find.text('2 por dia'));
      await tester.pumpAndSettle();
      expect(permission.requests, 1);
      expect(
        permission.scheduled,
        granted ? NotificationFrequency.twice : NotificationFrequency.off,
      );
      expect(
        await repository.notificationFrequency(),
        granted ? NotificationFrequency.twice : NotificationFrequency.off,
      );
      if (!granted) expect(find.text('Abrir Ajustes'), findsOneWidget);
      await tester.tap(find.text('Desligadas'));
      await tester.pumpAndSettle();
      expect(permission.requests, 1);
      expect(permission.scheduled, NotificationFrequency.off);
      expect(
        await repository.notificationFrequency(),
        NotificationFrequency.off,
      );
    });
  }
}
