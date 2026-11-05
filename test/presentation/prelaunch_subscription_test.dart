import 'package:desvape/features/plans/domain/entitlement.dart';
import 'package:desvape/features/plans/presentation/subscription_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class StoreFake implements EntitlementSource, StoreOfferingSource {
  Object? failure;
  Entitlement value = const Entitlement(
    status: SubscriptionStatus.inactive,
    verified: true,
  );
  @override
  bool get billingAvailable => true;
  @override
  Future<Entitlement> load() async => value;
  @override
  Future<List<StoreOffer>> offerings() async => [];
  @override
  Future<Entitlement> purchase(SubscriptionPlan plan) async {
    if (failure != null) throw failure!;
    return value;
  }

  @override
  Future<Entitlement> restore() async {
    if (failure != null) throw failure!;
    return value;
  }
}

void main() {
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
