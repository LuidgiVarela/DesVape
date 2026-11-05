import 'package:desvape/app/app_router.dart';
import 'package:desvape/features/journey/presentation/journey_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../app_test.dart' show startApp, tapVisible;
import '../support/fixtures.dart';

void main() {
  testWidgets('quick puff opens confirmation, never writes on link alone', (
    tester,
  ) async {
    final app = await startApp(tester, profile: reduceInput);
    app.container.read(appRouterProvider).go('/acesso-rapido/puff');
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('quickPuffConfirm')), findsOneWidget);
    expect(app.container.read(journeyProvider).requireValue.days, isEmpty);
    await tapVisible(tester, find.text('Cancelar'));
    expect(
      app.container
          .read(appRouterProvider)
          .routeInformationProvider
          .value
          .uri
          .path,
      '/hoje',
    );
    expect(app.container.read(journeyProvider).requireValue.days, isEmpty);
  });

  testWidgets('quick puff saves once through the existing controller', (
    tester,
  ) async {
    final app = await startApp(tester, profile: reduceInput);
    app.container.read(appRouterProvider).go('/acesso-rapido/puff');
    await tester.pumpAndSettle();
    await tapVisible(tester, find.byKey(const Key('quickPuffConfirm')));
    expect(
      app.container.read(journeyProvider).requireValue.days.single.puffCount,
      1,
    );
    expect(
      app.container
          .read(appRouterProvider)
          .routeInformationProvider
          .value
          .uri
          .path,
      '/hoje',
    );
  });

  testWidgets('quit mode explains restarting sequence before confirmation', (
    tester,
  ) async {
    final app = await startApp(tester, profile: quitInput);
    app.container.read(appRouterProvider).go('/acesso-rapido/puff');
    await tester.pumpAndSettle();
    expect(find.textContaining('mantendo a anterior'), findsOneWidget);
    expect(app.container.read(journeyProvider).requireValue.days, isEmpty);
  });

  testWidgets('quick puff remains behind the authentication boundary', (
    tester,
  ) async {
    final app = await startApp(tester, guest: false);
    app.container.read(appRouterProvider).go('/acesso-rapido/puff');
    await tester.pumpAndSettle();
    expect(
      app.container
          .read(appRouterProvider)
          .routeInformationProvider
          .value
          .uri
          .path,
      '/acesso',
    );
    expect(find.byKey(const Key('quickPuffConfirm')), findsNothing);
  });

  testWidgets('craving destination preserves the intensity check-in', (
    tester,
  ) async {
    final app = await startApp(tester, profile: reduceInput);
    app.container.read(appRouterProvider).go('/vontade');
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('skipIntensityBefore')), findsOneWidget);
    expect(app.container.read(journeyProvider).requireValue.days, isEmpty);
  });
}
