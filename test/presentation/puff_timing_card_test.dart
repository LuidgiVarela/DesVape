import 'package:desvape/core/design/app_theme.dart';
import 'package:desvape/core/l10n/generated/app_localizations.dart';
import 'package:desvape/features/progress/presentation/puff_timing_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final dark in [false, true]) {
    testWidgets('timing empty and donut in ${dark ? 'dark' : 'light'}', (
      tester,
    ) async {
      Widget host(int count) => MaterialApp(
        theme: dark ? AppTheme.dark() : AppTheme.light(),
        locale: const Locale('pt', 'BR'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: SingleChildScrollView(
            child: PuffTimingCard(
              timestamps: List.filled(count, DateTime(2026, 10, 12, 20)),
            ),
          ),
        ),
      );
      await tester.pumpWidget(host(4));
      expect(find.byKey(const Key('puffTimingEmpty')), findsOneWidget);
      expect(find.byKey(const Key('puffTimingDonut')), findsNothing);
      await tester.pumpWidget(host(5));
      expect(find.byKey(const Key('puffTimingDonut')), findsOneWidget);
      expect(find.text('100%'), findsOneWidget);
      expect(
        find.text('A noite é o seu período de maior uso.'),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
      final dots = tester
          .widgetList<Container>(
            find.descendant(
              of: find.byType(PuffTimingCard),
              matching: find.byType(Container),
            ),
          )
          .map((w) => w.decoration)
          .whereType<BoxDecoration>()
          .where((d) => d.shape == BoxShape.circle)
          .map((d) => d.color!)
          .toList();
      expect(dots.toSet().length, 4);
      final surface =
          (dark ? AppTheme.dark() : AppTheme.light()).colorScheme.surface;
      for (final color in dots) {
        final a = color.computeLuminance(), b = surface.computeLuminance();
        final contrast = a > b ? (a + .05) / (b + .05) : (b + .05) / (a + .05);
        expect(
          contrast,
          greaterThanOrEqualTo(3),
          reason: 'segment contrasts against card',
        );
      }
    });
  }
}
