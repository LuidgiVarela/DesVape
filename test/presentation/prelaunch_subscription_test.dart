import 'dart:async';

import 'package:desvape/features/account/domain/account_repository.dart';
import 'package:desvape/features/account/presentation/account_controller.dart';
import 'package:desvape/features/plans/data/revenuecat_billing.dart';
import 'package:desvape/features/plans/domain/entitlement.dart';
import 'package:desvape/features/plans/presentation/subscription_controller.dart';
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

void main() {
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
