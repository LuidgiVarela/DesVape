import '../../../core/l10n/localized_context.dart';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/generated/app_localizations.dart';
import '../../../shared/widgets/app_page.dart';
import '../../../shared/widgets/journey_view.dart';
import '../../../shared/widgets/journey_visuals.dart';
import '../../../shared/widgets/metric_card.dart';
import '../../journey/domain/models.dart';
import 'account_profile_header.dart';
import 'reasons_sheet.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});
  @override
  Widget build(BuildContext context) => JourneyView(
    liveClock: false,
    builder: (context, data, now) {
      final s = AppLocalizations.of(context);
      final profile = data.profile;
      if (profile == null) return const SizedBox.shrink();
      return AppPage(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: PageHeading(
                  title: s.profilePageTitle,
                  eyebrow: s.profileTab,
                ),
              ),
              IconButton(
                key: const Key('openSettings'),
                tooltip: context.l10n.settings,
                onPressed: () => context.push('/configuracoes'),
                icon: const Icon(Icons.settings_outlined),
              ),
            ],
          ),
          const Padding(
            padding: EdgeInsets.only(bottom: 24),
            child: AccountProfileHeader(),
          ),
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Card(
              margin: EdgeInsets.zero,
              child: ListTile(
                key: const Key('openMascotShop'),
                leading: const Icon(Icons.checkroom_outlined),
                title: Text(context.l10n.myPenguin),
                subtitle: Text(context.l10n.shopAndWardrobe),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => context.push('/perfil/pinguim'),
              ),
            ),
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
              ],
            ),
          ),
          MetricCard(
            title: context.l10n.myJourney,
            child: Column(
              children: [
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.favorite_border_rounded),
                  title: Text(s.myReasons),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => showReasons(context),
                ),
                ListTile(
                  key: const Key('openRecaps'),
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.auto_stories_outlined),
                  title: Text(context.l10n.monthlyRecaps),
                  subtitle: Text(context.l10n.yourMonthOneStepAt),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => context.push('/retrospectivas'),
                ),
              ],
            ),
          ),
          OutlinedButton(
            key: const Key('viewPlans'),
            onPressed: () => context.push('/planos'),
            child: Text(s.viewPlans),
          ),
        ],
      );
    },
  );
}
