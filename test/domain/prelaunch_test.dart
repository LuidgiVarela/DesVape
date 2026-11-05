import 'package:desvape/core/notifications/notification_plan.dart';
import 'package:desvape/core/notifications/notification_schedule.dart';
import 'package:desvape/core/observability/product_events.dart';
import 'package:desvape/features/account/domain/delete_account.dart';
import 'package:test/test.dart';

class Events implements ProductEventSink {
  final events = <ProductEvent>[];
  @override
  void event(ProductEvent event) => events.add(event);
  @override
  void failure(FailureArea area) {}
}

void main() {
  test(
    'schedule is finite, deterministic, unique and follows chosen frequency',
    () {
      final now = DateTime(2026, 10, 13, 8);
      for (final f in NotificationFrequency.values) {
        final plan = notificationSchedule(now, f);
        expect(plan.length, 14 * f.index);
        expect(plan.map((r) => r.id).toSet().length, plan.length);
        expect(plan.every((r) => r.at.isAfter(now)), isTrue);
        expect(
          notificationSchedule(now, f).map((r) => r.body),
          plan.map((r) => r.body),
        );
        if (f != NotificationFrequency.off) {
          expect(plan.first.body, isNot(plan[f.index].body));
        }
      }
      expect(
        notificationSchedule(
          DateTime(2026, 10, 13, 21),
          NotificationFrequency.threeTimes,
        ),
        hasLength(39),
      );
    },
  );
  test(
    'deletion requires confirmation and preserves local data on remote error',
    () async {
      var erased = false;
      final op = DeleteAccount(
        remote: () async => throw StateError('network'),
        local: () async {
          erased = true;
        },
        signOut: () async {},
      );
      await expectLater(op.execute(confirmed: false), throwsArgumentError);
      await expectLater(op.execute(confirmed: true), throwsStateError);
      expect(erased, isFalse);
    },
  );
  test(
    'cleanup retries after remote deletion without needing a now-invalid JWT',
    () async {
      var remote = 0, local = 0, logout = 0;
      final op = DeleteAccount(
        remote: () async {
          remote++;
        },
        local: () async {
          if (++local == 1) throw StateError('disk');
        },
        signOut: () async {
          logout++;
        },
      );
      await expectLater(op.execute(confirmed: true), throwsStateError);
      await op.execute(confirmed: true);
      expect([remote, local, logout], [1, 2, 1]);
    },
  );
  test('analytics accepts only allowlisted events, not arbitrary sensitive payloads', () {
    final sink = Events();
    final telemetry = ProductTelemetry(sink);
    telemetry.event(ProductEvent.accountDeleted);
    expect(sink.events, [ProductEvent.accountDeleted]);
  });
}
