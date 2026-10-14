import 'dart:io';

import 'package:desvape/core/database/app_database.dart';
import 'package:desvape/features/context/data/context_repository.dart';
import 'package:desvape/features/context/domain/quick_context.dart';
import 'package:desvape/features/journey/data/local_journey_repository.dart';
import 'package:drift/native.dart';
import 'package:test/test.dart';

import '../support/fixtures.dart';

void main() {
  late AppDatabase db;
  late ContextRepository context;
  late LocalJourneyRepository journey;
  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    context = ContextRepository(db);
    journey = LocalJourneyRepository(db);
    await journey.completeOnboarding(reduceInput, start);
  });
  tearDown(() async => db.close());
  test(
    'before/after, multiple activities, skip, and idempotent confirmation',
    () async {
      await context.start('pause', start, UrgeIntensity.strong);
      await context.start('pause', start, UrgeIntensity.light);
      await context.activity('pause', 'paths', start);
      await context.activity('pause', 'breathing', start);
      await context.finish(
        'pause',
        start.add(const Duration(minutes: 3)),
        UrgeIntensity.medium,
      );
      var row = (await context.find('pause'))!;
      expect(row.before, UrgeIntensity.strong);
      expect(row.improved, isTrue);
      expect(row.activities, ['paths', 'breathing']);
      expect(row.handled, isFalse);
      await journey.completeCraving(start, 'pause');
      await journey.completeCraving(start, 'pause');
      row = (await context.find('pause'))!;
      expect(row.handled, isTrue);
      expect((await journey.load()).day(start)!.cravingsHandled, 1);
      await context.start('skipped', start, null);
      await context.finish('skipped', start, null);
      expect((await context.find('skipped'))!.paired, isFalse);
      expect((await context.find('skipped'))!.handled, isFalse);
    },
  );
  test(
    'trigger binds exact puff; skipping is null; undo removes its context',
    () async {
      await journey.recordPuff(start);
      final first = (await context.latestPuffId())!;
      await context.trigger(first, PuffTrigger.boredom);
      await journey.recordPuff(start);
      final second = (await context.latestPuffId())!;
      await context.trigger(second, null);
      expect(
        (await context.load()).triggers.single.trigger,
        PuffTrigger.boredom,
      );
      await context.trigger(second, PuffTrigger.stress);
      await journey.undoLastPuff(start);
      expect(
        (await context.load()).triggers.single.trigger,
        PuffTrigger.boredom,
      );
      await context.trigger(second, PuffTrigger.other);
      expect((await context.load()).triggers.length, 1);
    },
  );
  test('v7 upgrade preserves puffs and settings; old events have no invented trigger', () async {
    final dir = await Directory.systemTemp.createTemp('desvape-context-');
    final file = File('${dir.path}/v7.sqlite');
    var local = AppDatabase(NativeDatabase(file));
    try {
      final repo = LocalJourneyRepository(local);
      await repo.completeOnboarding(reduceInput, start);
      await repo.recordPuff(start);
      await local.customStatement('DROP TABLE craving_context');
      await local.customStatement(
        'ALTER TABLE puff_events DROP COLUMN trigger',
      );
      await local.customStatement(
        'ALTER TABLE puff_events DROP COLUMN context',
      );
      await local.customStatement('PRAGMA user_version = 7');
      await local.close();
      local = AppDatabase(NativeDatabase(file));
      expect(
        (await LocalJourneyRepository(local).load()).day(start)!.puffCount,
        1,
      );
      expect((await ContextRepository(local).load()).triggers, isEmpty);
      expect((await ContextRepository(local).load()).pauses, isEmpty);
      await ContextRepository(local)
          .start('persistent', start, UrgeIntensity.medium);
      await local.close();
      local = AppDatabase(NativeDatabase(file));
      expect(
        (await ContextRepository(local).find('persistent'))!.before,
        UrgeIntensity.medium,
      );
    } finally {
      await local.close();
      await dir.delete(recursive: true);
    }
  });
}
