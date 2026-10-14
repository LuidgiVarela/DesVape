import 'package:desvape/core/database/app_database.dart';
import 'package:desvape/core/l10n/generated/app_localizations.dart';
import 'package:desvape/features/journey/presentation/journey_controller.dart';
import 'package:desvape/features/profile/presentation/reasons_sheet.dart';
import 'package:desvape/features/profile/data/support_preferences_repository.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('add, edit, remove reasons locally without changing onboarding', (
    tester,
  ) async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [localDatabaseProvider.overrideWithValue(db)],
        child: MaterialApp(
          locale: const Locale('pt', 'BR'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () => showReasons(context),
                child: const Text('Abrir'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Abrir'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Editar meus motivos'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(0), 'Mais controle');
    await tester.enterText(find.byType(TextField).at(1), 'Meu tempo');
    await tester.ensureVisible(find.text('Guardar meus motivos'));
    await tester.tap(find.text('Guardar meus motivos'));
    await tester.pumpAndSettle();
    expect((await SupportPreferencesRepository(db).load()).reasons, [
      'Mais controle',
      'Meu tempo',
    ]);
    await tester.tap(find.text('Editar meus motivos'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Remover motivo').last);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'Meu ritmo');
    await tester.ensureVisible(find.text('Guardar meus motivos'));
    await tester.tap(find.text('Guardar meus motivos'));
    await tester.pumpAndSettle();
    expect((await SupportPreferencesRepository(db).load()).reasons, [
      'Meu ritmo',
    ]);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
