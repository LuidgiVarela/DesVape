enum SubscriptionStatus { unavailable, inactive, trial, active, expired }

enum AccessStrategy { subscription, freemium }

enum SubscriptionPlan { quarterly, monthly }

class Entitlement {
  const Entitlement({
    this.status = SubscriptionStatus.unavailable,
    this.verified = false,
    this.promotion,
  });
  final SubscriptionStatus status;

  /// Only the billing provider can attest entitlement. Never a device clock.
  final bool verified;

  /// Server timestamps for a temporary grant, expressed as a remaining duration.
  final ({DateTime expiresAt, Duration remaining})? promotion;
  bool get hasAccess =>
      verified &&
      (status == SubscriptionStatus.trial ||
          status == SubscriptionStatus.active);
}

class SubscriptionState {
  const SubscriptionState({
    this.entitlement = const Entitlement(),
    this.loading = false,
    this.developmentAccess = false,
    this.failed = false,
  });
  final Entitlement entitlement;
  final bool loading;
  final bool developmentAccess;
  final bool failed;
  bool canAccess(AccessStrategy strategy) =>
      strategy == AccessStrategy.freemium ||
      entitlement.hasAccess ||
      developmentAccess;
}

class BillingUnavailable implements Exception {
  const BillingUnavailable();
}

class PurchaseCancelled implements Exception {
  const PurchaseCancelled();
}

/// Display data must be supplied by the store adapter, never by UI prices.
class StoreOffer {
  const StoreOffer({
    required this.plan,
    required this.price,
    required this.period,
    this.eligibleTrialLabel,
  });
  final SubscriptionPlan plan;
  final String price, period;

  /// Null unless the store positively confirms this user's eligibility.
  final String? eligibleTrialLabel;
}

abstract interface class StoreOfferingSource {
  Future<List<StoreOffer>> offerings();
}

abstract interface class EntitlementUpdates {
  Stream<void> get changes;
}

/// The future RevenueCat adapter must bind its customer to this account scope,
/// return verified status and never derive it from user metadata/local dates.
abstract interface class EntitlementSource {
  bool get billingAvailable;
  Future<Entitlement> load();
  Future<Entitlement> restore();
  Future<Entitlement> purchase(SubscriptionPlan plan);
}

class UnavailableEntitlementSource implements EntitlementSource {
  @override
  bool get billingAvailable => false;
  @override
  Future<Entitlement> load() async => const Entitlement();
  @override
  Future<Entitlement> restore() async => throw const BillingUnavailable();
  @override
  Future<Entitlement> purchase(SubscriptionPlan plan) async =>
      throw const BillingUnavailable();
}

class PreviewEntitlementSource extends UnavailableEntitlementSource {}
