import 'entitlement.dart';

abstract final class SubscriptionConfig {
  static const strategy = AccessStrategy.subscription;

  /// Presentation proposal only. Actual duration/eligibility comes from store offers.
  static const trialDays = 3;

  /// No fictitious currency amounts. Replace with localized store offerings.
  static const String? quarterlyPricePlaceholder = null;
  static const String? monthlyPricePlaceholder = null;
}
