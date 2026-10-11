import 'package:desvape/core/design/app_theme.dart';
import 'package:desvape/core/l10n/generated/app_localizations.dart';
import 'package:desvape/features/journey/domain/models.dart';
import 'package:desvape/features/progress/presentation/session_timeline.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final theme in [AppTheme.light(), AppTheme.dark()]) {
    test('${theme.brightness}: main text pairs meet AA contrast', () {
      final c = theme.colorScheme;
      for (final pair in [
        [c.onSurface, c.surface],
        [c.onSurfaceVariant, c.surface],
        [c.onPrimary, c.primary],
      ]) {
        final values = pair.map((c) => c.computeLuminance()).toList()..sort();
        expect(
          (values.last + .05) / (values.first + .05),
          greaterThanOrEqualTo(4.5),
        );
      }
    });
  }
  testWidgets('long histories expand two at a time and collapse', (
    tester,
  ) async {
    final start = DateTime(2026, 10, 1);
    final sessions = List.generate(
      8,
      (i) => QuitSession(
        id: i,
        startedAt: start.add(Duration(days: i)),
        endedAt: start.add(Duration(days: i, hours: 2)),
      ),
    );
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark(),
        locale: const Locale('pt', 'BR'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: SingleChildScrollView(
            child: SessionTimeline(
              sessions: sessions,
              now: start.add(const Duration(days: 10)),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('2h'), findsNWidgets(2));
    final more = find.text('Ver sequências anteriores');
    for (final count in [4, 6, 8]) {
      await tester.ensureVisible(more);
      await tester.tap(more);
      await tester.pumpAndSettle();
      expect(find.text('2h'), findsNWidgets(count));
    }
    expect(more, findsNothing);
    final less = find.text('Mostrar menos');
    await tester.ensureVisible(less);
    await tester.tap(less);
    await tester.pumpAndSettle();
    expect(find.text('2h'), findsNWidgets(2));
  });
}
