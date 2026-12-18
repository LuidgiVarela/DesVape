import 'dart:io';
import 'dart:typed_data';

import 'package:desvape/core/database/app_database.dart';
import 'package:desvape/features/account/data/erase_local_account.dart';
import 'package:desvape/features/context/data/context_repository.dart';
import 'package:desvape/features/context/domain/quick_context.dart';
import 'package:desvape/features/journey/data/local_journey_repository.dart';
import 'package:drift/native.dart';
import 'package:test/test.dart';

import '../support/fixtures.dart';

void main() {
  test(
    'erases one account and preserves another account on the device',
    () async {
      final dir = await Directory.systemTemp.createTemp('erase-account');
      final file = File('${dir.path}/account.db');
      final otherFile = File('${dir.path}/other-account.db');
      var db = AppDatabase(NativeDatabase(otherFile));
      addTearDown(() async {
        await db.close();
        await dir.delete(recursive: true);
      });
      final other = LocalJourneyRepository(db);
      await other.completeOnboarding(quitInput, start);
      await other.recordPuff(start);
      await db.customStatement(
        "INSERT INTO account_profile_cache (id, display_name, photo) VALUES (1, 'Other account', X'040506')",
      );
      await db.close();
      db = AppDatabase(NativeDatabase(file));
      final repo = LocalJourneyRepository(db);
      await repo.completeOnboarding(reduceInput, start);
      await repo.recordPuff(start);
      await ContextRepository(db).start('pause', start, UrgeIntensity.strong);
      await db.customStatement(
        "UPDATE support_preferences SET reasons='[\"private\"]'",
      );
      await db.customStatement(
        "INSERT INTO account_profile_cache (id, display_name, photo) VALUES (1, 'Private', X'010203')",
      );
      await eraseLocalAccount(db);
      final data = await repo.load();
      expect(data.profile, isNull);
      expect(db.accountErased, isTrue);
      expect(
        await db.customSelect('SELECT * FROM account_profile_cache').get(),
        isEmpty,
      );
      expect((await ContextRepository(db).load()).pauses, isEmpty);
      expect(
        (await db.customSelect('SELECT * FROM puff_events').get()),
        isEmpty,
      );
      expect(
        (await db
                .customSelect('SELECT reasons FROM support_preferences')
                .getSingle())
            .read<String>('reasons'),
        '[]',
      );
      await expectLater(
        repo.completeOnboarding(reduceInput, start),
        throwsStateError,
      );
      await db.close();
      db = AppDatabase(NativeDatabase(file));
      final reopened = LocalJourneyRepository(db);
      expect((await reopened.load()).profile, isNull);
      await reopened.completeOnboarding(reduceInput, start);
      expect((await reopened.load()).profile, isNotNull);
      await db.close();
      db = AppDatabase(NativeDatabase(otherFile));
      expect((await LocalJourneyRepository(db).load()).profile, isNotNull);
      expect(
        await db.customSelect('SELECT * FROM puff_events').get(),
        hasLength(1),
      );
      expect(
        (await db
                .customSelect('SELECT photo FROM account_profile_cache')
                .getSingle())
            .read<Uint8List>('photo'),
        [4, 5, 6],
      );
    },
  );
}
