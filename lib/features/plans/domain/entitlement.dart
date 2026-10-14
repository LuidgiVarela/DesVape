enum SubscriptionStatus { unavailable, inactive, trial, active, expired }

enum AccessStrategy { subscription, freemium }

enum SubscriptionPlan { quarterly, monthly }

class Entitlement {
  const Entitlement({
    this.status = SubscriptionStatus.unavailable,
    this.verified = false,
  });
  final SubscriptionStatus status;

  /// Only the billing provider can attest entitlement. Never a device clock.
  final bool verified;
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

/// The future RevenueCat adapter must bind its customer to this account scope,
/// return verified status and never derive it from user metadata/local dates.
abstract interface class EntitlementSource {
  bool get billingAvailable;
  Future<Entitlement> load();
  Future<Entitlement> restore();
  Future<Entitlement> purchase(SubscriptionPlan plan);
}

class PreviewEntitlementSource implements EntitlementSource {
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
