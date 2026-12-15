import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:desvape/core/database/app_database.dart';
import 'package:desvape/features/account/data/erase_local_account.dart';
import 'package:desvape/features/account/domain/account_repository.dart';
import 'package:desvape/features/account/presentation/account_controller.dart';
import 'package:desvape/features/distractions/data/local_activity_repository.dart';
import 'package:desvape/features/distractions/domain/activity_session.dart';
import 'package:desvape/features/journey/data/journey_changes.dart';
import 'package:desvape/features/journey/data/journey_sync.dart';
import 'package:desvape/features/journey/data/local_journey_repository.dart';
import 'package:desvape/features/journey/domain/models.dart';
import 'package:desvape/features/journey/presentation/journey_controller.dart';
import 'package:desvape/features/journey/presentation/journey_sync_controller.dart';
import 'package:desvape/features/profile/data/support_preferences_repository.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:supabase_flutter/supabase_flutter.dart' show PostgrestException;
import 'package:test/test.dart';

import '../support/fixtures.dart';

class _Account extends AccountController {
  @override
  AccountSession build() => const AccountSession(id: 'a');
  void switchUser() => state = const AccountSession(id: 'b');
}

class StreamServer {
  final log = <Payload>[];
  final sent = <List<Payload>>[];
  bool loseReply = false;
  Future<Payload> exchange(String owner, int after, List<Payload> batch) async {
    expect(owner, 'a');
    expect(batch.length, lessThanOrEqualTo(100));
    sent.add(batch);
    for (final op in batch) {
      if (!log.any((e) => e['id'] == op['id'])) {
        log.add({...op, 'revision': log.length + 1});
      }
    }
    if (loseReply) throw const SocketException('offline');
    return {'head': log.length, 'changes': log.skip(after).take(100).toList()};
  }
}

void main() {
  // Each simulated device uses a separate executor and database.
  final warnDisabled = driftRuntimeOptions.dontWarnAboutMultipleDatabases;
  setUpAll(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = true);
  tearDownAll(
    () => driftRuntimeOptions.dontWarnAboutMultipleDatabases = warnDisabled,
  );
  late AppDatabase a, b;
  late LocalJourneyRepository left, right;
  late StreamServer server;
  late JourneySync one, two;
  setUp(() {
    a = AppDatabase(NativeDatabase.memory());
    b = AppDatabase(NativeDatabase.memory());
    server = StreamServer();
    one = JourneySync(a, 'a', server.exchange);
    two = JourneySync(b, 'a', server.exchange);
    left = LocalJourneyRepository(a);
    right = LocalJourneyRepository(b);
  });
  tearDown(() async {
    await a.close();
    await b.close();
  });

  test(
    'extended progress survives legacy rejection, replay and second install',
    () async {
      await one.setEnabled(true);
      await two.setEnabled(true);
      final games = LocalActivityRepository(a);
      for (final game in ActivityGame.values) {
        for (var i = 0; i < 15; i++) {
          await games.advance(game, i, 16, completed: i != 13);
        }
      }
      await games.startSession('offline', start);
      final legacy = JourneySync(a, 'a', (owner, after, batch) {
        if (batch.any((op) => op['kind'] == 'game')) {
          throw const PostgrestException(
            message: 'invalid_change',
            code: '22023',
          );
        }
        return server.exchange(owner, after, batch);
      });
      await legacy.run();
      expect(server.log.any((op) => op['kind'] == 'session'), isTrue);
      expect(server.log.any((op) => op['kind'] == 'game'), isFalse);
      await one.run();
      await one.run();
      await two.run();
      final restored = await LocalActivityRepository(b).load();
      for (final progress in restored.values) {
        expect(progress.current, 15);
        expect(progress.unlocked, 15);
        expect(progress.completed, hasLength(14));
        expect(progress.completed, isNot(contains(13)));
      }
    },
  );

  test(
    'Riverpod restores on login, uploads on edit and isolates the next login',
    () async {
      await one.setEnabled(true);
      await left.completeOnboarding(reduceInput, start);
      await one.run();
      await two.setEnabled(true);
      final account = _Account();
      final uploaded = Completer<void>();
      final scope = ProviderContainer(
        overrides: [
          accountProvider.overrideWith(() => account),
          localDatabaseProvider.overrideWith(
            (ref) => ref.watch(accountProvider).id == 'a' ? b : a,
          ),
          journeyExchangeProvider.overrideWithValue((
            owner,
            after,
            batch,
          ) async {
            final response = await server.exchange(owner, after, batch);
            if (batch.isNotEmpty && !uploaded.isCompleted) uploaded.complete();
            return response;
          }),
        ],
      );
      addTearDown(scope.dispose);
      final restored = Completer<void>();
      scope.listen(journeySyncProvider, (_, value) {
        if (value == JourneySyncStatus.synced && !restored.isCompleted) {
          restored.complete();
        }
      });
      await restored.future.timeout(const Duration(seconds: 4));
      expect(
        scope.read(journeyProvider).value!.profile!.goalType,
        GoalType.reduce,
      );
      await scope.read(journeyProvider.notifier).recordPuff();
      await uploaded.future.timeout(const Duration(seconds: 4));
      expect(server.log.last['kind'], 'puff');
      final sent = server.sent.length;
      account.switchUser();
      await scope.pump();
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(scope.read(journeySyncProvider), JourneySyncStatus.failed);
      expect(server.sent, hasLength(sent));
    },
  );

  test(
    'a remote completion cannot reopen an already confirmed undo slot',
    () async {
      await one.setEnabled(true);
      await left.completeOnboarding(reduceInput, start);
      await left.recordPuff(start);
      await left.confirmToday(start);
      await one.run();
      await two.setEnabled(true);
      await two.run();
      await right.completeCraving(start, 'pause');
      await two.run();
      await one.run();
      expect((await left.load()).undoableDay, isNull);
      await left.undoLastPuff(start);
      expect((await left.load()).day(start)!.puffCount, 1);
    },
  );

  test('a local write during pull joins the next batch and preserves confirmed zero', () async {
    await one.setEnabled(true);
    await left.completeOnboarding(reduceInput, start);
    await left.confirmToday(start);
    await one.run();
    await two.setEnabled(true);
    await two.run();
    await left.saveAppearance(AppAppearance.dark);
    await one.run();
    final sync = JourneySync(b, 'a', (owner, after, batch) async {
      final reply = await server.exchange(owner, after, batch);
      if (batch.isEmpty) await right.recordPuff(start);
      return reply;
    });
    await sync.run();
    await right.undoLastPuff(start);
    await two.run();
    await one.run();
    for (final repo in [left, right]) {
      final data = await repo.load();
      expect(data.day(start)!.puffCount, 0);
      expect(data.day(start)!.consumptionRecorded, true);
      expect(data.day(start)!.completedGoal, true);
      expect(data.settings.appearance, AppAppearance.dark);
    }
  });

  test('a future commitment survives pre-start records and undo without inventing a day', () async {
    final future = start.add(const Duration(days: 2));
    await left.completeOnboarding(
      OnboardingInput(
        goal: GoalType.quit,
        puffs: 25,
        spendCents: 2000,
        period: SpendPeriod.fortnightly,
        quitDate: future,
      ),
      start,
    );
    await one.setEnabled(true);
    await left.recordPuff(start);
    await one.run();
    await two.setEnabled(true);
    await two.run();
    expect((await right.load()).activeSession!.startedAt, future.toUtc());
    await right.undoLastPuff(start);
    await two.run();
    await one.run();
    final data = await left.load();
    expect(data.sessions, hasLength(1));
    expect(data.day(start)!.consumptionRecorded, false);
    expect(data.day(start)!.completedGoal, false);
  });

  test('legacy totals, actual timestamps, preferences and activity history round-trip privately', () async {
    await left.completeOnboarding(quitInput, start);
    await left.recordPuff(start);
    await a.customStatement('DELETE FROM puff_events');
    await left.recordPuff(start.add(const Duration(minutes: 1)));
    await left.completeCraving(start, 'sensitive-id');
    await left.saveAppearance(AppAppearance.dark);
    await left.savePersonalDetails('personal-name', 2);
    final support = SupportPreferencesRepository(a);
    await support.saveSound(false);
    await support.saveReasons(['private-reason']);
    final games = LocalActivityRepository(a);
    await games.startSession('sensitive-id', start);
    await games.saveResult('sensitive-id', UrgeResult.passed, start);
    await games.advance(ActivityGame.paths, 0, 12, completed: true);
    expect(await one.run(), false);
    expect(server.sent, isEmpty);
    await one.setEnabled(true);
    await one.run();
    expect(
      jsonEncode(server.log),
      isNot(matches('sensitive-id|personal-name|private-reason')),
    );
    await two.setEnabled(true);
    expect(await two.run(), true);
    final restored = await right.load();
    expect(restored.sessions, hasLength(3));
    expect(restored.day(start)!.puffCount, 2);
    expect(restored.puffTimes, hasLength(1));
    expect(restored.day(start)!.cravingsHandled, 1);
    expect(restored.settings.appearance, AppAppearance.dark);
    expect(restored.settings.avatarIndex, 2);
    expect((await SupportPreferencesRepository(b).load()).soundEnabled, false);
    expect(
      (await LocalActivityRepository(b).load())[ActivityGame.paths]!.completed,
      {0},
    );
    expect(
      (await b.customSelect('SELECT result FROM activity_sessions').getSingle())
          .data['result'],
      'passed',
    );
    await right.completeCraving(start, 'sensitive-id');
    await right.undoLastPuff(start);
    await two.run();
    await one.run();
    for (final repo in [left, right]) {
      final result = await repo.load();
      expect(result.day(start)!.puffCount, 1);
      expect(result.day(start)!.cravingsHandled, 1);
      expect(result.puffTimes, isEmpty);
      expect(result.sessions, hasLength(2));
      expect(result.activeSession!.startedAt, start.toUtc());
    }
  });

  test('simultaneous offline edits converge, including equal times and competing undo', () async {
    await one.setEnabled(true);
    await two.setEnabled(true);
    await left.completeOnboarding(quitInput, start);
    await right.completeOnboarding(reduceInput, start);
    await left.recordPuff(start);
    await right.recordPuff(start);
    await left.completeCraving(start, 'shared');
    await right.completeCraving(start, 'shared');
    await left.saveAppearance(AppAppearance.dark);
    await right.saveAppearance(AppAppearance.light);
    await one.run();
    await two.run();
    await one.run();
    for (final repo in [left, right]) {
      final data = await repo.load();
      expect(data.profile!.goalType, GoalType.quit);
      expect(data.day(start)!.puffCount, 2);
      expect(data.day(start)!.cravingsHandled, 1);
      expect(data.sessions, hasLength(3));
      expect(data.settings.appearance, AppAppearance.light);
      await repo.undoLastPuff(start);
    }
    await two.run();
    await one.run();
    await two.run();
    for (final repo in [left, right]) {
      final data = await repo.load();
      expect(data.day(start)!.puffCount, 1);
      expect(data.puffTimes, hasLength(1));
      expect(data.sessions, hasLength(2));
      expect(data.undoableDay, isNull);
    }
  });

  test(
    'disk outbox survives lost response, pause, restart and pagination',
    () async {
      final dir = await Directory.systemTemp.createTemp('journey-sync');
      final file = File('${dir.path}/private.db');
      var db = AppDatabase(NativeDatabase(file));
      try {
        final repo = LocalJourneyRepository(db);
        await repo.completeOnboarding(reduceInput, start);
        await db.customStatement('DROP TABLE journey_changes');
        await db.customStatement('DROP TABLE journey_sync_state');
        await db.customStatement('PRAGMA user_version=9');
        await db.close();
        db = AppDatabase(NativeDatabase(file));
        var sync = JourneySync(db, 'a', server.exchange);
        await sync.setEnabled(true);
        await sync.setEnabled(false);
        for (var i = 0; i < 101; i++) {
          await LocalJourneyRepository(db).recordPuff(start);
        }
        await sync.run();
        expect(server.sent, isEmpty);
        await sync.setEnabled(true);
        server.loseReply = true;
        await expectLater(sync.run(), throwsA(isA<SocketException>()));
        await db.close();
        db = AppDatabase(NativeDatabase(file));
        sync = JourneySync(db, 'a', server.exchange);
        server.loseReply = false;
        await Future.wait([sync.run(), sync.run()]);
        expect(server.sent.first, server.sent[1]);
        expect(server.log, hasLength(102));
        await two.setEnabled(true);
        await two.run();
        expect((await right.load()).day(start)!.puffCount, 101);
        expect(await two.run(), false);
        expect(server.sent.last, isEmpty);
      } finally {
        await db.close();
        await dir.delete(recursive: true);
      }
    },
  );

  test('account switch and account deletion reject stale replies', () async {
    await one.setEnabled(true);
    await expectLater(
      JourneySync(a, 'b', server.exchange).run(),
      throwsStateError,
    );
    expect(server.sent, isEmpty);
    for (final deleting in [false, true]) {
      final gate = Completer<Payload>(), sent = Completer<void>();
      final sync = JourneySync(a, 'a', (owner, after, batch) {
        sent.complete();
        return gate.future;
      });
      final task = sync.run();
      await sent.future;
      if (deleting) {
        await eraseLocalAccount(a);
      } else {
        sync.close();
      }
      gate.complete({
        'head': 1,
        'changes': [
          {
            'revision': 1,
            'id': 'op',
            'kind': 'avatar',
            'data': {'avatar': 2},
          },
        ],
      });
      await expectLater(task, throwsStateError);
      expect((await left.load()).settings.avatarIndex, 0);
      expect(
        await a.customSelect('SELECT * FROM journey_changes').get(),
        isEmpty,
      );
    }
    expect(
      await a.customSelect('SELECT * FROM journey_sync_state').get(),
      isEmpty,
    );
  });

  test(
    'invalid page and failed transaction leave cursor and domain unchanged',
    () async {
      await one.setEnabled(true);
      await left.completeOnboarding(reduceInput, start);
      await one.run();
      await a.customStatement(
        """CREATE TRIGGER fail_outbox BEFORE INSERT ON journey_changes
      BEGIN SELECT RAISE(ABORT,'fail'); END""",
      );
      await expectLater(left.recordPuff(start), throwsA(anything));
      expect((await left.load()).puffTimes, isEmpty);
      final sync = JourneySync(
        a,
        'a',
        (owner, after, batch) async => {
          'head': 2,
          'changes': [
            {'revision': 3},
          ],
        },
      );
      await expectLater(sync.run(), throwsFormatException);
      expect(
        (await a
                .customSelect('SELECT cursor FROM journey_sync_state')
                .getSingle())
            .data['cursor'],
        1,
      );
    },
  );
}
