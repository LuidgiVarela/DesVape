import 'dart:async';
import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:test/test.dart';
import 'package:desvape/features/account/domain/apple_challenge.dart';
import 'package:desvape/features/plans/domain/billing_scope.dart';

void main() {
  test('Apple uses independent nonce/state and SHA256 challenge', () {
    final a = AppleChallenge(), b = AppleChallenge();
    expect(base64Url.decode(base64Url.normalize(a.nonce)).length, 32);
    expect(a.hashedNonce, sha256.convert(utf8.encode(a.nonce)).toString());
    expect(a.nonce, isNot(a.state));
    expect(a.nonce, isNot(b.nonce));
    expect(a.accepts(a.state), isTrue);
    expect(a.accepts(null), isFalse);
    expect(a.accepts(b.state), isFalse);
  });

  test('Billing operations serialize and recover after an error', () async {
    final scope = BillingScope();
    final epoch = scope.bind('one');
    final gate = Completer<void>();
    final order = <int>[];
    final first = scope.run('one', epoch, () async {
      order.add(1);
      await gate.future;
      throw StateError('expected');
    });
    final expectation = expectLater(first, throwsStateError);
    final second = scope.run('one', epoch, () async => order.add(2));
    await Future<void>.delayed(Duration.zero);
    expect(order, [1]);
    gate.complete();
    await expectation;
    await second;
    expect(order, [1, 2]);
  });

  test('Account change rejects old result and queued purchase', () async {
    final scope = BillingScope();
    final epoch = scope.bind('one');
    final gate = Completer<void>();
    var purchased = false;
    final running = scope.run('one', epoch, () async {
      await gate.future;
      return 'old entitlement';
    });
    final queued = scope.run('one', epoch, () async => purchased = true);
    final oldResult = expectLater(running, throwsStateError);
    final oldPurchase = expectLater(queued, throwsStateError);
    await Future<void>.delayed(Duration.zero);
    final nextEpoch = scope.bind('two');
    gate.complete();
    await Future.wait([oldResult, oldPurchase]);
    expect(purchased, isFalse);
    expect(await scope.run('two', nextEpoch, () async => 'new'), 'new');
  });

  test(
    'Logout invalidates scope even after logging back into same account',
    () {
      final scope = BillingScope();
      final epoch = scope.bind('one');
      expect(scope.bind('one'), epoch);
      scope.bind(null);
      scope.bind('one');
      expect(() => scope.check('one', epoch), throwsStateError);
    },
  );
}
