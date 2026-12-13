import 'package:desvape/core/design/app_theme.dart';
import 'package:desvape/core/l10n/generated/app_localizations.dart';
import 'package:desvape/features/journey/domain/models.dart';
import 'package:desvape/features/progress/presentation/history_charts.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fixtures.dart';

Widget charts(JourneySnapshot data) => MaterialApp(
  theme: AppTheme.light(),
  locale: const Locale('pt', 'BR'),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: Scaffold(
    body: SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: HistoryCharts(data: data, now: start),
      ),
    ),
  ),
);

void main() {
  testWidgets('empty charts expose 7 bars and 28 accessible unknown days', (
    tester,
  ) async {
    await tester.pumpWidget(charts(snapshot()));
    await tester.pumpAndSettle();
    final tooltips = tester
        .widgetList<Tooltip>(find.byType(Tooltip))
        .where((tip) => tip.message != 'Como ler os gráficos')
        .toList();
    expect(tooltips, hasLength(35));
    expect(
      tooltips.every((tip) => tip.message!.contains('Sem informação')),
      isTrue,
    );
    expect(find.text('Últimos 7 dias'), findsOneWidget);
    expect(find.text('—'), findsNothing);
    expect(find.byIcon(Icons.more_vert), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('quit charts distinguish missing data from a recorded zero', (
    tester,
  ) async {
    await tester.pumpWidget(
      charts(
        snapshot(
          goal: GoalType.quit,
          sessions: [QuitSession(id: 1, startedAt: DateTime(2026, 10, 10, 6))],
          days: [
            progressDay(start),
            progressDay(DateTime(2026, 10, 9), puffs: 1),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();
    final tooltips = tester.widgetList<Tooltip>(find.byType(Tooltip));
    expect(
      tooltips.where((tip) => tip.message?.contains('0 puffs') == true),
      hasLength(2),
    );
    expect(
      tooltips.where((tip) => tip.message?.contains('1 puff') == true),
      hasLength(2),
    );
    expect(
      tooltips.where((tip) => tip.message?.contains('Sem informação') == true),
      hasLength(31),
    );
    final info = find.byKey(const Key('chartInfo'));
    await tester.ensureVisible(info);
    await tester.tap(info);
    await tester.pumpAndSettle();
    expect(
      find.textContaining('ausência de registro não confirma zero'),
      findsOneWidget,
    );
  });

  testWidgets('charts tolerate 320px width and doubled text', (tester) async {
    tester.view.physicalSize = const Size(320, 700);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(
      charts(snapshot(days: [progressDay(start, puffs: 100000)])),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
