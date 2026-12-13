import 'package:desvape/core/design/app_theme.dart';
import 'package:desvape/core/l10n/generated/app_localizations.dart';
import 'package:desvape/features/account/domain/account_repository.dart';
import 'package:desvape/features/account/presentation/social_sign_in_button.dart';
import 'package:desvape/features/onboarding/presentation/onboarding_page.dart';
import 'package:desvape/features/journey/domain/models.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../app_test.dart' show revealControl;

void main() {
  for (final dark in [false, true]) {
    Widget app(Widget child) => ProviderScope(
      child: MaterialApp(
        theme: dark ? AppTheme.dark() : AppTheme.light(),
        locale: const Locale('pt', 'BR'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: const TextScaler.linear(1.5)),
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
      tester.view.physicalSize = const Size(360, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(app(const OnboardingPage()));
      await tester.pumpAndSettle();
      Future<void> tap(Finder finder) async {
        await revealControl(tester, finder);
        await tester.tap(finder);
        await tester.pumpAndSettle();
      }

      await tap(find.byKey(const Key('onboardingNext')));
      await tap(find.text('Quero reduzir'));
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
        expect(tester.takeException(), isNull);
      }
      final dropdown = find.byType(DropdownButtonFormField<SpendPeriod>);
      await tester.ensureVisible(dropdown);
      await tester.pumpAndSettle();
      expect(
        tester.getBottomLeft(find.text(s.purchaseFrequency)).dy,
        lessThan(tester.getTopLeft(dropdown).dy),
      );
      await tap(find.byKey(const Key('onboardingNext')));
      expect(find.byKey(const Key('reduceTarget')), findsOneWidget);
      expect(
        tester.getBottomLeft(find.text(s.dailyTarget)).dy,
        lessThan(tester.getTopLeft(find.byKey(const Key('reduceTarget'))).dy),
      );
      expect(tester.takeException(), isNull);
    });
  }
}
