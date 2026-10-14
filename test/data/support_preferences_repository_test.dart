import 'dart:io';

import 'package:desvape/core/database/app_database.dart';
import 'package:desvape/features/profile/data/support_preferences_repository.dart';
import 'package:drift/native.dart';
import 'package:test/test.dart';

void main() {
  test(
    'reasons and sound survive reopening and edits preserve other preferences',
    () async {
      final dir = await Directory.systemTemp.createTemp('desvape-support-');
      final file = File('${dir.path}/support.sqlite');
      var db = AppDatabase(NativeDatabase(file));
      try {
        var repo = SupportPreferencesRepository(db);
        expect((await repo.load()).reasons, isEmpty);
        await repo.saveReasons(['Meu tempo', 'Mais controle']);
        await repo.saveSound(false);
        await db.close();
        db = AppDatabase(NativeDatabase(file));
        repo = SupportPreferencesRepository(db);
        expect((await repo.load()).reasons, ['Meu tempo', 'Mais controle']);
        expect((await repo.load()).soundEnabled, isFalse);
        await repo.saveReasons(['Outro motivo']);
        expect((await repo.load()).soundEnabled, isFalse);
        await repo.saveReasons([]);
        expect((await repo.load()).reasons, isEmpty);
      } finally {
        await db.close();
        await dir.delete(recursive: true);
      }
    },
  );
  test(
    'v5 upgrade adds optional preferences without altering other tables',
    () async {
      final dir = await Directory.systemTemp.createTemp('desvape-support-v5-');
      final file = File('${dir.path}/support.sqlite');
      var db = AppDatabase(NativeDatabase(file));
      try {
        await db.customStatement(
          'INSERT INTO puff_events (recorded_at) VALUES (42)',
        );
        await db.customStatement('DROP TABLE support_preferences');
        await db.customStatement('DROP TABLE craving_context');
        await db.customStatement('ALTER TABLE puff_events DROP COLUMN trigger');
        await db.customStatement('ALTER TABLE puff_events DROP COLUMN context');
        await db.customStatement('PRAGMA user_version = 5');
        await db.close();
        db = AppDatabase(NativeDatabase(file));
        expect(
          (await SupportPreferencesRepository(db).load()).reasons,
          isEmpty,
        );
        expect(
          (await db.customSelect('SELECT * FROM puff_events').get()).length,
          1,
        );
      } finally {
        await db.close();
        await dir.delete(recursive: true);
      }
    },
  );
}
