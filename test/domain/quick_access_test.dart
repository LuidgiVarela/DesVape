import 'package:desvape/features/quick_access/domain/quick_access_request.dart';
import 'package:test/test.dart';

void main() {
  const id = 'A4A90000-0000-4000-8000-000000000001';
  const base = 'br.com.desvape.desvape://quick-access';
  final now = DateTime(2026, 10, 24, 12);

  test(
    'only official quick-access URLs/actions and valid IDs are accepted',
    () {
      final puff = QuickAccessRequest.parse('$base/puff?id=$id')!;
      expect(puff.action, QuickAccessAction.puff);
      expect(puff.location, '/acesso-rapido/puff?id=${id.toLowerCase()}');
      expect(
        QuickAccessRequest.parse('$base/craving?id=$id')!.location,
        '/vontade',
      );
      for (final invalid in [
        'https://example.com/quick-access/puff?id=$id',
        'br.com.desvape.desvape://auth/reset-password?id=$id',
        '$base/delete?id=$id',
        '$base/puff',
        '$base/puff?id=not-an-id',
        '$base/puff?id=$id&id=$id',
        '$base/puff?id=$id#token',
        'br.com.desvape.desvape://user@quick-access/puff?id=$id',
        'br.com.desvape.desvape://quick-access:80/puff?id=$id',
      ]) {
        expect(QuickAccessRequest.parse(invalid), isNull, reason: invalid);
      }
    },
  );

  test(
    'cold-start request waits for auth/onboarding/entitlement readiness',
    () {
      final inbox = QuickAccessInbox();
      expect(inbox.receive('$base/craving?id=$id', now), isTrue);
      expect(inbox.take(now, ready: false), isNull);
      expect(inbox.take(now, ready: true)!.action, QuickAccessAction.craving);
      expect(inbox.take(now, ready: true), isNull);
    },
  );

  test('duplicate delivery is ignored, including after consumption', () {
    final inbox = QuickAccessInbox();
    inbox.receive('$base/puff?id=$id', now);
    expect(inbox.receive('$base/puff?id=$id', now), isFalse);
    expect(inbox.take(now, ready: true), isNotNull);
    expect(inbox.receive('$base/puff?id=$id', now), isFalse);
    expect(inbox.take(now, ready: true), isNull);
  });

  test('last explicit action wins and another action remains accessible', () {
    final inbox = QuickAccessInbox();
    inbox.receive('$base/puff?id=$id', now);
    inbox.receive('$base/craving?id=$id', now);
    expect(inbox.take(now, ready: true)!.action, QuickAccessAction.craving);
  });

  test('expired requests cannot unexpectedly navigate after a long login', () {
    final inbox = QuickAccessInbox();
    inbox.receive('$base/puff?id=$id', now);
    expect(inbox.take(now.add(QuickAccessInbox.lifetime), ready: true), isNull);
  });

  test('logout/account switch clears pending request', () {
    final inbox = QuickAccessInbox();
    inbox.receive('$base/puff?id=$id', now);
    inbox.clear();
    expect(inbox.take(now, ready: true), isNull);
  });
}
