import 'package:flutter/widgets.dart' show Locale;

import '../../../core/l10n/generated/app_localizations.dart';

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:purchases_flutter/purchases_flutter.dart' as rc;

import '../domain/billing_scope.dart';
import '../domain/entitlement.dart';

class RevenueCatConfig {
  const RevenueCatConfig({
    required this.key,
    required this.entitlement,
    required this.ios,
  });
  final String key, entitlement;
  final bool ios;
  bool get configured =>
      entitlement.trim().isNotEmpty && key.startsWith(ios ? 'appl_' : 'goog_');
  static RevenueCatConfig get environment => RevenueCatConfig(
    key: defaultTargetPlatform == TargetPlatform.iOS
        ? const String.fromEnvironment('REVENUECAT_IOS_PUBLIC_KEY')
        : const String.fromEnvironment('REVENUECAT_ANDROID_PUBLIC_KEY'),
    entitlement: const String.fromEnvironment('REVENUECAT_ENTITLEMENT_ID'),
    ios: defaultTargetPlatform == TargetPlatform.iOS,
  );
}

/// One coordinator for the process-wide native SDK, not one SDK per account.
class RevenueCatBilling {
  RevenueCatBilling(this.config, {this.locale});
  final Locale Function()? locale;
  final RevenueCatConfig config;
  final scope = BillingScope();
  final updates = StreamController<void>.broadcast();
  bool _initialized = false, _disposed = false;
  String? _sdkOwner;
  (String, rc.EntitlementInfo?, rc.VerificationResult)? _lastUpdate;

  RevenueCatSource? bind(String? owner) {
    final epoch = scope.bind(owner);
    if (!config.configured) return null;
    if (owner == null) {
      unawaited(
        scope
            .run(owner, epoch, () async {
              if (_initialized && !await rc.Purchases.isAnonymous) {
                await rc.Purchases.logOut();
              }
              _sdkOwner = null;
            })
            .catchError((Object _) {}),
      );
      return null;
    }
    return RevenueCatSource(this, owner, epoch);
  }

  void _updated(rc.CustomerInfo info) {
    final owner = _sdkOwner;
    if (_disposed || owner == null || owner != scope.owner) return;
    // A new request timestamp alone must not trigger another network refresh.
    final update = (
      owner,
      info.entitlements.all[config.entitlement],
      info.entitlements.verification,
    );
    if (_lastUpdate == update) return;
    _lastUpdate = update;
    updates.add(null);
  }

  Future<T> run<T>(
    String owner,
    int epoch,
    Future<T> Function() action,
  ) => scope.run(owner, epoch, () async {
    if (_disposed) throw const BillingUnavailable();
    if (!_initialized) {
      await rc.Purchases.setLogLevel(rc.LogLevel.error);
      // Avoid SDK error strings that can include IDs being printed to console.
      await rc.Purchases.setLogHandler((_, _) {});
      final options = rc.PurchasesConfiguration(config.key)
        ..appUserID = owner
        ..automaticDeviceIdentifierCollectionEnabled = false
        ..diagnosticsEnabled = false
        ..entitlementVerificationMode =
            rc.EntitlementVerificationMode.informational;
      await rc.Purchases.configure(options);
      _initialized = true;
      if (_disposed) throw const BillingUnavailable();
      rc.Purchases.addCustomerInfoUpdateListener(_updated);
      _sdkOwner = owner;
    }
    if (await rc.Purchases.appUserID != owner) {
      _sdkOwner = null;
      if (!await rc.Purchases.isAnonymous) await rc.Purchases.logOut();
      scope.check(owner, epoch);
      await rc.Purchases.logIn(owner);
      _sdkOwner = owner;
    }
    scope.check(owner, epoch);
    _sdkOwner = owner;
    return action();
  });

  void dispose() {
    _disposed = true;
    if (_initialized) rc.Purchases.removeCustomerInfoUpdateListener(_updated);
    unawaited(updates.close());
  }
}

class RevenueCatSource
    implements EntitlementSource, StoreOfferingSource, EntitlementUpdates {
  RevenueCatSource(this.billing, this.owner, this.epoch);
  final RevenueCatBilling billing;
  final String owner;
  final int epoch;
  final _packages = <SubscriptionPlan, rc.Package>{};
  @override
  bool get billingAvailable => true;
  @override
  Stream<void> get changes => billing.updates.stream;
  Entitlement _status(rc.CustomerInfo info) =>
      revenueCatEntitlement(info, billing.config.entitlement);
  @override
  Future<Entitlement> load() => billing.run(owner, epoch, () async {
    final info = await rc.Purchases.getCustomerInfo();
    final item = info.entitlements.all[billing.config.entitlement];
    final current = _status(info);
      // Keep the SDK's normal offline behavior for active store purchases.
    // A grant or a blocked Android tester needs a fresh server lookup.
    if (item?.store != rc.Store.promotional &&
        (billing.config.ios || current.hasAccess)) {
      return current;
    }
    await rc.Purchases.invalidateCustomerInfoCache();
    return _status(await rc.Purchases.getCustomerInfo());
  });
  @override
  Future<Entitlement> restore() => billing.run(
    owner,
    epoch,
    () async => _status(await rc.Purchases.restorePurchases()),
  );
  @override
  Future<Entitlement> purchase(SubscriptionPlan plan) => billing.run(
    owner,
    epoch,
    () async {
      // Buy the exact package whose price was displayed. Never silently replace
      // it with a changed current offering between display and confirmation.
      final package = _packages[plan];
      if (package == null) throw const BillingUnavailable();
      try {
        final result = await rc.Purchases.purchase(
          rc.PurchaseParams.package(package),
        );
        return _status(result.customerInfo);
      } on PlatformException catch (error) {
        if (rc.PurchasesErrorHelper.getErrorCode(error) ==
            rc.PurchasesErrorCode.purchaseCancelledError) {
          throw const PurchaseCancelled();
        }
        rethrow;
      }
    },
  );
  @override
  Future<List<StoreOffer>> offerings() => billing.run(owner, epoch, () async {
    _packages.clear();
    final current = (await rc.Purchases.getOfferings()).current;
    if (current == null) return [];
    for (final p in current.availablePackages) {
      final plan = switch (p.packageType) {
        rc.PackageType.monthly => SubscriptionPlan.monthly,
        rc.PackageType.threeMonth => SubscriptionPlan.quarterly,
        _ => null,
      };
      if (plan == null) continue;
      final expected = plan == SubscriptionPlan.monthly ? 'P1M' : 'P3M';
      if (p.storeProduct.subscriptionPeriod != expected) continue;
      _packages[plan] = p;
    }
    Map<String, rc.IntroEligibility> eligibility = {};
    if (billing.config.ios && _packages.isNotEmpty) {
      try {
        eligibility =
            await rc.Purchases.checkTrialOrIntroductoryPriceEligibility(
              _packages.values.map((p) => p.storeProduct.identifier).toList(),
            );
      } catch (_) {
        /* Unknown eligibility is never advertised as a trial. */
      }
    }
    final s = lookupAppLocalizations(
      billing.locale?.call() ?? const Locale("pt", "BR"),
    );
    return [
      for (final entry in _packages.entries)
        StoreOffer(
          plan: entry.key,
          price: entry.value.storeProduct.priceString,
          period: entry.key == SubscriptionPlan.monthly
              ? s.billingMonth
              : s.billingThreeMonths,
          eligibleTrialLabel: billing.config.ios
              ? appleTrialLabel(
                  entry.value.storeProduct,
                  eligibility[entry.value.storeProduct.identifier]?.status,
                  strings: s,
                )
              : null, // Android eligibility is confirmed by Play's purchase sheet.
        ),
    ];
  });
}

Entitlement revenueCatEntitlement(rc.CustomerInfo info, String id) {
  final value = info.entitlements.all[id];
  if (info.entitlements.verification == rc.VerificationResult.failed ||
      value?.verification == rc.VerificationResult.failed) {
    return const Entitlement();
  }
  if (value != null && value.isActive && value.store == rc.Store.promotional) {
    // A promotion is issued by RevenueCat, never by offline store verification.
    if (value.verification != rc.VerificationResult.verified) {
      return const Entitlement();
    }
    final expiration = DateTime.tryParse(value.expirationDate ?? '');
    final requested = DateTime.tryParse(info.requestDate);
    if (expiration == null || requested == null) return const Entitlement();
    final remaining = expiration.difference(requested);
    if (remaining <= Duration.zero) {
      return const Entitlement(
        status: SubscriptionStatus.expired,
        verified: true,
      );
    }
    return Entitlement(
      status: SubscriptionStatus.active,
      verified: true,
      promotion: (expiresAt: expiration, remaining: remaining),
    );
  }
  return Entitlement(
    verified: true,
    status: value == null
        ? SubscriptionStatus.inactive
        : !value.isActive
        ? SubscriptionStatus.expired
        : value.periodType == rc.PeriodType.trial
        ? SubscriptionStatus.trial
        : SubscriptionStatus.active,
  );
}

String? appleTrialLabel(
  rc.StoreProduct product,
  rc.IntroEligibilityStatus? status, {
  AppLocalizations? strings,
}) {
  final intro = product.introductoryPrice;
  if (status != rc.IntroEligibilityStatus.introEligibilityStatusEligible ||
      intro == null ||
      intro.price != 0) {
    return null;
  }
  final count = intro.periodNumberOfUnits * intro.cycles;
  if (count <= 0) return null;
  final s = strings ?? lookupAppLocalizations(const Locale('pt', 'BR'));
  return switch (intro.periodUnit) {
    rc.PeriodUnit.day => s.trialPreview(count),
    rc.PeriodUnit.week => s.freeWeeks(count),
    rc.PeriodUnit.month => s.freeMonths(count),
    rc.PeriodUnit.year => s.freeYears(count),
    _ => null,
  };
}
