import 'package:desvape/app/app_router.dart';
import 'package:desvape/app/desvape_app.dart';
import 'package:desvape/core/database/app_database.dart';
import 'package:desvape/core/notifications/local_notifications.dart';
import 'package:desvape/features/journey/data/local_journey_repository.dart';
import 'package:desvape/features/journey/domain/models.dart';
import 'package:desvape/features/journey/presentation/journey_controller.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fixtures.dart';

class Harness {
  Harness(this.container, this.repository, this.now);
  final ProviderContainer container;
  final LocalJourneyRepository repository;
  final ValueNotifier<DateTime> now;
}

Future<Harness> startApp(
  WidgetTester tester, {
  OnboardingInput? profile,
}) async {
  final db = AppDatabase(NativeDatabase.memory());
  final repository = LocalJourneyRepository(db);
  final now = ValueNotifier(start);
  final container = ProviderContainer(
    overrides: [
      journeyRepositoryProvider.overrideWithValue(repository),
      clockProvider.overrideWithValue(() => now.value),
      localNotificationsProvider.overrideWith(
        (ref) => throw StateError('Unexpected notification initialization'),
      ),
    ],
  );
  await tester.runAsync(() async {
    if (profile != null) {
      await repository.completeOnboarding(profile, now.value);
    }
    await container.read(journeyProvider.future);
  });
  await tester.pumpWidget(
    UncontrolledProviderScope(container: container, child: const DesVapeApp()),
  );
  await tester.pumpAndSettle();
  addTearDown(() async {
    await tester.pumpWidget(const SizedBox.shrink());
    container.dispose();
    now.dispose();
    await db.close();
  });
  return Harness(container, repository, now);
}

Future<void> tapVisible(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.runAsync(() async {
    await tester.tap(finder);
    await Future<void>.delayed(const Duration(milliseconds: 20));
  });
  await tester.pumpAndSettle();
}

Future<void> fillConsumption(WidgetTester tester) async {
  await tester.enterText(find.byKey(const Key('estimatedPuffs')), '200');
  await tester.enterText(find.byKey(const Key('estimatedSpend')), '90,50');
  await tapVisible(tester, find.byKey(const Key('onboardingNext')));
}

void main() {
  testWidgets('completes reduce onboarding and navigates to functional Home', (
    tester,
  ) async {
    final harness = await startApp(tester);
    expect(find.text('Seu ritmo. Seu progresso.'), findsOneWidget);
    await tapVisible(tester, find.byKey(const Key('onboardingNext')));
    await tapVisible(tester, find.text('Quero reduzir'));
    await tapVisible(tester, find.byKey(const Key('onboardingNext')));
    await fillConsumption(tester);
    expect(
      tester
          .widget<TextFormField>(find.byKey(const Key('reduceTarget')))
          .controller!
          .text,
      '160',
    );
    await tester.enterText(find.byKey(const Key('reduceTarget')), '120');
    await tapVisible(tester, find.byKey(const Key('onboardingNext')));
    expect(find.text('Seu ponto de partida'), findsOneWidget);
    await tapVisible(tester, find.byKey(const Key('finishOnboarding')));
    expect(find.text('Hoje, no seu ritmo'), findsOneWidget);
    expect(find.text('0 / 120 puffs'), findsOneWidget);
    final profile = harness.container
        .read(journeyProvider)
        .requireValue
        .profile!;
    expect(profile.estimatedSpendCents, 9050);
    expect(profile.onboardingCompleted, isTrue);
  });

  testWidgets(
    'quit now is committed at completion and a relapse can be undone',
    (tester) async {
      final harness = await startApp(tester);
      await tapVisible(tester, find.byKey(const Key('onboardingNext')));
      await tapVisible(tester, find.text('Quero parar'));
      await tapVisible(tester, find.byKey(const Key('onboardingNext')));
      await fillConsumption(tester);
      await tapVisible(tester, find.byKey(const Key('onboardingNext')));
      harness.now.value = start.add(const Duration(minutes: 5));
      await tapVisible(tester, find.byKey(const Key('finishOnboarding')));
      expect(
        harness.container
            .read(journeyProvider)
            .requireValue
            .profile!
            .quitStartDate!
            .isAtSameMomentAs(harness.now.value),
        isTrue,
      );
      harness.now.value = harness.now.value.add(const Duration(days: 2));
      await tester.pump(const Duration(seconds: 1));
      await tapVisible(tester, find.byKey(const Key('recordPuff')));
      expect(find.textContaining('Isso não apaga'), findsOneWidget);
      await tapVisible(tester, find.text('Registrar e recomeçar'));
      expect(
        harness.container.read(journeyProvider).requireValue.sessions,
        hasLength(2),
      );
      await tapVisible(tester, find.byKey(const Key('undoPuff')));
      expect(
        harness.container.read(journeyProvider).requireValue.sessions,
        hasLength(1),
      );
    },
  );

  testWidgets('validates consumption and keeps user on the same step', (
    tester,
  ) async {
    await startApp(tester);
    await tapVisible(tester, find.byKey(const Key('onboardingNext')));
    await tapVisible(tester, find.text('Quero reduzir'));
    await tapVisible(tester, find.byKey(const Key('onboardingNext')));
    await tapVisible(tester, find.byKey(const Key('onboardingNext')));
    expect(find.byKey(const Key('estimatedPuffs')), findsOneWidget);
    expect(
      find.text('Informe um número inteiro entre 1 e 100.000.'),
      findsOneWidget,
    );
    expect(find.byType(NavigationBar), findsNothing);
  });

  testWidgets('saved profile skips onboarding; records and undoes a puff', (
    tester,
  ) async {
    await startApp(tester, profile: reduceInput);
    expect(find.text('Hoje, no seu ritmo'), findsOneWidget);
    await tapVisible(tester, find.byKey(const Key('recordPuff')));
    await tester.scrollUntilVisible(find.text('1 / 160 puffs'), -300);
    expect(find.text('1 / 160 puffs'), findsOneWidget);
    await tapVisible(tester, find.byKey(const Key('undoPuff')));
    await tester.scrollUntilVisible(find.text('0 / 160 puffs'), -300);
    expect(find.text('0 / 160 puffs'), findsOneWidget);
  });

  testWidgets('main tabs and unknown route retain a way back', (tester) async {
    final harness = await startApp(tester, profile: reduceInput);
    for (final destination in [
      ('Progresso', 'Últimos 7 dias', 1),
      ('Perfil', 'Do seu jeito', 2),
      ('Hoje', 'Hoje, no seu ritmo', 0),
    ]) {
      await tapVisible(
        tester,
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text(destination.$1),
        ),
      );
      expect(find.text(destination.$2), findsOneWidget);
      expect(
        tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
        destination.$3,
      );
    }
    harness.container.read(appRouterProvider).go('/inexistente');
    await tester.pumpAndSettle();
    expect(find.text('Página não encontrada'), findsOneWidget);
    await tapVisible(tester, find.text('Ir para Hoje'));
    expect(find.text('Hoje, no seu ritmo'), findsOneWidget);
  });

  testWidgets('craving only counts after 60 seconds and explicit completion', (
    tester,
  ) async {
    final harness = await startApp(tester, profile: reduceInput);
    harness.container.read(appRouterProvider).push('/vontade');
    await tester.pumpAndSettle();
    final done = find.descendant(
      of: find.byKey(const Key('completeCraving')),
      matching: find.byType(FilledButton),
    );
    await tester.ensureVisible(done);
    expect(tester.widget<FilledButton>(done).onPressed, isNull);
    harness.now.value = start.add(const Duration(seconds: 60));
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    await tapVisible(tester, done);
    expect(
      harness.container
          .read(journeyProvider)
          .requireValue
          .day(harness.now.value)!
          .cravingsHandled,
      1,
    );
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(
      find.text('Você deu espaço a essa pausa. Um passo de cada vez.'),
      findsOneWidget,
    );
  });

  testWidgets('leaving a pause early does not create a completed craving', (
    tester,
  ) async {
    final harness = await startApp(tester, profile: reduceInput);
    harness.container.read(appRouterProvider).push('/vontade');
    await tester.pumpAndSettle();
    await tapVisible(tester, find.text('Voltar sem registrar'));
    expect(harness.container.read(journeyProvider).requireValue.days, isEmpty);
  });

  testWidgets('home tolerates narrow screens and larger text', (tester) async {
    tester.view.physicalSize = const Size(320, 700);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await startApp(tester, profile: reduceInput);
    await tester.scrollUntilVisible(find.text('Estou com vontade agora'), 200);
    expect(tester.takeException(), isNull);
  });
}
