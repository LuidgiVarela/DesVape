import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/generated/app_localizations.dart';
import '../../../shared/widgets/app_page.dart';
import '../../../shared/widgets/journey_view.dart';
import '../../../shared/widgets/journey_visuals.dart';
import '../../../shared/widgets/metric_card.dart';
import '../../journey/domain/models.dart';
import '../../journey/presentation/journey_format.dart';
import 'account_profile_header.dart';
import '../../account/presentation/account_controller.dart';
import '../../account/presentation/auth_feedback.dart';
import '../../../shared/widgets/async_action_button.dart';
import '../../../shared/widgets/app_sheet.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'profile_editor.dart';

class ProfilePage extends ConsumerWidget {
  const ProfilePage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) => JourneyView(
    builder: (context, data, now) {
      final s = AppLocalizations.of(context);
      final profile = data.profile;
      if (profile == null) return const SizedBox.shrink();
      return AppPage(
        children: [
          PageHeading(title: s.profilePageTitle, eyebrow: s.profileTab),
          const Padding(
            padding: EdgeInsets.only(bottom: 24),
            child: AccountProfileHeader(),
          ),
          HeroPanel(
            compact: true,
            label: s.currentGoalLabel,
            value: profile.goalType == GoalType.quit
                ? s.quitGoal
                : s.reduceGoal,
            icon: Icons.fingerprint_rounded,
            child: Text(s.localProfileLabel),
          ),
          MetricCard(
            title: s.yourNumbers,
            child: Column(
              children: [
                DetailRow(
                  icon: Icons.equalizer_rounded,
                  label: s.puffsPerDay,
                  value: '${profile.estimatedPuffsPerDay}',
                ),
                if (profile.reduceTargetPerDay != null)
                  DetailRow(
                    icon: Icons.track_changes_rounded,
                    label: s.dailyTarget,
                    value: '${profile.reduceTargetPerDay}',
                  ),
                const Divider(height: 16),
                DetailRow(
                  icon: Icons.account_balance_wallet_outlined,
                  label: s.dailyAverageSpend(moneyText(profile.dailySpend)),
                ),
              ],
            ),
          ),
          MetricCard(
            title: s.preferencesSection,
            child: Column(
              children: [
                TextButton(
                  key: const Key('editAppearance'),
                  onPressed: () =>
                      editAppearance(context, data.settings.appearance),
                  child: Row(
                    children: [
                      const Icon(Icons.contrast_rounded, size: 22),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              s.appearanceLabel,
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            Text(
                              appearanceLabel(s, data.settings.appearance),
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.chevron_right_rounded),
                    ],
                  ),
                ),
                const Divider(height: 16),
                DetailRow(
                  icon: Icons.notifications_none_rounded,
                  label: s.notificationsNotEnabled,
                ),
                const Divider(height: 16),
                DetailRow(
                  icon: Icons.phone_iphone_rounded,
                  label: s.profileLocal,
                ),
              ],
            ),
          ),
          MetricCard(
            title: s.plansTitle,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  s.plansPreview,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 8),
                OutlinedButton(
                  key: const Key('viewPlans'),
                  onPressed: () => context.push('/planos'),
                  child: Text(s.viewPlans),
                ),
              ],
            ),
          ),
          AsyncActionButton(
            label: s.signOut,
            secondary: true,
            action: () async {
              final confirmed = await showAppSheet(
                context,
                title: s.signOut,
                body: s.logoutHint,
                closeLabel: s.cancelButton,
                confirmLabel: s.signOut,
              );
              if (confirmed != true) return false;
              try {
                await ref.read(accountProvider.notifier).signOut();
                return true;
              } catch (error) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(authFeedback(error, s))),
                  );
                }
                return false;
              }
            },
          ),
          MetricCard(
            title: s.aboutSection,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(s.adultNotice),
                const SizedBox(height: 8),
                Text(s.productNotice),
              ],
            ),
          ),
        ],
      );
    },
  );
}
