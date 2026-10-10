import 'package:flutter/material.dart';

import '../../../core/design/app_tokens.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../../../shared/widgets/app_page.dart';
import '../../../shared/widgets/journey_view.dart';
import '../../../shared/widgets/metric_card.dart';
import '../../journey/domain/models.dart';
import '../../journey/presentation/journey_format.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});
  @override
  Widget build(BuildContext context) => JourneyView(
    builder: (context, data, now) {
      final s = AppLocalizations.of(context);
      final profile = data.profile;
      if (profile == null) return const SizedBox.shrink();
      return AppPage(
        children: [
          Text(s.profileTab, style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: AppSpacing.lg),
          MetricCard(
            title: s.profilePageTitle,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  s.profileGoal(
                    profile.goalType == GoalType.quit
                        ? s.quitGoal
                        : s.reduceGoal,
                  ),
                ),
                Text(s.summaryPuffs(profile.estimatedPuffsPerDay.toString())),
                if (profile.reduceTargetPerDay != null)
                  Text(s.summaryTarget(profile.reduceTargetPerDay.toString())),
                Text(s.dailyAverageSpend(moneyText(profile.dailySpend))),
                const SizedBox(height: AppSpacing.md),
                Text(s.profileLocal),
              ],
            ),
          ),
          Text(s.notificationsNotEnabled),
          const SizedBox(height: AppSpacing.lg),
          Text(s.adultNotice),
          Text(s.productNotice),
        ],
      );
    },
  );
}
