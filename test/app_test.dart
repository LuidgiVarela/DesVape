import 'package:desvape/app/app_router.dart';
import 'package:desvape/app/desvape_app.dart';
import 'package:desvape/core/database/app_database.dart';
import 'package:desvape/core/notifications/local_notifications.dart';
import 'package:desvape/features/journey/data/local_journey_repository.dart';
import 'package:desvape/features/gamification/presentation/recovery_rewards.dart';
import 'package:desvape/features/journey/domain/models.dart';
import 'package:desvape/features/journey/presentation/journey_controller.dart';
import 'package:desvape/features/craving/presentation/block_fit_puzzle.dart';
import 'package:desvape/features/craving/presentation/memory_puzzle.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:desvape/core/l10n/app_language.dart';

import 'support/fixtures.dart';

import 'package:desvape/features/account/presentation/account_controller.dart';
import 'package:desvape/features/profile/presentation/account_profile_controller.dart';
import 'package:desvape/features/account/domain/account_repository.dart';
import 'package:desvape/features/plans/presentation/subscription_controller.dart';

class Harness {
  Harness(this.container, this.repository, this.now);
  final ProviderContainer container;
  final LocalJourneyRepository repository;
  final ValueNotifier<DateTime> now;
}

Future<Harness> startApp(
  WidgetTester tester, {
  OnboardingInput? profile,
  bool guest = true,
  bool previewAccess = true,
  AccountRepository? accountRepository,
  SharedPreferences? appPreferences,
  List<Locale> deviceLocales = const [Locale('pt', 'BR')],
  RecoveryRewards? rewards,
}) async {
  tester.platformDispatcher.localesTestValue = deviceLocales;
  final db = AppDatabase(NativeDatabase.memory());
  final repository = LocalJourneyRepository(db);
  final now = ValueNotifier(start);
  final container = ProviderContainer(
    overrides: [
      journeyRepositoryProvider.overrideWithValue(repository),
      localDatabaseProvider.overrideWithValue(db),
      allowGuestProvider.overrideWithValue(true),
      accountRepositoryProvider.overrideWithValue(accountRepository),
      if (appPreferences != null)
        appPreferencesProvider.overrideWithValue(appPreferences),
      if (rewards != null) recoveryRewardsProvider.overrideWithValue(rewards),
      clockProvider.overrideWithValue(() => now.value),
      localNotificationsProvider.overrideWith(
        (ref) => throw StateError('Unexpected notification initialization'),
      ),
    ],
  );
  if (guest) container.read(accountProvider.notifier).enterGuest();
  await tester.runAsync(() async {
    if (profile != null) {
      await repository.completeOnboarding(profile, now.value);
    }
    await container.read(journeyProvider.future);
    await container.read(accountProfileProvider.future);
    if (previewAccess) {
      container.read(subscriptionProvider.notifier).allowDevelopmentPreview();
    }
  });
  await tester.pumpWidget(
    UncontrolledProviderScope(container: container, child: const DesVapeApp()),
  );
  await settleWithIo(tester);
  addTearDown(() async {
    await tester.pumpWidget(const SizedBox.shrink());
    container.dispose();
    now.dispose();
    await db.close();
  });
  return Harness(container, repository, now);
}

Future<void> tapVisible(WidgetTester tester, Finder finder) async {
  // Legacy flow tests skip optional collection; quick-context tests exercise it.
  await skipOptionalContext(tester);
  await revealControl(tester, finder);
  await tester.runAsync(() => tester.tap(finder));
  await settleWithIo(tester);
  await skipOptionalContext(tester);
}

Future<void> revealControl(WidgetTester tester, Finder finder) async {
  if (finder.evaluate().isEmpty) {
    final scrollable = find
        .byWidgetPredicate(
          (widget) =>
              widget is Scrollable &&
              widget.axisDirection == AxisDirection.down &&
              widget.physics is! NeverScrollableScrollPhysics,
        )
        .hitTestable()
        .first;
    await tester.scrollUntilVisible(finder, 200, scrollable: scrollable);
  }
  await tester.ensureVisible(finder);
  await settleWithIo(tester);
}

Future<void> settleWithIo(WidgetTester tester) async {
  for (var frame = 0; frame < 120; frame++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 10)),
    );
    await tester.pump(const Duration(milliseconds: 50));
    if (!tester.binding.hasScheduledFrame) return;
  }
  fail('Widget frames did not settle while processing local I/O');
}

Future<void> waitForControl(WidgetTester tester, Finder finder) async {
  // Game timers run on the test clock. Drift also needs turns on the real loop.
  for (var attempt = 0; attempt < 40 && finder.evaluate().isEmpty; attempt++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 10)),
    );
    await tester.pump(const Duration(milliseconds: 50));
  }
  expect(finder, findsOneWidget);
}

Future<void> skipOptionalContext(WidgetTester tester) async {
  for (final key in ['skipIntensityBefore', 'skipTrigger']) {
    final button = find.byKey(Key(key));
    if (button.evaluate().isNotEmpty) {
      await tester.ensureVisible(button);
      await tester.runAsync(() => tester.tap(button));
      await settleWithIo(tester);
    }
  }
}

Future<void> confirmCraving(WidgetTester tester) async {
  await tapVisible(tester, find.byKey(const Key('cravingPassed')));
  await tapVisible(tester, find.byKey(const Key('after-light')));
}

Future<void> nextIntroSteps(WidgetTester tester, int count) async {
  for (var i = 0; i < count; i++) {
    await tapVisible(tester, find.byKey(const Key('onboardingNext')));
  }
}

Future<void> fillConsumption(WidgetTester tester) async {
  await nextIntroSteps(tester, 1);
  await tester.enterText(find.byKey(const Key('estimatedPuffs')), '200');
  await tapVisible(tester, find.byKey(const Key('optionalSpend')));
  await tester.enterText(find.byKey(const Key('estimatedSpend')), '90,50');
  await nextIntroSteps(tester, 3);
}

void main() {
  testWidgets('Perfil opens the mascot shop within the four-tab shell', (
    tester,
  ) async {
    await startApp(tester, profile: reduceInput);
    await tester.tap(find.text('Perfil').last);
    await tester.pumpAndSettle();
    await tapVisible(tester, find.byKey(const Key('openMascotShop')));
    expect(find.text('Meu pinguim'), findsOneWidget);
    expect(
      find.textContaining('Entre na sua conta para acessar'),
      findsOneWidget,
    );
    expect(
      tester.widget<NavigationBar>(find.byType(NavigationBar)).destinations,
      hasLength(4),
    );
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('openMascotShop')), findsOneWidget);
  });

  testWidgets('Home plans CTA is visible and returns to Home', (tester) async {
    await startApp(tester, profile: reduceInput);
    final cta = find.byKey(const Key('homePlans'));
    expect(cta.hitTestable(), findsOneWidget);
    await tapVisible(tester, cta);
    expect(find.text('Continue sua jornada'), findsOneWidget);
    await tester.scrollUntilVisible(find.byKey(const Key('backToApp')), 200);
    await tapVisible(tester, find.byKey(const Key('backToApp')));
    expect(find.text('Hoje, no seu ritmo'), findsOneWidget);
  });

  testWidgets('name saves locally; cancelling does not save a draft', (
    tester,
  ) async {
    final h = await startApp(tester, profile: reduceInput);
    await tapVisible(tester, find.text('Perfil').last);
    await tapVisible(tester, find.byKey(const Key('editProfile')));
    await tester.enterText(find.byKey(const Key('profileName')), 'Luísa');
    await tapVisible(tester, find.byKey(const Key('savePersonal')));
    expect(h.container.read(accountProfileProvider).requireValue.name, 'Luísa');
    expect(find.text('Luísa'), findsOneWidget);
    await tapVisible(tester, find.byKey(const Key('editProfile')));
    await tester.enterText(find.byKey(const Key('profileName')), 'Rascunho');
    await tapVisible(tester, find.text('Cancelar'));
    expect(h.container.read(accountProfileProvider).requireValue.name, 'Luísa');
  });

  testWidgets(
    'manual appearance overrides system then automatic follows again',
    (tester) async {
      tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
      addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
      final h = await startApp(tester, profile: reduceInput);
      await tapVisible(tester, find.text('Perfil').last);
      await tapVisible(tester, find.byKey(const Key('openSettings')));
      for (final mode in ['light', 'dark', 'system']) {
        await tester.scrollUntilVisible(
          find.byKey(const Key('editAppearance')),
          200,
        );
        await tapVisible(tester, find.byKey(const Key('editAppearance')));
        await tapVisible(tester, find.byKey(Key('theme-$mode')));
        await tapVisible(tester, find.byKey(const Key('saveAppearance')));
        expect(
          h.container
              .read(journeyProvider)
              .requireValue
              .settings
              .appearance
              .name,
          mode,
        );
        expect(
          Theme.of(tester.element(find.byType(Scaffold).first)).brightness,
          mode == 'light' ? Brightness.light : Brightness.dark,
        );
      }
      tester.platformDispatcher.platformBrightnessTestValue = Brightness.light;
      await tester.pumpAndSettle();
      expect(
        Theme.of(tester.element(find.byType(Scaffold).first)).brightness,
        Brightness.light,
      );
      expect(h.container.read(journeyProvider).requireValue.days, isEmpty);
    },
  );

  testWidgets('solving fitting never records a craving until confirmation', (
    tester,
  ) async {
    final h = await startApp(tester, profile: reduceInput);
    h.container.read(appRouterProvider).push('/vontade/encaixar');
    await tester.pumpAndSettle();
    h.now.value = start.add(const Duration(minutes: 3));
    for (final move in [(0, 1), (1, 10), (2, 13)]) {
      expect(find.byKey(const Key('completeCraving')), findsNothing);
      await tapVisible(tester, find.byKey(Key('block-piece-${move.$1}')));
      await tapVisible(tester, find.byKey(Key('block-cell-${move.$2}')));
    }
    await tester.pump(const Duration(milliseconds: 500));
    await waitForControl(tester, find.text('E agora?'));
    expect(h.container.read(journeyProvider).requireValue.days, isEmpty);
    await confirmCraving(tester);
    expect(
      h.container
          .read(journeyProvider)
          .requireValue
          .day(start)!
          .cravingsHandled,
      1,
    );
  });

  testWidgets('dismissing the dark relapse sheet never records use', (
    tester,
  ) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    final harness = await startApp(tester, profile: quitInput);
    final original = harness.container.read(journeyProvider).requireValue;
    await tester.scrollUntilVisible(find.byKey(const Key('recordPuff')), 200);
    await tapVisible(tester, find.byKey(const Key('recordPuff')));
    expect(find.byType(BottomSheet), findsOneWidget);
    expect(
      Theme.of(tester.element(find.byType(BottomSheet))).brightness,
      Brightness.dark,
    );
    await tapVisible(tester, find.text('Cancelar'));
    expect(find.byType(BottomSheet), findsNothing);
    expect(
      harness.container.read(journeyProvider).requireValue,
      same(original),
    );
  });

  testWidgets('app follows system brightness without changing journey data', (
    tester,
  ) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    final harness = await startApp(tester, profile: reduceInput);
    final original = harness.container.read(journeyProvider).requireValue;
    Brightness brightness() =>
        Theme.of(tester.element(find.byType(Scaffold).first)).brightness;
    expect(brightness(), Brightness.dark);
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.light;
    await tester.pumpAndSettle();
    expect(brightness(), Brightness.light);
    expect(
      harness.container.read(journeyProvider).requireValue,
      same(original),
    );
  });

  testWidgets('plans preview opens from Profile and returns without purchase', (
    tester,
  ) async {
    final harness = await startApp(tester, profile: reduceInput);
    final original = harness.container.read(journeyProvider).requireValue;
    await tapVisible(tester, find.text('Perfil').last);
    await tester.scrollUntilVisible(find.byKey(const Key('viewPlans')), 200);
    await tapVisible(tester, find.byKey(const Key('viewPlans')));
    expect(find.text('Continue sua jornada'), findsOneWidget);
    await tester.scrollUntilVisible(find.byKey(const Key('backToApp')), 200);
    await tapVisible(tester, find.byKey(const Key('backToApp')));
    expect(find.byKey(const Key('viewPlans')), findsOneWidget);
    expect(
      harness.container.read(journeyProvider).requireValue,
      same(original),
    );
  });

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
    expect(find.text('Seu ponto de partida'), findsOneWidget);
    await nextIntroSteps(tester, 1);
    expect(find.text('120 puffs por dia'), findsOneWidget);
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
      harness.now.value = start.add(const Duration(minutes: 5));
      await nextIntroSteps(tester, 1);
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
    await nextIntroSteps(tester, 2);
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
      ('Comunidade', 'Entre na sua conta para participar da comunidade.', 2),
      ('Perfil', 'Do seu jeito', 3),
      ('Hoje', 'Hoje, no seu ritmo', 0),
    ]) {
      await tapVisible(
        tester,
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text(destination.$1),
        ),
      );
      await tester.scrollUntilVisible(find.text(destination.$2), 200);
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

  testWidgets('compact tabs keep accessible labels at large text sizes', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 1.5;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final semantics = tester.ensureSemantics();
    await startApp(tester, profile: reduceInput);

    final bar = find.byType(NavigationBar);
    expect(
      tester.widget<NavigationBar>(bar).labelBehavior,
      NavigationDestinationLabelBehavior.alwaysHide,
    );
    final progress = find.bySemanticsLabel(RegExp('^Progresso'));
    expect(progress, findsOneWidget);
    final target = tester.getSize(progress);
    expect(target.width, greaterThanOrEqualTo(48));
    expect(target.height, greaterThanOrEqualTo(48));
    await tester.tap(progress);
    await tester.pumpAndSettle();
    expect(tester.widget<NavigationBar>(bar).selectedIndex, 1);
    expect(tester.takeException(), isNull);
    semantics.dispose();
  });

  testWidgets('craving only counts after 60 seconds and explicit completion', (
    tester,
  ) async {
    final harness = await startApp(tester, profile: reduceInput);
    harness.container.read(appRouterProvider).push('/vontade');
    await tester.pumpAndSettle();
    await tapVisible(tester, find.byKey(const Key('support-respirar')));
    expect(find.byKey(const Key('after-light')), findsNothing);
    harness.now.value = start.add(const Duration(seconds: 60));
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    await confirmCraving(tester);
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
    await tapVisible(tester, find.byKey(const Key('support-respirar')));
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

  testWidgets(
    'daily guidance follows existing records and undo without a new program',
    (tester) async {
      final app = await startApp(tester, profile: reduceInput);
      final observe = find.text('Observe seu ritmo. Registre sem se julgar.');
      await revealControl(tester, observe);
      expect(observe, findsOneWidget);
      await tapVisible(tester, find.byKey(const Key('recordPuff')));
      expect(
        app.container.read(journeyProvider).requireValue.day(start)!.puffCount,
        1,
      );
      await tester.scrollUntilVisible(
        find.text('Se a vontade vier, escolha uma pausa.'),
        -150,
      );
      await tapVisible(tester, find.byKey(const Key('undoPuff')));
      expect(
        app.container
                .read(journeyProvider)
                .requireValue
                .day(start)
                ?.puffCount ??
            0,
        0,
      );
      await tester.scrollUntilVisible(observe, -150);
      expect(observe, findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  for (final option in [('respirar', 60)]) {
    testWidgets(
      'support ${option.$1}: finishing alone never records; confirmation records once',
      (tester) async {
        final harness = await startApp(tester, profile: reduceInput);
        harness.container.read(appRouterProvider).push('/vontade');
        await tester.pumpAndSettle();
        expect(find.text('Ocupar minha cabeça'), findsOneWidget);
        await tapVisible(tester, find.byKey(Key('support-${option.$1}')));
        expect(find.byKey(const Key('after-light')), findsNothing);
        harness.now.value = start.add(Duration(seconds: option.$2));
        await tester.pump(const Duration(seconds: 1));
        await tester.pumpAndSettle();
        expect(
          harness.container.read(journeyProvider).requireValue.days,
          isEmpty,
        );
        await confirmCraving(tester);
        expect(
          harness.container
              .read(journeyProvider)
              .requireValue
              .day(harness.now.value)!
              .cravingsHandled,
          1,
        );
        expect(find.byType(NavigationBar), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets(
    'fitting: not yet returns to hub, another activity starts fresh without recording',
    (tester) async {
      final harness = await startApp(tester, profile: reduceInput);
      harness.container.read(appRouterProvider).push('/vontade');
      await tester.pumpAndSettle();
      await tapVisible(tester, find.byKey(const Key('support-encaixar')));
      harness.now.value = start.add(const Duration(minutes: 5));
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      await tapVisible(tester, find.byKey(const Key('gameSkip')));
      await tapVisible(tester, find.byKey(const Key('after-strong')));
      await tapVisible(tester, find.byKey(const Key('backToSupport')));
      await tapVisible(tester, find.byKey(const Key('support-respirar')));
      expect(find.byKey(const Key('after-light')), findsNothing);
      expect(
        harness.container.read(journeyProvider).requireValue.days,
        isEmpty,
      );
    },
  );

  testWidgets(
    'leaving memory and fitting early never records a completed craving',
    (tester) async {
      final harness = await startApp(tester, profile: reduceInput);
      for (final option in ['distrair', 'encaixar']) {
        harness.container.read(appRouterProvider).push('/vontade');
        await tester.pumpAndSettle();
        await tapVisible(tester, find.byKey(Key('support-$option')));
        await waitForControl(
          tester,
          find.byType(option == 'distrair' ? MemoryPuzzle : BlockFitPuzzle),
        );
        await tapVisible(tester, find.text('Voltar sem registrar'));
        expect(find.text('Hoje, no seu ritmo'), findsOneWidget);
        expect(
          harness.container.read(journeyProvider).requireValue.days,
          isEmpty,
        );
      }
    },
  );
}
