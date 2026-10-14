import 'package:desvape/core/design/app_theme.dart';
import 'package:desvape/core/l10n/generated/app_localizations.dart';
import 'package:desvape/features/distractions/domain/paths_game.dart';
import 'package:desvape/features/distractions/presentation/paths_puzzle.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final dark in [false, true]) {
    testWidgets(
      'portals align with cell centers in ${dark ? 'dark' : 'light'}',
      (tester) async {
        for (var level = 0; level < PathLevels.all.length; level++) {
          await tester.pumpWidget(
            MaterialApp(
              theme: dark ? AppTheme.dark() : AppTheme.light(),
              locale: const Locale('pt', 'BR'),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: Scaffold(
                body: Center(
                  child: SizedBox(
                    width: 320,
                    child: PathsPuzzle(
                      key: ValueKey(level),
                      level: level,
                      onSolved: () {},
                    ),
                  ),
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();
          final entry = tester.getCenter(find.byKey(const Key('path-entry')));
          final exit = tester.getCenter(find.byKey(const Key('path-exit')));
          final first = tester.getRect(
            find.byKey(Key('path-cell-${PathLevels.all[level].route.first}')),
          );
          final last = tester.getRect(
            find.byKey(Key('path-cell-${PathLevels.all[level].route.last}')),
          );
          expect(entry.dy, closeTo(first.center.dy, .1));
          expect(exit.dy, closeTo(last.center.dy, .1));
          expect(entry.dx, lessThan(first.left));
          expect(exit.dx, greaterThan(last.right));
          expect(find.text('Entrada'), findsNothing);
          expect(find.text('Saída'), findsNothing);
          expect(tester.takeException(), isNull);
        }
      },
    );
  }
}
