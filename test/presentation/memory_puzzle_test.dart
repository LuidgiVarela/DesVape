import 'package:desvape/core/design/app_theme.dart';
import 'package:desvape/core/l10n/generated/app_localizations.dart';
import 'package:desvape/features/craving/presentation/memory_puzzle.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('memory reveals pairs, completes once and does not replay', (
    tester,
  ) async {
    var solved = 0;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        locale: const Locale('pt', 'BR'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: SingleChildScrollView(
            child: MemoryPuzzle(onSolved: () => solved++),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final symbols = <IconData, List<int>>{};
    // Discover the randomized board through visible UI, not private game state.
    for (var index = 0; index < 16; index++) {
      final tile = find.byKey(Key('memoryTile-$index'));
      await tester.ensureVisible(tile);
      await tester.tap(tile);
      await tester.pump();
      final icon = tester
          .widget<Icon>(find.descendant(of: tile, matching: find.byType(Icon)))
          .icon!;
      symbols.putIfAbsent(icon, () => []).add(index);
      if (index.isOdd) await tester.pump(const Duration(seconds: 1));
    }
    expect(symbols, hasLength(8));
    for (final pair in symbols.values) {
      for (final index in pair) {
        final tile = find.byKey(Key('memoryTile-$index'));
        if (tester.widget<InkWell>(tile).onTap != null) {
          await tester.ensureVisible(tile);
          await tester.tap(tile);
          await tester.pump();
        }
      }
    }
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();
    expect(solved, 1);
    for (var index = 0; index < 16; index++) {
      expect(
        tester.widget<InkWell>(find.byKey(Key('memoryTile-$index'))).onTap,
        isNull,
      );
    }
    expect(tester.takeException(), isNull);
  });
}
