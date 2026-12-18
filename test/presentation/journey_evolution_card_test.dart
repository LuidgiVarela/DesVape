import 'package:desvape/core/l10n/generated/app_localizations.dart';
import 'package:desvape/core/design/app_theme.dart';
import 'package:desvape/features/progress/domain/journey_evolution.dart';
import 'package:desvape/features/progress/presentation/journey_evolution_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final dark in [false, true]) {
    for (final ready in [false, true]) {
      testWidgets(
        'evolution dark=$dark ready=$ready respects large type and reduced motion',
        (tester) async {
          tester.view.physicalSize = const Size(360, 900);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.resetPhysicalSize);
          addTearDown(tester.view.resetDevicePixelRatio);
          await tester.pumpWidget(
            MaterialApp(
              locale: const Locale('pt', 'BR'),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              theme: dark ? AppTheme.dark() : AppTheme.light(),
              home: MediaQuery(
                data: const MediaQueryData(
                  disableAnimations: true,
                  textScaler: TextScaler.linear(1.5),
                ),
                child: Scaffold(
                  body: SingleChildScrollView(
                    child: JourneyEvolutionCard(
                      evolution: ready
                          ? const JourneyEvolution(.7, 7)
                          : const JourneyEvolution(0, 0),
                    ),
                  ),
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();
          expect(
            find.text(
              ready ? 'Ganhando constância' : 'Sua jornada está começando',
            ),
            findsOneWidget,
          );
          expect(
            tester
                .widget<LinearProgressIndicator>(
                  find.byType(LinearProgressIndicator),
                )
                .value,
            ready ? .7 : 0,
          );
          expect(tester.takeException(), isNull);
        },
      );
    }
  }
}
