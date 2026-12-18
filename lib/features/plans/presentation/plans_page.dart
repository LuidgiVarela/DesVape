import '../../../core/l10n/localized_context.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/generated/app_localizations.dart';
import '../../../shared/widgets/app_page.dart';
import '../../../shared/widgets/app_sheet.dart';
import '../../../shared/widgets/journey_visuals.dart';
import '../domain/entitlement.dart';
import '../domain/plan_catalog.dart';
import 'subscription_controller.dart';
import '../../../core/config/app_config.dart';
import '../../../core/config/external_links.dart';
import '../../../core/observability/product_events.dart';

class PlansPage extends ConsumerStatefulWidget {
  const PlansPage({super.key});
  @override
  ConsumerState<PlansPage> createState() => _PlansPageState();
}

class _PlansPageState extends ConsumerState<PlansPage> {
  SubscriptionPlan _selected = SubscriptionPlan.quarterly;
  String? _feedback;
  @override
  void initState() {
    super.initState();
    productTelemetry.event(ProductEvent.paywallViewed);
  }

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final state = ref.watch(subscriptionProvider);
    final access = ref.watch(hasAppAccessProvider);
    final available = ref.watch(entitlementSourceProvider).billingAvailable;
    final offersState = ref.watch(storeOffersProvider);
    final offers = offersState.value ?? const <StoreOffer>[];
    StoreOffer? offerFor(SubscriptionPlan plan) {
      for (final offer in offers) {
        if (offer.plan == plan) return offer;
      }
      return null;
    }

    final selectedOffer = offerFor(_selected);
    final preview = !available && ref.watch(subscriptionPreviewProvider);
    void close() => context.canPop() ? context.pop() : context.go('/hoje');
    return Scaffold(
      appBar: AppBar(
        title: Text(s.appName),
        automaticallyImplyLeading: false,
        leading: access
            ? IconButton(
                onPressed: close,
                tooltip: s.backToApp,
                icon: const Icon(Icons.close_rounded),
              )
            : null,
      ),
      body: AppPage(
        children: [
          PageHeading(title: s.paywallTitle),
          Text(
            preview
                ? s.trialFullAccess(SubscriptionConfig.trialDays)
                : context.l10n.paywallSubtitle,
            style: theme.textTheme.bodyLarge,
          ),
          const SizedBox(height: 24),
          for (final item in [
            (Icons.check_rounded, s.paywallProgress),
            (Icons.check_rounded, s.paywallCraving),
            (Icons.check_rounded, s.paywallHistory),
          ])
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                children: [
                  Icon(item.$1, color: theme.colorScheme.primary, size: 20),
                  const SizedBox(width: 12),
                  Expanded(child: Text(item.$2)),
                ],
              ),
            ),
          const SizedBox(height: 16),
          Text(
            preview
                ? s.trialPreview(SubscriptionConfig.trialDays)
                : (selectedOffer?.eligibleTrialLabel ??
                      context.l10n.fullAccess),
            style: theme.textTheme.titleLarge,
          ),
          const SizedBox(height: 16),
          for (final plan in SubscriptionPlan.values)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Semantics(
                selected: _selected == plan,
                child: OutlinedButton(
                  key: Key('plan-${plan.name}'),
                  onPressed: () => setState(() => _selected = plan),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.all(20),
                    backgroundColor: _selected == plan
                        ? theme.colorScheme.primaryContainer
                        : theme.colorScheme.surface,
                    side: BorderSide(
                      color: _selected == plan
                          ? theme.colorScheme.primary
                          : theme.colorScheme.outlineVariant,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        _selected == plan
                            ? Icons.radio_button_checked
                            : Icons.radio_button_unchecked,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              plan == SubscriptionPlan.quarterly
                                  ? s.quarterlyPlan
                                  : s.monthlyPlan,
                              style: theme.textTheme.titleMedium,
                            ),
                            if (plan == SubscriptionPlan.quarterly)
                              Text(
                                s.bestChoice,
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: theme.colorScheme.primary,
                                ),
                              ),
                            Text(
                              offerFor(plan) == null
                                  ? (preview
                                        ? s.pricePending
                                        : context.l10n.planCurrentlyUnavailable)
                                  : '${offerFor(plan)!.price} / ${offerFor(plan)!.period}',
                              style: theme.textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          // Preview is interactive, but never calls purchase or grants access.
          FilledButton(
            key: const Key('startTrial'),
            onPressed: state.loading || (available && selectedOffer == null)
                ? null
                : available
                ? () async {
                    try {
                      await ref
                          .read(subscriptionProvider.notifier)
                          .purchase(_selected);
                      if (context.mounted && ref.read(hasAppAccessProvider)) {
                        context.go('/hoje');
                      } else if (mounted) {
                        setState(
                          () =>
                              _feedback = context.l10n.theStoreHasNotConfirmed,
                        );
                      }
                    } on PurchaseCancelled {
                      if (mounted) {
                        setState(
                          () => _feedback =
                              context.l10n.purchaseCanceledNothingChanged,
                        );
                      }
                    } catch (_) {
                      if (mounted) {
                        setState(
                          () => _feedback =
                              context.l10n.couldNotCompleteThePurchase,
                        );
                      }
                    }
                  }
                : () => showAppSheet(
                    context,
                    title: s.trialUnavailable,
                    body: s.billingPreviewNotice,
                    closeLabel: s.backButton,
                  ),
            child: Text(
              preview
                  ? s.startTrialDays(SubscriptionConfig.trialDays)
                  : selectedOffer?.eligibleTrialLabel != null
                  ? context.l10n.startArg(selectedOffer!.eligibleTrialLabel!)
                  : available
                  ? context.l10n.subscribe
                  : context.l10n.subscriptionsUnavailable,
            ),
          ),
          const SizedBox(height: 8),
          if (preview)
            Text(
              s.billingPreviewBadge,
              textAlign: TextAlign.center,
              style: theme.textTheme.labelSmall,
            ),
          const SizedBox(height: 12),
          Text(
            preview || selectedOffer?.eligibleTrialLabel != null
                ? s.billingTermsPreview
                : context.l10n.yourSubscriptionRenewsAutomaticallyCancel,
            style: theme.textTheme.bodySmall,
          ),
          Wrap(
            children: [
              TextButton(
                onPressed: () => openPublicLink(context, AppConfig.privacyUrl),
                child: Text(context.l10n.privacy),
              ),
              TextButton(
                onPressed: () => openPublicLink(context, AppConfig.termsUrl),
                child: Text(context.l10n.termsOfUse),
              ),
            ],
          ),
          if (available &&
              (offersState.hasError ||
                  (!offersState.isLoading && offers.isEmpty)))
            TextButton(
              onPressed: () => ref.invalidate(storeOffersProvider),
              child: Text(context.l10n.couldNotLoadPlansTry),
            ),
          TextButton(
            key: const Key('restorePurchases'),
            onPressed: state.loading
                ? null
                : () async {
                    try {
                      await ref.read(subscriptionProvider.notifier).restore();
                      if (!context.mounted) return;
                      if (ref.read(hasAppAccessProvider)) {
                        context.go('/hoje');
                      } else {
                        setState(() => _feedback = s.restoreNoAccess);
                      }
                    } on BillingUnavailable {
                      if (mounted) {
                        setState(() => _feedback = s.restoreUnavailable);
                      }
                    } catch (_) {
                      if (mounted) {
                        setState(() => _feedback = s.subscriptionLoadFailed);
                      }
                    }
                  },
            child: Text(s.restorePurchases),
          ),
          if (state.loading) const Center(child: CircularProgressIndicator()),
          if (_feedback != null)
            Semantics(liveRegion: true, child: Text(_feedback!)),
          if (state.failed)
            TextButton(
              onPressed: () => ref.invalidate(subscriptionProvider),
              child: Text(s.subscriptionRetry),
            ),
          const SizedBox(height: 12),
          if (access)
            FilledButton(
              key: const Key('backToApp'),
              onPressed: close,
              child: Text(s.backToApp),
            )
          else if (ref.watch(subscriptionPreviewProvider)) ...[
            TextButton(
              key: const Key('developmentContinue'),
              onPressed: () {
                ref
                    .read(subscriptionProvider.notifier)
                    .allowDevelopmentPreview();
                context.go('/hoje');
              },
              child: Text(s.developmentContinue),
            ),
          ],
          TextButton(
            onPressed: () => context.go('/perfil'),
            child: Text(s.accountPreferences),
          ),
        ],
      ),
    );
  }
}
