import 'dart:io';

import 'package:drift/native.dart';
import 'package:test/test.dart';
import 'package:desvape/core/database/app_database.dart';
import 'package:desvape/features/distractions/data/local_activity_repository.dart';
import 'package:desvape/features/distractions/domain/activity_session.dart';
import 'package:desvape/features/journey/data/local_journey_repository.dart';

import '../support/fixtures.dart';

void main() {
  test('v3 upgrade is additive and retains the existing journey', () async {
    final dir = await Directory.systemTemp.createTemp(
      'desvape-game-migration-',
    );
    final file = File('${dir.path}/test.sqlite');
    var db = AppDatabase(NativeDatabase(file));
    try {
      await LocalJourneyRepository(db).completeOnboarding(quitInput, start);
      // Reproduce a v3 fixture in an isolated temporary test database.
      for (final table in [
        'activity_progress',
        'activity_completed',
        'activity_sessions',
        'puff_events',
        'support_preferences',
        'craving_context',
      ]) {
        await db.customStatement('DROP TABLE $table');
      }
      await db.customStatement('PRAGMA user_version = 3');
      await db.close();
      db = AppDatabase(NativeDatabase(file));
      expect((await LocalJourneyRepository(db).load()).profile, isNotNull);
      final repo = LocalActivityRepository(db);
      await repo.visit(ActivityGame.shapes, 0);
      expect((await repo.load())[ActivityGame.shapes]!.current, 0);
      expect(
        (await db.customSelect('PRAGMA user_version').getSingle()).read<int>(
          'user_version',
        ),
        10,
      );
    } finally {
      await db.close();
      await dir.delete(recursive: true);
    }
  });
  test('separate local account stores do not share game progress', () async {
    final first = AppDatabase(NativeDatabase.memory());
    final second = AppDatabase(NativeDatabase.memory());
    try {
      await LocalActivityRepository(first)
          .advance(ActivityGame.paths, 0, completed: true);
      expect(
        (await LocalActivityRepository(
          second,
        ).load())[ActivityGame.paths]!.completed,
        isEmpty,
      );
    } finally {
      await first.close();
      await second.close();
    }
  });
  test(
    'progress persists across reopen, skip unlocks but never completes',
    () async {
      final dir = await Directory.systemTemp.createTemp('desvape-activities-');
      final file = File('${dir.path}/test.sqlite');
      var db = AppDatabase(NativeDatabase(file));
      try {
        var repo = LocalActivityRepository(db);
        await expectLater(repo.visit(ActivityGame.paths, 3), throwsStateError);
        await repo.visit(ActivityGame.paths, 0);
        await repo.advance(ActivityGame.paths, 0, completed: true);
        await repo.advance(ActivityGame.paths, 0, completed: true);
        await repo.advance(ActivityGame.paths, 1, completed: false);
        for (var i = 2; i < 16; i++) {
          await repo.advance(ActivityGame.paths, i, completed: true);
        }
        await repo.advance(ActivityGame.paths, 12, completed: true);
        await db.close();
        db = AppDatabase(NativeDatabase(file));
        repo = LocalActivityRepository(db);
        final progress = (await repo.load())[ActivityGame.paths]!;
        expect(progress.current, 13);
        expect(progress.unlocked, 16);
        expect(progress.completed, {0, for (var i = 2; i < 16; i++) i});
        expect(progress.started, isTrue);
        expect((await repo.load())[ActivityGame.shapes]!.started, isFalse);
        await repo.visit(ActivityGame.paths, 0);
        expect((await repo.load())[ActivityGame.paths]!.unlocked, 16);
      } finally {
        await db.close();
        await dir.delete(recursive: true);
      }
    },
  );
  test(
    'session results persist without ever writing a craving receipt',
    () async {
      final db = AppDatabase(NativeDatabase.memory());
      try {
        final repo = LocalActivityRepository(db), now = DateTime(2026, 10, 11);
        await repo.startSession('one', now);
        await repo.startSession('one', now);
        await repo.saveResult('one', UrgeResult.reduced, now);
        expect(
          (await db
                  .customSelect('SELECT result FROM activity_sessions')
                  .getSingle())
              .read<String>('result'),
          'reduced',
        );
        await repo.saveResult('one', UrgeResult.passed, now);
        await repo.saveResult('one', UrgeResult.strong, now);
        expect(
          (await db
                  .customSelect('SELECT result FROM activity_sessions')
                  .getSingle())
              .read<String>('result'),
          'passed',
        );
        expect(
          await db.customSelect('SELECT * FROM craving_completions').get(),
          isEmpty,
        );
      } finally {
        await db.close();
      }
    },
  );
}
