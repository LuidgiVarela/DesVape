import 'package:desvape/core/design/app_theme.dart';
import 'package:desvape/core/l10n/generated/app_localizations.dart';
import 'package:desvape/features/account/domain/account_repository.dart';
import 'package:desvape/features/account/presentation/social_sign_in_button.dart';
import 'package:desvape/features/onboarding/presentation/onboarding_page.dart';
import 'package:desvape/features/journey/domain/models.dart';
import 'package:desvape/core/database/app_database.dart';
import 'package:desvape/features/journey/presentation/journey_controller.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../app_test.dart' show revealControl, settleWithIo;

void main() {
  testWidgets(
    'social label has full button width on narrow large-text screens',
    (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('pt', 'BR'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: MediaQuery(
              data: const MediaQueryData(textScaler: TextScaler.linear(2)),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 28),
                child: SocialSignInButton(
                  provider: SocialProvider.google,
                  onPressed: () {},
                ),
              ),
            ),
          ),
        ),
      );
      final button = find.byType(OutlinedButton);
      final label = find.text('Continuar com Google');
      expect(tester.getSize(label).width, greaterThan(180));
      expect(
        tester.getBottomLeft(find.byType(Image)).dy,
        lessThan(tester.getTopLeft(label).dy),
      );
      expect(tester.getSize(button).height, greaterThanOrEqualTo(48));
      expect(tester.takeException(), isNull);
    },
  );

  for (final dark in [false, true]) {
    Widget app(Widget child) => ProviderScope(
      child: MaterialApp(
        theme: dark ? AppTheme.dark() : AppTheme.light(),
        locale: const Locale('pt', 'BR'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: const TextScaler.linear(1.5),
            disableAnimations: dark,
          ),
          child: child!,
        ),
        home: child,
      ),
    );

    testWidgets('social buttons share typography and geometry dark=$dark', (
      tester,
    ) async {
      await tester.pumpWidget(
        app(
          Scaffold(
            body: Column(
              children: [
                for (final provider in SocialProvider.values)
                  SocialSignInButton(provider: provider, onPressed: () {}),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final buttons = tester
          .widgetList<OutlinedButton>(find.byType(OutlinedButton))
          .toList();
      expect(buttons, hasLength(2));
      final appleLogo = find.byKey(const Key('appleSocialLogo'));
      final logoSize = tester.getSize(appleLogo);
      expect(logoSize.width / logoSize.height, closeTo(25 / 31, .001));
      expect(logoSize.height, 24);
      final fittedLogo = tester.widget<FittedBox>(
        find.ancestor(of: appleLogo, matching: find.byType(FittedBox)),
      );
      expect(fittedLogo.fit, BoxFit.contain);
      for (final button in buttons) {
        final style = button.style!;
        expect(style.textStyle!.resolve({})!.fontSize, 16);
        expect(style.textStyle!.resolve({})!.fontWeight, FontWeight.w600);
        expect(style.minimumSize!.resolve({})!.height, 54);
      }
      expect(
        buttons.first.style!.shape!.resolve({}),
        buttons.last.style!.shape!.resolve({}),
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('onboarding labels wrap outside inputs dark=$dark', (
      tester,
    ) async {
      tester.view.physicalSize = dark
          ? const Size(320, 640)
          : const Size(360, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      await tester.pumpWidget(
        app(
          ProviderScope(
            overrides: [localDatabaseProvider.overrideWithValue(db)],
            child: const OnboardingPage(),
          ),
        ),
      );
      await settleWithIo(tester);
      Future<void> tap(Finder finder) async {
        await revealControl(tester, finder);
        await tester.tap(finder);
        await tester.pumpAndSettle();
      }

      await tap(find.byKey(const Key('onboardingNext')));
      await tap(find.text('Quero reduzir'));
      await tap(find.byKey(const Key('onboardingNext')));
      expect(find.text('Um pinguim pra chamar de seu'), findsOneWidget);
      await tap(find.bySemanticsLabel('Gorro preto'));
      await tap(find.byKey(const Key('onboardingNext')));
      await tap(find.byKey(const Key('optionalSpend')));
      final context = tester.element(find.byType(OnboardingPage));
      final s = AppLocalizations.of(context);
      for (final entry in {
        'estimatedPuffs': s.puffsPerDay,
        'estimatedSpend': s.spendPerPurchase,
      }.entries) {
        final field = find.byKey(Key(entry.key));
        await tester.ensureVisible(field);
        await tester.pumpAndSettle();
        expect(
          tester.getBottomLeft(find.text(entry.value)).dy,
          lessThan(tester.getTopLeft(field).dy),
        );
        await tester.enterText(field, '200');
        await tester.pumpAndSettle();
      }
      final dropdown = find.byType(DropdownButtonFormField<SpendPeriod>);
      await tester.ensureVisible(dropdown);
      await tester.pumpAndSettle();
      expect(
        tester.getBottomLeft(find.text(s.purchaseFrequency)).dy,
        lessThan(tester.getTopLeft(dropdown).dy),
      );
      final next = find.byKey(const Key('onboardingNext'));
      await tap(next);
      await tap(find.text('Gastar menos'));
      await tap(next);
      await tap(find.byKey(const Key('path-cell-4')));
      await tester.pump(const Duration(milliseconds: 600));
      expect(find.textContaining('Caminho completo!'), findsOneWidget);
      await tap(find.text('Respiração'));
      expect(find.textContaining('círculo ajuda'), findsOneWidget);
      await tap(next);
      expect(find.textContaining('orçamento'), findsOneWidget);
      expect(find.byKey(const Key('reduceTarget')), findsOneWidget);
      expect(
        tester.getBottomLeft(find.text(s.dailyTarget)).dy,
        lessThan(tester.getTopLeft(find.byKey(const Key('reduceTarget'))).dy),
      );
      await tap(next);
      expect(find.text('Seu plano para reduzir'), findsOneWidget);
      expect(find.text('Respiração para a primeira pausa'), findsOneWidget);
      expect(find.textContaining('estimativa de gastos'), findsOneWidget);
      await tap(find.byTooltip('Voltar'));
      expect(find.text('Seu ponto de partida'), findsOneWidget);
      await tester.runAsync(() async {
        for (final table in [
          'activity_completed',
          'activity_sessions',
          'pending_rewards',
          'user_profile',
        ]) {
          expect(await db.customSelect('SELECT * FROM $table').get(), isEmpty);
        }
      });
      expect(tester.takeException(), isNull);
    });
  }
}
