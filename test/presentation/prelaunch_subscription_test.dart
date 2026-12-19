import 'dart:async';

import 'package:desvape/features/account/domain/account_repository.dart';
import 'package:desvape/features/account/presentation/account_controller.dart';
import 'package:desvape/features/plans/data/revenuecat_billing.dart';
import 'package:desvape/features/plans/domain/entitlement.dart';
import 'package:desvape/features/plans/presentation/subscription_controller.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:purchases_flutter/purchases_flutter.dart' as rc;

import 'account_test.dart' show FakeAccountRepository;

class StoreFake implements EntitlementSource, StoreOfferingSource {
  Object? failure;
  Object? loadFailure;
  Future<Entitlement>? pendingLoad;
  Future<Entitlement>? pendingPurchase;
  int purchaseCalls = 0;
  Entitlement value = const Entitlement(
    status: SubscriptionStatus.inactive,
    verified: true,
  );
  @override
  bool get billingAvailable => true;
  @override
  Future<Entitlement> load() async {
    if (loadFailure != null) throw loadFailure!;
    return pendingLoad ?? value;
  }

  @override
  Future<List<StoreOffer>> offerings() async => [];
  @override
  Future<Entitlement> purchase(SubscriptionPlan plan) async {
    purchaseCalls++;
    if (failure != null) throw failure!;
    return pendingPurchase ?? value;
  }

  @override
  Future<Entitlement> restore() async {
    if (failure != null) throw failure!;
    return value;
  }
}

const _requestDate = '2026-12-19T00:00:00Z';
const _endDate = '2027-01-18T00:00:00Z';

Map<String, Object?> _customer(
  String owner, {
  bool promotional = false,
  String? expiration = _endDate,
  String verification = 'VERIFIED',
}) {
  final items = <String, Object?>{
    if (promotional)
      'plus': {
        'identifier': 'plus',
        'isActive': true,
        'willRenew': false,
        'latestPurchaseDate': _requestDate,
        'originalPurchaseDate': _requestDate,
        'productIdentifier': 'rc_promo_plus',
        'isSandbox': false,
        'store': 'PROMOTIONAL',
        'expirationDate': expiration,
        'verification': verification,
      },
  };
  return {
    'entitlements': {
      'all': items,
      'active': items,
      'verification': verification,
    },
    'allPurchaseDates': {},
    'activeSubscriptions': [],
    'allPurchasedProductIdentifiers': [],
    'nonSubscriptionTransactions': [],
    'firstSeen': _requestDate,
    'originalAppUserId': owner,
    'allExpirationDates': {},
    'requestDate': _requestDate,
  };
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'promotion uses verified RevenueCat dates and grants no store trial',
    () {
      Entitlement read({
        String? expiration = _endDate,
        String verification = 'VERIFIED',
      }) => revenueCatEntitlement(
        rc.CustomerInfo.fromJson(
          _customer(
            'account-a',
            promotional: true,
            expiration: expiration,
            verification: verification,
          ),
        ),
        'plus',
      );
      expect(read().status, SubscriptionStatus.active);
      expect(read().promotion?.remaining, const Duration(days: 30));
      expect(read(expiration: _requestDate).status, SubscriptionStatus.expired);
      expect(read(expiration: null).hasAccess, isFalse);
      expect(read(verification: 'NOT_REQUESTED').hasAccess, isFalse);
      expect(read(verification: 'VERIFIED_ON_DEVICE').hasAccess, isFalse);
    },
  );

  test(
    'Android refresh finds a grant without purchase and never carries it to B',
    () async {
      const channel = MethodChannel('purchases_flutter');
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      final calls = <String>[];
      var owner = '';
      var grantOnServer = true;
      var serveFresh = false;
      messenger.setMockMethodCallHandler(channel, (call) async {
        calls.add(call.method);
        switch (call.method) {
          case 'setLogLevel':
          case 'setLogHandler':
            return null;
          case 'setupPurchases':
            owner = call.arguments['appUserId'] as String;
            return null;
          case 'getAppUserID':
            return owner;
          case 'isAnonymous':
            return owner == 'anonymous';
          case 'logOut':
            owner = 'anonymous';
            return _customer(owner);
          case 'logIn':
            owner = call.arguments['appUserID'] as String;
            serveFresh = false;
            return {'customerInfo': _customer(owner), 'created': false};
          case 'invalidateCustomerInfoCache':
            serveFresh = true;
            return null;
          case 'getCustomerInfo':
            final active =
                owner == 'account-a' &&
                (serveFresh ? grantOnServer : !grantOnServer);
            serveFresh = false;
            return _customer(owner, promotional: active);
          default:
            fail('Unexpected SDK call ${call.method}');
        }
      });
      final billing = RevenueCatBilling(
        const RevenueCatConfig(
          key: 'goog_mock',
          entitlement: 'plus',
          ios: false,
        ),
      );
      addTearDown(() {
        billing.dispose();
        messenger.setMockMethodCallHandler(channel, null);
      });
      final a = billing.bind('account-a')!;
      expect((await a.load()).hasAccess, isTrue);
      expect(owner, 'account-a');
      grantOnServer = false;
      expect(
        (await a.load()).hasAccess,
        isFalse,
        reason: 'a revoked cache cannot grant access',
      );
      expect(billing.bind(null), isNull);
      await Future<void>.delayed(Duration.zero);
      expect(owner, 'anonymous');
      final b = billing.bind('account-b')!;
      await expectLater(a.load(), throwsStateError);
      expect((await b.load()).hasAccess, isFalse);
      expect(owner, 'account-b');
      expect(
        calls.where((method) => method == 'invalidateCustomerInfoCache'),
        hasLength(3),
      );
    },
  );

  test(
    'a promotion expires locally while its revalidation is still pending',
    () async {
      final source = StoreFake()
        ..value = Entitlement(
          status: SubscriptionStatus.active,
          verified: true,
          promotion: (
            expiresAt: DateTime.parse(_endDate),
            remaining: const Duration(milliseconds: 45),
          ),
        );
      final container = ProviderContainer(
        overrides: [entitlementSourceProvider.overrideWithValue(source)],
      );
      addTearDown(container.dispose);
      final expired = Completer<void>();
      container.listen(subscriptionProvider, (_, next) {
        if (next.entitlement.status == SubscriptionStatus.expired &&
            !expired.isCompleted) {
          expired.complete();
        }
      });
      await Future<void>.delayed(Duration.zero);
      expect(container.read(hasAppAccessProvider), isTrue);
      final stale = Completer<Entitlement>();
      source.pendingLoad = stale.future;
      await expired.future.timeout(const Duration(seconds: 2));
      expect(container.read(hasAppAccessProvider), isFalse);
      stale.complete(source.value);
      await Future<void>.delayed(Duration.zero);
      expect(container.read(hasAppAccessProvider), isFalse);
    },
  );

  test('cancelled renewal retains premium until the store reports expiry', () {
    const date = '2026-12-17T00:00:00Z';
    Entitlement status(bool isActive) {
      final value = rc.EntitlementInfo(
        'plus',
        isActive,
        false,
        date,
        date,
        'monthly',
        true,
        unsubscribeDetectedAt: date,
      );
      final info = rc.CustomerInfo(
        rc.EntitlementInfos({'plus': value}, {if (isActive) 'plus': value}),
        {},
        [],
        [],
        [],
        date,
        'account-a',
        {},
        date,
      );
      return revenueCatEntitlement(info, 'plus');
    }

    expect(status(true).hasAccess, isTrue);
    expect(status(false).status, SubscriptionStatus.expired);
    expect(status(false).hasAccess, isFalse);
  });

  test(
    'same UID keeps access across session events; offline errors fail closed',
    () async {
      final repo = FakeAccountRepository()
        ..session = const AccountSession(id: 'account-a');
      final subscriber = StoreFake()
        ..value = const Entitlement(
          status: SubscriptionStatus.active,
          verified: true,
        );
      final offline = StoreFake()..loadFailure = StateError('offline');
      final container = ProviderContainer(
        overrides: [
          accountRepositoryProvider.overrideWithValue(repo),
          entitlementSourceProvider.overrideWith(
            (ref) =>
                ref.watch(accountProvider.select((session) => session.id)) ==
                    'account-a'
                ? subscriber
                : offline,
          ),
        ],
      );
      addTearDown(() async {
        container.dispose();
        await repo.events.close();
      });
      final controller = container.read(subscriptionProvider.notifier);
      await Future<void>.delayed(Duration.zero);
      expect(container.read(hasAppAccessProvider), isTrue);

      repo.events.add(
        const AccountSession(id: 'account-a', email: 'qa@example.com'),
      );
      await Future<void>.delayed(Duration.zero);
      expect(container.read(hasAppAccessProvider), isTrue);
      subscriber.loadFailure = StateError('offline');
      await controller.refresh();
      expect(container.read(hasAppAccessProvider), isFalse);
      expect(container.read(subscriptionProvider).failed, isTrue);

      subscriber.loadFailure = null;
      await controller.refresh();
      expect(container.read(hasAppAccessProvider), isTrue);
      repo.events.add(const AccountSession(id: 'account-b'));
      expect(container.read(hasAppAccessProvider), isFalse);
      await Future<void>.delayed(Duration.zero);
      expect(container.read(subscriptionProvider).failed, isTrue);
    },
  );

  test('an older refresh cannot unlock a pending purchase button', () async {
    final source = StoreFake();
    final container = ProviderContainer(
      overrides: [entitlementSourceProvider.overrideWithValue(source)],
    );
    addTearDown(container.dispose);
    final controller = container.read(subscriptionProvider.notifier);
    await Future<void>.delayed(Duration.zero);

    final refreshResult = Completer<Entitlement>();
    final purchaseResult = Completer<Entitlement>();
    source.pendingLoad = refreshResult.future;
    source.pendingPurchase = purchaseResult.future;
    final refresh = controller.refresh();
    final purchase = controller.purchase(SubscriptionPlan.monthly);
    refreshResult.complete(source.value);
    await refresh;
    final loading = container.read(subscriptionProvider).loading;
    final duplicate = controller.purchase(SubscriptionPlan.monthly);
    purchaseResult.complete(
      const Entitlement(status: SubscriptionStatus.active, verified: true),
    );
    await Future.wait([purchase, duplicate]);
    expect(loading, isTrue);
    expect(source.purchaseCalls, 1);
    expect(container.read(hasAppAccessProvider), isTrue);
  });

  test('missing offering and failed/cancelled purchase never grant access; restore requires verified entitlement', () async {
    final source = StoreFake();
    final container = ProviderContainer(
      overrides: [entitlementSourceProvider.overrideWithValue(source)],
    );
    addTearDown(container.dispose);
    container.read(subscriptionProvider);
    await Future<void>.delayed(Duration.zero);
    expect(await container.read(storeOffersProvider.future), isEmpty);
    expect(container.read(hasAppAccessProvider), isFalse);
    for (final error in [
      const PurchaseCancelled(),
      const BillingUnavailable(),
      StateError('offline'),
    ]) {
      source.failure = error;
      await expectLater(
        container
            .read(subscriptionProvider.notifier)
            .purchase(SubscriptionPlan.quarterly),
        throwsA(same(error)),
      );
      expect(container.read(hasAppAccessProvider), isFalse);
      expect(container.read(subscriptionProvider).loading, isFalse);
    }
    source.failure = null;
    source.value = const Entitlement(
      status: SubscriptionStatus.active,
      verified: true,
    );
    await container.read(subscriptionProvider.notifier).restore();
    expect(container.read(hasAppAccessProvider), isTrue);
    source.value = const Entitlement(
      status: SubscriptionStatus.expired,
      verified: true,
    );
    await container.read(subscriptionProvider.notifier).refresh();
    expect(container.read(hasAppAccessProvider), isFalse);
  });
}
