import 'package:desvape/app/app_router.dart';
import 'package:desvape/features/distractions/domain/activity_session.dart';
import 'package:desvape/features/distractions/presentation/activity_providers.dart';
import 'package:desvape/features/journey/presentation/journey_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../app_test.dart'
    show revealControl, startApp, tapVisible, waitForControl;
import '../support/fixtures.dart';

void main() {
  testWidgets('activity hub can return home when opened as the root route', (
    tester,
  ) async {
    final app = await startApp(tester, profile: reduceInput);
    final router = app.container.read(appRouterProvider);
    router.go('/vontade');
    final skip = find.byKey(const Key('skipIntensityBefore'));
    await waitForControl(tester, skip);
    await revealControl(tester, skip);
    await tester.runAsync(() => tester.tap(skip));
    final back = find.byType(BackButton).hitTestable();
    await waitForControl(tester, back);
    await tester.tap(back);
    await tester.pumpAndSettle();
    expect(router.routeInformationProvider.value.uri.path, '/hoje');
    expect(app.container.read(activitySessionProvider), isNull);
  }, variant: const TargetPlatformVariant({TargetPlatform.iOS}));

  for (final brightness in Brightness.values) {
    testWidgets(
      'hub and paths work in $brightness without recording on completion',
      (tester) async {
        tester.platformDispatcher.platformBrightnessTestValue = brightness;
        addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
        final h = await startApp(tester, profile: reduceInput);
        h.container.read(appRouterProvider).go('/vontade');
        final strong = find.byKey(const Key('before-strong'));
        await waitForControl(tester, strong);
        await revealControl(tester, strong);
        await tester.runAsync(() => tester.tap(strong));
        await waitForControl(tester, find.text('Ocupar minha cabeça'));
        expect(find.text('Ocupar minha cabeça'), findsOneWidget);
        expect(find.text('Uma partida curta'), findsOneWidget);
        await tapVisible(tester, find.byKey(const Key('support-caminhos')));
        await tapVisible(tester, find.byKey(const Key('path-cell-4')));
        await tester.pump(const Duration(milliseconds: 600));
        await waitForControl(tester, find.text('Fase concluída'));
        expect(h.container.read(journeyProvider).requireValue.days, isEmpty);
        expect(
          h.container
              .read(activityProgressProvider)
              .requireValue[ActivityGame.paths]!
              .completed,
          {0},
        );
        await tapVisible(tester, find.byKey(const Key('nextLevel')));
        h.now.value = start.add(const Duration(minutes: 3));
        expect(find.byKey(const Key('completeCraving')), findsNothing);
        await tapVisible(tester, find.byKey(const Key('gameSkip')));
        expect(find.text('E agora?'), findsOneWidget);
        await tapVisible(tester, find.byKey(const Key('after-medium')));
        await waitForControl(tester, find.text('Continuar por mais uma fase'));
        expect(h.container.read(journeyProvider).requireValue.days, isEmpty);
        expect(tester.takeException(), isNull);
      },
    );
  }
}
