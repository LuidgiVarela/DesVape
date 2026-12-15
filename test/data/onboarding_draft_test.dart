import 'dart:io';

import 'package:desvape/core/database/app_database.dart';
import 'package:desvape/features/account/data/erase_local_account.dart';
import 'package:desvape/features/journey/data/local_journey_repository.dart';
import 'package:desvape/features/journey/domain/models.dart';
import 'package:desvape/features/onboarding/data/onboarding_draft.dart';
import 'package:drift/native.dart';
import 'package:test/test.dart';

import '../support/fixtures.dart';

void main() {
  test(
    'unfinished answers survive reopen and stay out of sync and other accounts',
    () async {
      final dir = await Directory.systemTemp.createTemp('desvape-intro-');
      final path = File('${dir.path}/local.sqlite');
      var db = AppDatabase(NativeDatabase(path));
      final other = AppDatabase(NativeDatabase.memory());
      try {
        final draft = OnboardingDraft()
          ..goal = GoalType.reduce
          ..puffs = '200'
          ..spend = '60,70'
          ..period = SpendPeriod.weekly
          ..target = '165'
          ..motivation = Motivation.money
          ..difficulty = Difficulty.stress
          ..attempts = Attempts.returning
          ..step = IntroStep.tools;
        await draft.save(db);
        expect(
          await db.customSelect('SELECT * FROM journey_changes').get(),
          isEmpty,
        );
        expect((await OnboardingDraft.load(other)).step, IntroStep.welcome);
        await db.close();
        db = AppDatabase(NativeDatabase(path));
        final resumed = await OnboardingDraft.load(db);
        expect(resumed.step, IntroStep.tools);
        expect(resumed.limit, 165);
        expect(resumed.spendCents, 6070);
        expect(resumed.period, SpendPeriod.weekly);
        expect(resumed.difficulty, Difficulty.stress);
        expect(resumed.motivation, Motivation.money);
        expect(resumed.attempts, Attempts.returning);
        await LocalJourneyRepository(db).completeOnboarding(reduceInput, start);
        await draft.save(db);
        expect(
          await db.customSelect('SELECT * FROM onboarding_draft').get(),
          isEmpty,
        );
        await draft.save(other);
        await eraseLocalAccount(other);
        await draft.save(other);
        expect(
          await other.customSelect('SELECT * FROM onboarding_draft').get(),
          isEmpty,
        );
      } finally {
        await db.close();
        await other.close();
        await dir.delete(recursive: true);
      }
    },
  );
  test(
    'version 10 upgrade keeps completed profile and recorded consumption',
    () async {
      final dir = await Directory.systemTemp.createTemp('desvape-v10-');
      final path = File('${dir.path}/old.sqlite');
      var db = AppDatabase(NativeDatabase(path));
      try {
        final repo = LocalJourneyRepository(db);
        await repo.completeOnboarding(reduceInput, start);
        await repo.recordPuff(start);
        await db.customStatement('DROP TRIGGER finish_onboarding');
        await db.customStatement('DROP TABLE onboarding_draft');
        await db.customStatement('PRAGMA user_version=10');
        await db.close();
        db = AppDatabase(NativeDatabase(path));
        final data = await LocalJourneyRepository(db).load();
        expect(data.profile!.onboardingCompleted, isTrue);
        expect(data.day(start)!.puffCount, 1);
        expect((await OnboardingDraft.load(db)).step, IntroStep.welcome);
      } finally {
        await db.close();
        await dir.delete(recursive: true);
      }
    },
  );
}
