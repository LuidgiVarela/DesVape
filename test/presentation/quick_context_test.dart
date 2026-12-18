import 'package:desvape/core/l10n/generated/app_localizations.dart';
import 'package:desvape/core/database/app_database.dart';
import 'package:desvape/features/context/data/context_repository.dart';
import 'package:desvape/features/context/domain/quick_context.dart';
import 'package:desvape/features/context/presentation/context_providers.dart';
import 'package:desvape/features/context/presentation/quick_context_ui.dart';
import 'package:desvape/features/distractions/domain/activity_session.dart';
import 'package:desvape/features/journey/data/local_journey_repository.dart';
import 'package:desvape/features/journey/presentation/journey_controller.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fixtures.dart';

void main() {
  for (final handled in [false, true]) {
    testWidgets('after choice only counts explicit confirmation: $handled', (
      tester,
    ) async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final repo = ContextRepository(db), journey = LocalJourneyRepository(db);
      await journey.completeOnboarding(reduceInput, start);
      await repo.start('pause', start, UrgeIntensity.strong);
      UrgeResult? result;
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            contextRepositoryProvider.overrideWithValue(repo),
            clockProvider.overrideWithValue(
              () => start.add(const Duration(minutes: 2)),
            ),
          ],
          child: MaterialApp(
            locale: const Locale('pt', 'BR'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: SingleChildScrollView(
                child: AfterIntensityCheckIn(
                  id: 'pause',
                  activity: 'breathing',
                  onAnswer: (answer) async {
                    result = answer;
                    if (answer == UrgeResult.passed) {
                      await journey.completeCraving(start, 'pause');
                    }
                  },
                ),
              ),
            ),
          ),
        ),
      );
      if (handled) await tester.tap(find.byKey(const Key('cravingPassed')));
      await tester.tap(find.byKey(const Key('after-medium')));
      await tester.pumpAndSettle();
      expect(result, handled ? UrgeResult.passed : UrgeResult.reduced);
      expect((await repo.find('pause'))!.after, UrgeIntensity.medium);
      expect((await repo.find('pause'))!.handled, handled);
      expect(
        (await journey.load()).day(start)?.cravingsHandled ?? 0,
        handled ? 1 : 0,
      );
      expect(find.byType(TextField), findsNothing);
    });
  }
  testWidgets('trigger one tap saves and closes; skip keeps puff', (
    tester,
  ) async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final repo = ContextRepository(db), journey = LocalJourneyRepository(db);
    await journey.completeOnboarding(reduceInput, start);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [contextRepositoryProvider.overrideWithValue(repo)],
        child: MaterialApp(
          locale: const Locale('pt', 'BR'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: Consumer(
              builder: (context, ref, _) => TextButton(
                onPressed: () async {
                  await journey.recordPuff(start);
                  if (context.mounted) await askPuffTrigger(context, ref);
                },
                child: const Text('Registrar'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Registrar'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('trigger-boredom')));
    await tester.pumpAndSettle();
    expect(find.byType(BottomSheet), findsNothing);
    expect((await repo.load()).triggers.single.trigger, PuffTrigger.boredom);
    await tester.tap(find.text('Registrar'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('skipTrigger')));
    await tester.pumpAndSettle();
    expect((await journey.load()).day(start)!.puffCount, 2);
    expect((await repo.load()).triggers.length, 1);
  });
}
