import 'dart:io';

import 'package:desvape/core/database/app_database.dart';
import 'package:desvape/features/journey/data/local_journey_repository.dart';
import 'package:desvape/features/journey/domain/models.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:test/test.dart';

import '../support/fixtures.dart';

class LegacyDatabase extends AppDatabase {
  LegacyDatabase(super.executor);
  @override
  int get schemaVersion => 1;
  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (_) async {
      for (final sql in AppDatabase.schema) {
        await customStatement(sql);
      }
    },
  );
}

void main() {
  test(
    'v1 migration preserves journey, undo, receipts and settings across reopen',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'desvape-migration-',
      );
      final file = File('${directory.path}/journey.sqlite');
      final legacy = LegacyDatabase(NativeDatabase(file));
      final old = LocalJourneyRepository(legacy);
      await old.completeOnboarding(quitInput, start);
      // Seed the historical v1 shape, without calling the modern event writer.
      final usedAt = start.add(const Duration(days: 1));
      final stamp = usedAt.microsecondsSinceEpoch;
      await legacy.customStatement(
        '''INSERT INTO daily_progress
        (date, target, puff_count, consumption_recorded, last_puff_at, created_at, updated_at)
        VALUES (?, 0, 1, 1, ?, ?, ?)''',
        [dayKey(usedAt), stamp, stamp, stamp],
      );
      await legacy.customStatement('UPDATE quit_sessions SET ended_at = ?', [
        stamp,
      ]);
      await legacy.customStatement(
        'INSERT INTO quit_sessions (started_at) VALUES (?)',
        [stamp],
      );
      await legacy.customStatement(
        'INSERT INTO craving_completions (id, completed_at) VALUES (?, ?)',
        ['existing', start.microsecondsSinceEpoch],
      );
      await legacy.customStatement(
        '''INSERT INTO daily_progress
        (date, target, cravings_handled, created_at, updated_at)
        VALUES (?, 0, 1, ?, ?)''',
        [
          dayKey(start),
          start.microsecondsSinceEpoch,
          start.microsecondsSinceEpoch,
        ],
      );
      await legacy.customStatement(
        'UPDATE app_settings SET notifications_enabled = 1',
      );
      await legacy.close();
      final upgraded = AppDatabase(NativeDatabase(file));
      try {
        final repo = LocalJourneyRepository(upgraded);
        final data = await repo.load();
        expect(data.settings.appearance, AppAppearance.system);
        expect(data.settings.displayName, isEmpty);
        expect(data.settings.avatarIndex, 0);
        expect(data.settings.notificationsEnabled, isTrue);
        expect(data.profile!.goalType, GoalType.quit);
        expect(data.sessions, hasLength(2));
        expect(data.undoableDay!.puffCount, 1);
        await repo.completeCraving(start, 'existing');
        expect((await repo.load()).day(start)!.cravingsHandled, 1);
        await repo.savePersonalDetails('  Luísa  ', 2);
        await repo.saveAppearance(AppAppearance.dark);
        expect(
          (await upgraded.customSelect('PRAGMA user_version').getSingle())
              .read<int>('user_version'),
          11,
        );
      } finally {
        await upgraded.close();
      }
      final reopened = AppDatabase(NativeDatabase(file));
      try {
        final repo = LocalJourneyRepository(reopened);
        final settings = (await repo.load()).settings;
        expect(settings.displayName, 'Luísa');
        expect(settings.avatarIndex, 2);
        expect(settings.appearance, AppAppearance.dark);
        expect(settings.notificationsEnabled, isTrue);
        expect(settings.locale, 'pt_BR');
        await repo.undoLastPuff(start.add(const Duration(days: 2)));
        expect((await repo.load()).sessions, hasLength(1));
      } finally {
        await reopened.close();
        await directory.delete(recursive: true);
      }
    },
  );

  test('personal edits and theme updates preserve each other and reject invalid values', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final repo = LocalJourneyRepository(db);
    await repo.load();
    await repo.saveAppearance(AppAppearance.light);
    await repo.savePersonalDetails('Ana', 3);
    expect((await repo.load()).settings.appearance, AppAppearance.light);
    await expectLater(repo.savePersonalDetails('X', 4), throwsArgumentError);
    await expectLater(
      repo.savePersonalDetails('x' * 41, 0),
      throwsArgumentError,
    );
    await expectLater(repo.savePersonalDetails('A\nB', 0), throwsArgumentError);
    expect((await repo.load()).settings.displayName, 'Ana');
    expect((await repo.load()).settings.avatarIndex, 3);
    await repo.saveAppearance(AppAppearance.system);
    expect((await repo.load()).settings.displayName, 'Ana');
    await repo.savePersonalDetails('', 0);
    expect((await repo.load()).settings.displayName, isEmpty);
  });
}
