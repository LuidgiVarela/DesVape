import 'package:desvape/core/database/app_database.dart';
import 'package:desvape/features/journey/data/demo_journey_repository.dart';
import 'package:desvape/features/journey/domain/models.dart';
import 'package:drift/native.dart';
import 'package:test/test.dart';

void main() {
  test(
    'demo seeds once with consistent daily/event counts and an active sequence',
    () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final repo = DemoJourneyRepository(db);
      final snapshot = await repo.load();
      expect(snapshot.days.length, 28);
      expect(snapshot.profile!.onboardingCompleted, isTrue);
      expect(snapshot.activeSession, isNotNull);
      expect(snapshot.settings.displayName, 'Alex');
      for (final day in snapshot.days) {
        expect(
          snapshot.puffTimes.where((at) => dayKey(at) == day.date).length,
          day.puffCount,
        );
      }
      expect(
        snapshot.puffTimes.every(
          (at) => !at.isAfter(snapshot.activeSession!.startedAt),
        ),
        isTrue,
      );
      final again = await repo.load();
      expect(again.puffTimes.length, snapshot.puffTimes.length);
      expect(again.days.length, 28);
    },
  );
}
