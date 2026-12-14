import 'dart:io';

import 'package:desvape/core/database/app_database.dart';
import 'package:desvape/features/journey/data/local_journey_repository.dart';
import 'package:desvape/features/journey/domain/models.dart';
import 'package:desvape/features/journey/domain/progress_calculator.dart';
import 'package:drift/native.dart';
import 'package:test/test.dart';

import '../support/fixtures.dart';

void main() {
  late AppDatabase db;
  late LocalJourneyRepository repository;
  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repository = LocalJourneyRepository(db);
  });
  tearDown(() => db.close());

  test(
    'timestamps persist atomically; same-time undo removes only one event',
    () async {
      await repository.completeOnboarding(reduceInput, start);
      await repository.recordPuff(start);
      await repository.recordPuff(start);
      var data = await repository.load();
      expect(data.puffTimes, [start.toUtc(), start.toUtc()]);
      expect(data.day(start)!.puffCount, 2);
      await repository.undoLastPuff(start);
      data = await repository.load();
      expect(data.puffTimes, [start.toUtc()]);
      expect(data.day(start)!.puffCount, 1);
      await repository.undoLastPuff(start);
      expect((await repository.load()).puffTimes, hasLength(1));
    },
  );

  test('failed puff transaction does not leave an event behind', () async {
    await repository.completeOnboarding(reduceInput, start);
    await db.customStatement(
      '''CREATE TRIGGER reject_puff BEFORE UPDATE ON daily_progress
      BEGIN SELECT RAISE(ABORT, 'test failure'); END''',
    );
    await expectLater(repository.recordPuff(start), throwsA(anything));
    expect((await repository.load()).puffTimes, isEmpty);
  });

  test('v4 migration keeps totals but never invents timestamps; events survive reopen', () async {
    final directory = await Directory.systemTemp.createTemp('desvape-puff-v4-');
    final file = File('${directory.path}/journey.sqlite');
    var local = AppDatabase(NativeDatabase(file));
    try {
      var repo = LocalJourneyRepository(local);
      await repo.completeOnboarding(reduceInput, start);
      await repo.recordPuff(start);
      await local.customStatement('DROP TABLE puff_events');
      await local.customStatement('DROP TABLE support_preferences');
      await local.customStatement('DROP TABLE craving_context');
      await local.customStatement('PRAGMA user_version = 4');
      await local.close();
      local = AppDatabase(NativeDatabase(file));
      repo = LocalJourneyRepository(local);
      var data = await repo.load();
      expect(data.day(start)!.puffCount, 1);
      expect(data.puffTimes, isEmpty);
      await repo.undoLastPuff(start);
      expect((await repo.load()).day(start)!.puffCount, 0);
      await repo.recordPuff(start.add(const Duration(hours: 1)));
      await local.close();
      local = AppDatabase(NativeDatabase(file));
      data = await LocalJourneyRepository(local).load();
      expect(data.puffTimes, [start.add(const Duration(hours: 1)).toUtc()]);
    } finally {
      await local.close();
      await directory.delete(recursive: true);
    }
  });

  test(
    'fresh installation has no profile and notifications are disabled',
    () async {
      final data = await repository.load();
      expect(data.profile, isNull);
      expect(data.days, isEmpty);
      expect(data.settings.notificationsEnabled, isFalse);
      expect(data.settings.locale, 'pt_BR');
      expect(
        (await db.customSelect('PRAGMA user_version').getSingle()).read<int>(
          'user_version',
        ),
        10,
      );
    },
  );
  test('onboarding completion saves a validated profile once', () async {
    await repository.completeOnboarding(reduceInput, start);
    await repository.completeOnboarding(quitInput, start);
    final profile = (await repository.load()).profile!;
    expect(profile.onboardingCompleted, isTrue);
    expect(profile.goalType, GoalType.reduce);
    expect(profile.estimatedPuffsPerDay, 200);
    expect(profile.estimatedSpendCents, 9000);
    expect(profile.dailySpend, 3);
    expect(profile.reduceTargetPerDay, 160);
    expect(profile.quitStartDate, isNull);
  });
  test('invalid onboarding does not partially persist anything', () async {
    await expectLater(
      repository.completeOnboarding(
        const OnboardingInput(
          goal: GoalType.reduce,
          puffs: 200,
          spendCents: -1,
          period: SpendPeriod.monthly,
          reduceTarget: 160,
        ),
        start,
      ),
      throwsArgumentError,
    );
    expect((await repository.load()).profile, isNull);
    expect((await repository.load()).sessions, isEmpty);
  });
  test(
    'rapid increments are atomic and undo only affects the last puff',
    () async {
      await repository.completeOnboarding(reduceInput, start);
      await Future.wait(
        List.generate(
          10,
          (i) => repository.recordPuff(start.add(Duration(seconds: i))),
        ),
      );
      expect((await repository.load()).day(start)!.puffCount, 10);
      await repository.undoLastPuff(start.add(const Duration(minutes: 1)));
      await repository.undoLastPuff(start.add(const Duration(minutes: 2)));
      expect((await repository.load()).day(start)!.puffCount, 9);
      expect((await repository.load()).undoableDay, isNull);
    },
  );
  test(
    'undo first puff restores unknown rather than inventing a zero day',
    () async {
      await repository.completeOnboarding(reduceInput, start);
      await repository.recordPuff(start);
      await repository.undoLastPuff(start);
      final day = (await repository.load()).day(start)!;
      expect(day.puffCount, 0);
      expect(day.consumptionRecorded, isFalse);
      expect(day.completedGoal, isFalse);
    },
  );
  test('a confirmed zero day counts only after the day ends', () async {
    await repository.completeOnboarding(reduceInput, start);
    await repository.confirmToday(start);
    final data = await repository.load();
    expect(data.day(start)!.puffCount, 0);
    expect(ProgressCalculator.daysWithinTarget(data, start), 0);
    expect(
      ProgressCalculator.daysWithinTarget(
        data,
        start.add(const Duration(days: 1)),
      ),
      1,
    );
  });
  test('exceeding target and undo recompute completedGoal', () async {
    await repository.completeOnboarding(
      const OnboardingInput(
        goal: GoalType.reduce,
        puffs: 3,
        spendCents: 100,
        period: SpendPeriod.weekly,
        reduceTarget: 2,
      ),
      start,
    );
    for (var i = 0; i < 3; i++) {
      await repository.recordPuff(start.add(Duration(seconds: i)));
    }
    expect((await repository.load()).day(start)!.completedGoal, isFalse);
    await repository.undoLastPuff(start);
    expect((await repository.load()).day(start)!.completedGoal, isTrue);
  });
  test(
    'day rollover does not merge counters and undo retains original date',
    () async {
      final late = DateTime(2026, 10, 10, 23, 59);
      final next = DateTime(2026, 10, 11, 0, 1);
      await repository.completeOnboarding(reduceInput, start);
      await repository.recordPuff(late);
      await repository.completeCraving(next, 'next-day');
      await repository.undoLastPuff(next);
      var data = await repository.load();
      expect(data.day(late)!.puffCount, 0);
      expect(data.day(next)!.puffCount, 0);
      expect(data.day(next)!.cravingsHandled, 1);
      await repository.recordPuff(next);
      data = await repository.load();
      expect(data.day(late)!.puffCount, 0);
      expect(data.day(next)!.puffCount, 1);
    },
  );
  test(
    'craving completion is idempotent and does not confirm consumption',
    () async {
      await repository.completeOnboarding(reduceInput, start);
      await Future.wait([
        repository.completeCraving(start, 'pause-1'),
        repository.completeCraving(start, 'pause-1'),
      ]);
      await repository.completeCraving(start, 'pause-2');
      final day = (await repository.load()).day(start)!;
      expect(day.cravingsHandled, 2);
      expect(day.consumptionRecorded, isFalse);
    },
  );
  test(
    'relapse saves date/time, preserves history and starts a new sequence',
    () async {
      await repository.completeOnboarding(quitInput, start);
      final relapse = start.add(const Duration(days: 3));
      await repository.recordPuff(relapse);
      final data = await repository.load();
      expect(data.sessions, hasLength(2));
      expect(data.sessions.first.endedAt!.isAtSameMomentAs(relapse), isTrue);
      expect(data.activeSession!.startedAt.isAtSameMomentAs(relapse), isTrue);
      expect(
        ProgressCalculator.longestQuitTime(data, relapse),
        const Duration(days: 3),
      );
      expect(data.profile!.quitStartDate!.isAtSameMomentAs(start), isTrue);
      expect(data.day(relapse)!.puffCount, 1);
    },
  );
  test(
    'undo accidental relapse restores the previous sequence and counter',
    () async {
      await repository.completeOnboarding(quitInput, start);
      final relapse = start.add(const Duration(days: 3));
      await repository.recordPuff(relapse);
      await repository.undoLastPuff(relapse.add(const Duration(minutes: 1)));
      final data = await repository.load();
      expect(data.sessions, hasLength(1));
      expect(data.activeSession!.startedAt.isAtSameMomentAs(start), isTrue);
      expect(data.day(relapse)!.puffCount, 0);
    },
  );
  test('use before a scheduled start leaves that start unchanged', () async {
    final future = start.add(const Duration(days: 2));
    await repository.completeOnboarding(
      OnboardingInput(
        goal: GoalType.quit,
        puffs: 200,
        spendCents: 9000,
        period: SpendPeriod.monthly,
        quitDate: future,
      ),
      start,
    );
    await repository.recordPuff(start);
    final data = await repository.load();
    expect(data.sessions, hasLength(1));
    expect(data.activeSession!.startedAt.isAtSameMomentAs(future), isTrue);
    expect(ProgressCalculator.quitTime(data, start), Duration.zero);
  });
  test(
    'profile, progress, sessions and undo survive closing a disk database',
    () async {
      // This case owns a file database instead of the default in-memory one.
      await db.close();
      final directory = await Directory.systemTemp.createTemp('desvape-test-');
      final file = File('${directory.path}/test.sqlite');
      final first = AppDatabase(NativeDatabase(file));
      final firstRepo = LocalJourneyRepository(first);
      await firstRepo.completeOnboarding(quitInput, start);
      await firstRepo.recordPuff(start.add(const Duration(days: 1)));
      await firstRepo.completeCraving(start, 'persisted-pause');
      await first.close();
      final second = AppDatabase(NativeDatabase(file));
      try {
        final repo = LocalJourneyRepository(second);
        final data = await repo.load();
        expect(data.profile!.onboardingCompleted, isTrue);
        expect(data.sessions, hasLength(2));
        expect(data.undoableDay!.puffCount, 1);
        expect(data.day(start)!.cravingsHandled, 1);
        await repo.undoLastPuff(start.add(const Duration(days: 2)));
        expect((await repo.load()).sessions, hasLength(1));
      } finally {
        await second.close();
        await directory.delete(recursive: true);
      }
    },
  );
}
