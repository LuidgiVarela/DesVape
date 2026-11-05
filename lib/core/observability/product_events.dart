enum ProductEvent {
  appOpen,
  signupStarted,
  signupCompleted,
  onboardingStarted,
  onboardingCompleted,
  cravingStarted,
  cravingActivitySelected,
  cravingCompleted,
  paywallViewed,
  trialStarted,
  purchaseCompleted,
  restorePurchase,
  subscriptionActive,
  accountDeleted,
}

enum FailureArea { auth, subscription, storage, notifications, unhandled }

/// Deliberately has no arbitrary payload, identifiers or exception strings.
/// No external collector is configured; attaching one requires privacy review.
abstract interface class ProductEventSink {
  void event(ProductEvent event);
  void failure(FailureArea area);
}

class NoopProductEventSink implements ProductEventSink {
  const NoopProductEventSink();
  @override
  void event(ProductEvent event) {}
  @override
  void failure(FailureArea area) {}
}

class ProductTelemetry {
  ProductTelemetry([this.sink = const NoopProductEventSink()]);
  final ProductEventSink sink;
  void event(ProductEvent event) {
    try {
      sink.event(event);
    } catch (_) {
      /* Never block product work. */
    }
  }

  void failure(FailureArea area) {
    try {
      sink.failure(area);
    } catch (_) {
      /* Never recurse on logging errors. */
    }
  }
}

final productTelemetry = ProductTelemetry();
