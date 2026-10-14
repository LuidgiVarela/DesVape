import 'package:desvape/features/distractions/domain/activity_session.dart';
import 'package:desvape/features/distractions/presentation/activity_providers.dart';
import 'package:desvape/features/journey/presentation/journey_controller.dart';
import 'package:flutter_test/flutter_test.dart';

import '../app_test.dart' show startApp;
import '../support/fixtures.dart';

void main() {
  testWidgets(
    'session answers only count passed and repeated answer cannot count twice',
    (tester) async {
      final h = await startApp(tester, profile: reduceInput);
      await tester.runAsync(() async {
        final controller = h.container.read(activitySessionProvider.notifier);
        final session = await controller.ensure();
        expect((await controller.ensure()).id, session.id);
        expect(await controller.answer(UrgeResult.reduced), isTrue);
        expect(await controller.answer(UrgeResult.strong), isTrue);
        expect(h.container.read(journeyProvider).requireValue.days, isEmpty);
        expect(await controller.answer(UrgeResult.passed), isTrue);
        expect(await controller.answer(UrgeResult.passed), isFalse);
        expect(
          h.container
              .read(journeyProvider)
              .requireValue
              .day(start)!
              .cravingsHandled,
          1,
        );
      });
    },
  );
}
