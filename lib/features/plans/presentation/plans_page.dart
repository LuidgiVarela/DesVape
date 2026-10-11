import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/generated/app_localizations.dart';
import '../../../shared/widgets/app_page.dart';
import '../../../shared/widgets/journey_visuals.dart';
import '../../journey/presentation/journey_controller.dart';
import '../../journey/domain/models.dart';
import '../domain/entitlement.dart';
import '../domain/plan_catalog.dart';
import 'subscription_controller.dart';

class PlansPage extends ConsumerStatefulWidget {
  const PlansPage({super.key});
  @override
  ConsumerState<PlansPage> createState() => _PlansPageState();
}

class _PlansPageState extends ConsumerState<PlansPage> {
  SubscriptionPlan _selected = SubscriptionPlan.annual;
  String? _feedback;
  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final state = ref.watch(subscriptionProvider);
    final access = ref.watch(hasAppAccessProvider);
    final profile = ref.watch(journeyProvider).value?.profile;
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
          Text(s.paywallSubtitle, style: theme.textTheme.bodyLarge),
          const SizedBox(height: 24),
          if (!access && profile != null) ...[
            Text(s.paywallStartingPoint, style: theme.textTheme.labelMedium),
            const SizedBox(height: 6),
            Text(
              profile.goalType == GoalType.quit
                  ? '${s.quitGoal} · ${s.summaryPuffs(profile.estimatedPuffsPerDay)}'
                  : s.summaryTarget(profile.reduceTargetPerDay!),
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 24),
          ],
          for (final item in [
            (Icons.insights_rounded, s.paywallProgress),
            (Icons.air_rounded, s.paywallCraving),
            (Icons.flag_outlined, s.paywallGoals),
            (Icons.history_rounded, s.paywallHistory),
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
            s.trialPreview(SubscriptionConfig.trialDays),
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
                              plan == SubscriptionPlan.annual
                                  ? s.annualPlan
                                  : s.monthlyPlan,
                              style: theme.textTheme.titleMedium,
                            ),
                            Text(
                              (plan == SubscriptionPlan.annual
                                      ? SubscriptionConfig
                                            .annualPricePlaceholder
                                      : SubscriptionConfig
                                            .monthlyPricePlaceholder) ??
                                  s.pricePending,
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
          Text(s.billingPreviewNotice, style: theme.textTheme.bodySmall),
          const SizedBox(height: 16),
          // Deliberately no checkout until store offerings and eligibility exist.
          FilledButton(
            key: const Key('startTrial'),
            onPressed: null,
            child: Text(s.trialUnavailable),
          ),
          Text(s.billingTermsPreview, style: theme.textTheme.bodySmall),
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
            OutlinedButton(
              key: const Key('developmentContinue'),
              onPressed: () {
                ref
                    .read(subscriptionProvider.notifier)
                    .allowDevelopmentPreview();
                context.go('/hoje');
              },
              child: Text(s.developmentContinue),
            ),
            Text(s.developmentAccessHint, style: theme.textTheme.bodySmall),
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
