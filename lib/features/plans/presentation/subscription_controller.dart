import '../../../core/l10n/app_language.dart';

import 'package:flutter/foundation.dart';

import 'dart:async';

import '../data/revenuecat_billing.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../account/presentation/account_controller.dart';
import '../domain/entitlement.dart';
import '../domain/plan_catalog.dart';
import '../../../core/observability/product_events.dart';

final accessStrategyProvider = Provider((ref) => SubscriptionConfig.strategy);
final subscriptionPreviewProvider = Provider(
  (ref) =>
      kDebugMode &&
      const bool.fromEnvironment(
        'SUBSCRIPTION_DEV_PREVIEW',
        defaultValue: true,
      ),
);
final revenueCatBillingProvider = Provider((ref) {
  final billing = RevenueCatBilling(
    RevenueCatConfig.environment,
    locale: () => ref.read(appLocaleProvider),
  );
  ref.onDispose(billing.dispose);
  return billing;
});
final entitlementSourceProvider = Provider<EntitlementSource>((ref) {
  final owner = ref.watch(accountProvider.select((s) => s.id));
  return ref.watch(revenueCatBillingProvider).bind(owner) ??
      UnavailableEntitlementSource();
});
final subscriptionProvider =
    NotifierProvider<SubscriptionController, SubscriptionState>(
      SubscriptionController.new,
    );
final storeOffersProvider = FutureProvider<List<StoreOffer>>((ref) async {
  final source = ref.watch(entitlementSourceProvider);
  if (source is! StoreOfferingSource) return const [];
  if (source is RevenueCatSource) ref.watch(appLocaleProvider);
  return (source as StoreOfferingSource).offerings();
});
final hasAppAccessProvider = Provider(
  (ref) => ref
      .watch(subscriptionProvider)
      .canAccess(ref.watch(accessStrategyProvider)),
);

class SubscriptionController extends Notifier<SubscriptionState> {
  Object? _generation;
  bool _refreshing = false;
  int _storeOperation = 0;
  final _clock = Stopwatch()..start();
  ({DateTime expiresAt, Duration at})? _deadline;
  Timer? _promotionExpiry, _promotionRefresh;
  Future<void> refresh() async {
    final deadline = _deadline;
    if (state.entitlement.promotion != null &&
        deadline != null &&
        _clock.elapsed >= deadline.at) {
      _expirePromotion();
    }
    if (state.loading || _refreshing || _generation == null) return;
    await _refresh(ref.read(entitlementSourceProvider), _generation!);
  }

  @override
  SubscriptionState build() {
    ref.watch(accountProvider.select((s) => s.localScope));
    final source = ref.watch(entitlementSourceProvider);
    final generation = Object();
    _generation = generation;
    _refreshing = false;
    _deadline = null;
    ref.onDispose(_cancelPromotionTimers);
    if (source is EntitlementUpdates) {
      final listener = (source as EntitlementUpdates).changes.listen(
        (_) => unawaited(refresh()),
      );
      ref.onDispose(listener.cancel);
    }
    Future<void>(() => _refresh(source, generation));
    return const SubscriptionState(loading: true);
  }

  Future<void> _refresh(EntitlementSource source, Object generation) async {
    if (!ref.mounted || !identical(_generation, generation)) return;
    final operation = _storeOperation;
    _refreshing = true;
    try {
      final entitlement = await source.load();
      if (ref.mounted &&
          identical(_generation, generation) &&
          _storeOperation == operation) {
        _setEntitlement(
          entitlement,
          developmentAccess: state.developmentAccess,
        );
        if (state.entitlement.hasAccess) {
          productTelemetry.event(ProductEvent.subscriptionActive);
        }
      }
    } catch (_) {
      productTelemetry.failure(FailureArea.subscription);
      if (ref.mounted &&
          identical(_generation, generation) &&
          _storeOperation == operation) {
        _cancelPromotionTimers();
        state = const SubscriptionState(failed: true);
      }
    } finally {
      if (identical(_generation, generation)) _refreshing = false;
    }
  }

  void _cancelPromotionTimers() {
    _promotionExpiry?.cancel();
    _promotionRefresh?.cancel();
  }

  void _expirePromotion() {
    _cancelPromotionTimers();
    state = SubscriptionState(
      entitlement: const Entitlement(
        status: SubscriptionStatus.expired,
        verified: true,
      ),
      loading: state.loading,
      developmentAccess: state.developmentAccess,
    );
  }

  void _setEntitlement(
    Entitlement entitlement, {
    bool developmentAccess = false,
  }) {
    _cancelPromotionTimers();
    final promotion = entitlement.promotion;
    if (promotion != null) {
      final now = _clock.elapsed;
      final candidate = now + promotion.remaining;
      final previous = _deadline;
      // Reading the same expiry again cannot extend its monotonic deadline.
      final at =
          previous != null &&
              previous.expiresAt == promotion.expiresAt &&
              previous.at < candidate
          ? previous.at
          : candidate;
      _deadline = (expiresAt: promotion.expiresAt, at: at);
      final remaining = at - now;
      if (remaining <= Duration.zero) {
        entitlement = const Entitlement(
          status: SubscriptionStatus.expired,
          verified: true,
        );
      } else {
        _promotionExpiry = Timer(remaining, () {
          _expirePromotion();
          unawaited(refresh());
        });
        const refreshInterval = Duration(minutes: 5);
        if (remaining > refreshInterval) {
          _promotionRefresh = Timer.periodic(
            refreshInterval,
            (_) => unawaited(refresh()),
          );
        }
      }
    }
    state = SubscriptionState(
      entitlement: entitlement,
      developmentAccess: developmentAccess,
    );
  }

  void allowDevelopmentPreview() {
    if (!ref.read(subscriptionPreviewProvider)) return;
    state = SubscriptionState(
      entitlement: state.entitlement,
      developmentAccess: true,
      loading: state.loading,
    );
  }

  Future<void> purchase(SubscriptionPlan plan) async {
    if (state.loading) return;
    _storeOperation++;
    final generation = _generation;
    final previous = state;
    state = SubscriptionState(
      entitlement: previous.entitlement,
      loading: true,
      developmentAccess: previous.developmentAccess,
    );
    try {
      final next = await ref.read(entitlementSourceProvider).purchase(plan);
      if (ref.mounted && identical(_generation, generation)) {
        _setEntitlement(next);
        if (state.entitlement.hasAccess) {
          productTelemetry.event(ProductEvent.purchaseCompleted);
          productTelemetry.event(
            next.status == SubscriptionStatus.trial
                ? ProductEvent.trialStarted
                : ProductEvent.subscriptionActive,
          );
        }
      }
    } catch (_) {
      if (ref.mounted && identical(_generation, generation)) {
        state = SubscriptionState(
          entitlement: state.entitlement,
          developmentAccess: previous.developmentAccess,
          failed: previous.failed,
        );
      }
      rethrow;
    }
  }

  Future<void> restore() async {
    if (state.loading) return;
    _storeOperation++;
    final generation = _generation;
    final previous = state;
    state = SubscriptionState(
      entitlement: previous.entitlement,
      loading: true,
      developmentAccess: previous.developmentAccess,
    );
    try {
      productTelemetry.event(ProductEvent.restorePurchase);
      final entitlement = await ref.read(entitlementSourceProvider).restore();
      if (ref.mounted && identical(_generation, generation)) {
        _setEntitlement(
          entitlement,
          developmentAccess: previous.developmentAccess,
        );
      }
    } catch (_) {
      if (ref.mounted && identical(_generation, generation)) {
        state = SubscriptionState(
          entitlement: state.entitlement,
          developmentAccess: previous.developmentAccess,
          failed: previous.failed,
        );
      }
      rethrow;
    }
  }
}
