import 'package:desvape/features/plans/domain/plan_catalog.dart';
import 'package:desvape/features/plans/domain/entitlement.dart';
import 'package:test/test.dart';

void main() {
  test('trial copy has one duration and prices are not fabricated', () {
    expect(SubscriptionPlan.values.map((p) => p.name), [
      'quarterly',
      'monthly',
    ]);
    expect(SubscriptionConfig.trialDays, greaterThan(0));
    expect(SubscriptionConfig.strategy, AccessStrategy.subscription);
    expect(SubscriptionConfig.quarterlyPricePlaceholder, isNull);
    expect(SubscriptionConfig.monthlyPricePlaceholder, isNull);
  });
  test('only verified trial or active status grants subscription access', () {
    for (final status in SubscriptionStatus.values) {
      expect(Entitlement(status: status).hasAccess, isFalse);
      expect(
        Entitlement(status: status, verified: true).hasAccess,
        status == SubscriptionStatus.trial ||
            status == SubscriptionStatus.active,
      );
    }
  });
  test('development preview is distinct from paid access and trial', () {
    const state = SubscriptionState(developmentAccess: true);
    expect(state.canAccess(AccessStrategy.subscription), isTrue);
    expect(state.entitlement.hasAccess, isFalse);
    expect(state.entitlement.status, SubscriptionStatus.unavailable);
  });
  test('future freemium policy can allow basic access without paid status', () {
    const state = SubscriptionState();
    expect(state.canAccess(AccessStrategy.subscription), isFalse);
    expect(state.canAccess(AccessStrategy.freemium), isTrue);
    expect(state.entitlement.hasAccess, isFalse);
  });
  test('preview never purchases, restores or starts a fake trial', () async {
    final source = PreviewEntitlementSource();
    expect(source.billingAvailable, isFalse);
    expect((await source.load()).hasAccess, isFalse);
    await expectLater(source.restore(), throwsA(isA<BillingUnavailable>()));
    await expectLater(
      source.purchase(SubscriptionPlan.quarterly),
      throwsA(isA<BillingUnavailable>()),
    );
  });
}
