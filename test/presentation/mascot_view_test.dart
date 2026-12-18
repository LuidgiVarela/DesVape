import 'package:desvape/core/l10n/generated/app_localizations.dart';
import 'package:desvape/shared/widgets/mascot_view.dart';
import 'package:desvape/shared/widgets/mascot_3d_view.dart';
import 'package:desvape/shared/widgets/mascot_motion.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('equipment changes keep the renderer and clear removed items', (
    tester,
  ) async {
    Future<void> show(Map<String, String> items) => tester.pumpWidget(
      MaterialApp(
        locale: const Locale('pt', 'BR'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: MascotView(equipment: items, interactive: true),
      ),
    );
    final renderer = find.byType(Mascot3dView);
    await show(const {'head': 'pink_beanie', 'neck': 'scarf'});
    final initial = tester.state(renderer);
    expect(tester.widget<Mascot3dView>(renderer).equipment, {
      'head': 'pink_beanie',
      'neck': 'scarf',
    });
    await show(const {'face': 'sunglasses', 'neck': 'scarf'});
    expect(tester.state(renderer), same(initial));
    expect(tester.widget<Mascot3dView>(renderer).equipment, {
      'face': 'sunglasses',
      'neck': 'scarf',
    });
    await show(const {});
    expect(tester.state(renderer), same(initial));
    expect(tester.widget<Mascot3dView>(renderer).equipment, isEmpty);
  });

  testWidgets('penguin exposes tap and independent attention signal safely', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        locale: Locale('pt', 'BR'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Center(
          child: MascotView(interactive: true, attention: 2, reaction: 3),
        ),
      ),
    );
    final view = tester.widget<Mascot3dView>(find.byType(Mascot3dView));
    expect(view.interactive, isTrue);
    expect(view.attention, 2);
    expect(view.reaction, 3);
    expect(view.celebrateOnLoad, isFalse);
    // Native rendering is unavailable here: tapping the fallback must be safe.
    await tester.tap(find.byType(Mascot3dView));
    await tester.pump();
    expect(tester.takeException(), isNull);
  });
  testWidgets('completed phase requests a one-shot celebration', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        locale: Locale('pt', 'BR'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Center(child: MascotView(state: MascotVisualState.positive)),
      ),
    );
    final view = tester.widget<Mascot3dView>(find.byType(Mascot3dView));
    expect(view.celebrateOnLoad, isTrue);
    expect(view.interactive, isFalse);
  });
  testWidgets('asset is local and compact in both themes', (tester) async {
    for (final brightness in Brightness.values) {
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('pt', 'BR'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: ThemeData(brightness: brightness),
          home: const Center(child: MascotView(size: 72)),
        ),
      );
      await tester.pumpAndSettle();
      final renderer = tester.widget<Mascot3dView>(find.byType(Mascot3dView));
      expect(renderer.modelAsset, MascotView.defaultAsset);
      expect(
        tester.widget<Image>(find.byType(Image)).image,
        const AssetImage('assets/mascot3d/companion-still.png'),
      );
      expect(tester.getSize(find.byType(MascotView)), const Size(72, 72));
      expect(tester.takeException(), isNull);
    }
    await tester.pumpWidget(const SizedBox.shrink());
  });
  testWidgets(
    'motion stops in background, with reduced motion and hidden ticker',
    (tester) async {
      Widget host({bool reduced = false, bool enabled = true}) => MaterialApp(
        locale: const Locale('pt', 'BR'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: MediaQuery(
          data: MediaQueryData(disableAnimations: reduced),
          child: TickerMode(
            enabled: enabled,
            child: const MascotMotion(
              positive: false,
              child: SizedBox(width: 72, height: 72),
            ),
          ),
        ),
      );
      double y() => tester
          .widget<Transform>(find.byKey(const Key('mascot-motion')))
          .transform
          .storage[13];
      await tester.pumpWidget(host());
      await tester.pump(const Duration(seconds: 6));
      await tester.pump(const Duration(milliseconds: 600));
      expect(y(), lessThan(0));
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      await tester.pump();
      expect(y(), 0);
      await tester.pump(const Duration(seconds: 10));
      expect(y(), 0);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpWidget(host(reduced: true));
      await tester.pump(const Duration(seconds: 8));
      expect(y(), 0);
      await tester.pumpWidget(host(enabled: false));
      await tester.pump(const Duration(seconds: 8));
      expect(y(), 0);
      await tester.pumpWidget(const SizedBox.shrink());
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets('no approved asset means no reserved mascot space', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        locale: Locale('pt', 'BR'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Center(child: MascotView(asset: null)),
      ),
    );
    expect(tester.getSize(find.byType(MascotView)), Size.zero);
  });
  testWidgets('renderer receives visual state and reduced motion', (
    tester,
  ) async {
    bool? animate;
    MascotVisualState? state;
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('pt', 'BR'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: MascotView(
            state: MascotVisualState.positive,
            renderer: (_, value, moving) {
              state = value;
              animate = moving;
              return const SizedBox(width: 10, height: 10);
            },
          ),
        ),
      ),
    );
    expect(animate, isFalse);
    expect(state, MascotVisualState.positive);
  });
}
