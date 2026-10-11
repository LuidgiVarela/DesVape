import 'package:desvape/shared/widgets/mascot_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('no approved asset means no reserved mascot space', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: Center(child: MascotView())),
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
