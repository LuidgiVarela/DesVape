import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../account/presentation/account_controller.dart';
import '../domain/entitlement.dart';
import '../domain/plan_catalog.dart';

final accessStrategyProvider = Provider((ref) => SubscriptionConfig.strategy);
final subscriptionPreviewProvider = Provider(
  (ref) =>
      kDebugMode &&
      const bool.fromEnvironment(
        'SUBSCRIPTION_DEV_PREVIEW',
        defaultValue: true,
      ),
);
final entitlementSourceProvider = Provider<EntitlementSource>((ref) {
  ref.watch(accountProvider.select((s) => s.localScope));
  return PreviewEntitlementSource();
});
final subscriptionProvider =
    NotifierProvider<SubscriptionController, SubscriptionState>(
      SubscriptionController.new,
    );
final hasAppAccessProvider = Provider(
  (ref) => ref
      .watch(subscriptionProvider)
      .canAccess(ref.watch(accessStrategyProvider)),
);

class SubscriptionController extends Notifier<SubscriptionState> {
  Object? _generation;
  @override
  SubscriptionState build() {
    ref.watch(accountProvider.select((s) => s.localScope));
    final source = ref.watch(entitlementSourceProvider);
    final generation = Object();
    _generation = generation;
    Future<void>(() => _refresh(source, generation));
    return const SubscriptionState(loading: true);
  }

  Future<void> _refresh(EntitlementSource source, Object generation) async {
    if (!ref.mounted || !identical(_generation, generation)) return;
    try {
      final entitlement = await source.load();
      if (ref.mounted && identical(_generation, generation)) {
        state = SubscriptionState(
          entitlement: entitlement,
          developmentAccess: state.developmentAccess,
        );
      }
    } catch (_) {
      if (ref.mounted && identical(_generation, generation)) {
        state = const SubscriptionState(failed: true);
      }
    }
  }

  void allowDevelopmentPreview() {
    if (!ref.read(subscriptionPreviewProvider)) return;
    state = SubscriptionState(
      entitlement: state.entitlement,
      developmentAccess: true,
      loading: state.loading,
    );
  }

  Future<void> restore() async {
    if (state.loading) return;
    final generation = _generation;
    final previous = state;
    state = SubscriptionState(
      entitlement: previous.entitlement,
      loading: true,
      developmentAccess: previous.developmentAccess,
    );
    try {
      final entitlement = await ref.read(entitlementSourceProvider).restore();
      if (ref.mounted && identical(_generation, generation)) {
        state = SubscriptionState(
          entitlement: entitlement,
          developmentAccess: previous.developmentAccess,
        );
      }
    } catch (_) {
      if (ref.mounted && identical(_generation, generation)) state = previous;
      rethrow;
    }
  }
}
