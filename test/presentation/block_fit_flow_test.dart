import 'package:desvape/app/app_router.dart';
import 'package:desvape/core/l10n/generated/app_localizations.dart';
import 'package:desvape/features/craving/presentation/block_fit_puzzle.dart';
import 'package:desvape/features/craving/presentation/block_fit_round.dart';
import 'package:desvape/features/journey/presentation/journey_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../app_test.dart' show startApp, tapVisible, waitForControl;
import '../support/fixtures.dart';

void main() {
  testWidgets('a rotated L can be placed by tapping only visible cells', (
    tester,
  ) async {
    const index = 25;
    final level = FitLevels.at(index);
    expect(level.pieces.any((piece) => !piece.cells.contains((0, 0))), isTrue);
    var solved = 0;
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('pt', 'BR'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: SingleChildScrollView(
            child: Center(
              child: SizedBox(
                width: 320,
                child: BlockFitPuzzle(
                  levelIndex: index,
                  onSolved: () => solved++,
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    for (var i = 0; i < level.pieces.length; i++) {
      final (r, c) = level.solution[i];
      final top = level.pieces[i].cells
          .map((cell) => 5 * cell.$1 + cell.$2)
          .reduce((a, b) => a < b ? a : b);
      await tapVisible(tester, find.byKey(Key('block-piece-$i')));
      // Keep the completion timer on the same fake clock as pump().
      final cell = find.byKey(Key('block-cell-${5 * r + c + top}'));
      await tester.ensureVisible(cell);
      await tester.pumpAndSettle();
      await tester.tap(cell);
      await tester.pumpAndSettle();
    }
    await tester.pump(const Duration(seconds: 1));
    expect(solved, 1);
  });

  for (final brightness in Brightness.values) {
    testWidgets(
      'drag previews the full piece and fills targets in $brightness',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            locale: const Locale('pt', 'BR'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            theme: ThemeData(brightness: brightness),
            home: Scaffold(
              body: SingleChildScrollView(
                child: Center(
                  child: SizedBox(
                    width: 320,
                    child: BlockFitPuzzle(onSolved: () {}),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byType(DragTarget<int>), findsNothing);
        for (var i = 0; i < 25; i++) {
          if (!FitLevels.all.first.targets.contains((i ~/ 5, i % 5))) {
            expect(find.byKey(Key('block-cell-$i')), findsNothing);
            expect(find.byKey(Key('block-void-$i')), findsOneWidget);
          }
        }
        final gesture = await tester.startGesture(
          tester.getCenter(find.byKey(const Key('block-piece-0'))),
        );
        await gesture.moveBy(const Offset(0, -25));
        // A nearby footprint center snaps; the finger need not hit an anchor.
        await gesture.moveTo(
          tester.getCenter(find.byKey(const Key('block-cell-2'))) +
              const Offset(16, 10),
        );
        await tester.pump();
        expect(find.byKey(const Key('block-ghost-3')), findsOneWidget);
        expect(find.byKey(const Key('block-ghost-4')), findsNothing);
        await gesture.moveTo(
          tester.getCenter(find.byKey(const Key('block-void-4'))),
        );
        await tester.pump();
        expect(find.byKey(const Key('block-ghost-3')), findsNothing);
        expect(find.byKey(const Key('block-ghost-4')), findsNothing);
        await gesture.moveTo(
          tester.getCenter(find.byKey(const Key('block-cell-2'))),
        );
        await tester.pump();
        expect(find.byKey(const Key('block-ghost-1')), findsOneWidget);
        expect(find.byKey(const Key('block-ghost-3')), findsOneWidget);
        await gesture.up();
        await tester.pumpAndSettle();
        expect(find.byType(Draggable<int>), findsNWidgets(3));
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump(const Duration(seconds: 1));
      },
    );
  }

  testWidgets(
    'invalid drag returns without changing progress; reduced motion works',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('pt', 'BR'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: MediaQuery(
              data: const MediaQueryData(disableAnimations: true),
              child: SingleChildScrollView(
                child: Center(
                  child: SizedBox(
                    width: 320,
                    child: BlockFitPuzzle(onSolved: () {}),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.dragFrom(
        tester.getCenter(find.byKey(const Key('block-piece-0'))),
        tester.getCenter(find.byKey(const Key('block-void-24'))) -
            tester.getCenter(find.byKey(const Key('block-piece-0'))),
      );
      await tester.pumpAndSettle();
      expect(find.text('Tudo se encaixou.'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('not yet, reflection and replay never count a craving', (
    tester,
  ) async {
    final h = await startApp(tester, profile: reduceInput);
    h.container.read(appRouterProvider).push('/vontade/encaixar');
    await waitForControl(tester, find.byKey(const Key('block-piece-0')));
    h.now.value = h.now.value.add(const Duration(minutes: 3));
    for (final move in [(0, 1), (1, 10), (2, 13)]) {
      await tapVisible(tester, find.byKey(Key('block-piece-${move.$1}')));
      await tapVisible(tester, find.byKey(Key('block-cell-${move.$2}')));
    }
    await tester.pump(const Duration(milliseconds: 500));
    await waitForControl(tester, find.text('E agora?'));
    await tapVisible(tester, find.byKey(const Key('after-strong')));
    expect(find.byKey(const Key('completeCraving')), findsNothing);
    await tapVisible(tester, find.byKey(const Key('blockReasons')));
    expect(find.byType(BottomSheet), findsOneWidget);
    Navigator.of(tester.element(find.byType(BottomSheet))).pop();
    await tester.pumpAndSettle();
    expect(h.container.read(journeyProvider).requireValue.days, isEmpty);
    await tapVisible(tester, find.byKey(const Key('backToSupport')));
    await tapVisible(tester, find.byKey(const Key('support-encaixar')));
    expect(find.byType(BlockFitPuzzle), findsOneWidget);
    expect(find.byKey(const Key('completeCraving')), findsNothing);
    expect(h.container.read(journeyProvider).requireValue.days, isEmpty);
  });
}
