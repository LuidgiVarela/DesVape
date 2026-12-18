import '../../../core/l10n/localized_context.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/l10n/language_menu.dart';
import '../../../core/config/app_config.dart';
import '../../../core/config/external_links.dart';
import '../../account/presentation/delete_account_sheet.dart';
import '../../../shared/widgets/app_page.dart';
import '../../../shared/widgets/app_sheet.dart';
import '../../../shared/widgets/async_action_button.dart';
import '../../../shared/widgets/journey_view.dart';
import '../../../shared/widgets/metric_card.dart';
import '../../account/presentation/account_controller.dart';
import '../../account/presentation/auth_feedback.dart';
import '../../profile/presentation/profile_editor.dart';
import '../../profile/presentation/mascot_sound_toggle.dart';
import '../../plans/presentation/subscription_controller.dart';
import 'notification_preferences.dart';
import '../../journey/presentation/journey_sync_tile.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = AppLocalizations.of(context);
    final account = ref.watch(accountProvider);
    Future<void> info(String title, String body) async {
      await showAppSheet(
        context,
        title: title,
        body: body,
        closeLabel: s.backButton,
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.settings)),
      body: JourneyView(
        liveClock: false,
        builder: (context, data, now) => AppPage(
          children: [
            MetricCard(
              title: context.l10n.account,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    account.signedIn
                        ? account.email
                        : context.l10n.guestAccount,
                  ),
                  if (account.signedIn)
                    Text(
                      context.l10n.signInMethodArg(
                        account.providers.isEmpty
                            ? context.l10n.authenticatedAccount
                            : account.providers.join(', '),
                      ),
                    ),
                  if (account.signedIn) const JourneySyncTile(),
                  if (account.signedIn && account.providers.contains('email'))
                    AsyncActionButton(
                      label: context.l10n.changePassword,
                      secondary: true,
                      action: () async {
                        try {
                          await ref
                              .read(accountProvider.notifier)
                              .recover(account.email);
                          if (context.mounted) {
                            await info(
                              context.l10n.authEmailTitle,
                              context.l10n.weSentYouALink,
                            );
                          }
                          return true;
                        } catch (error) {
                          if (context.mounted) {
                            await info(
                              context.l10n.couldNotSend,
                              authFeedback(error, s),
                            );
                          }
                          return false;
                        }
                      },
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
                          await info(s.signOut, authFeedback(error, s));
                        }
                        return false;
                      }
                    },
                  ),
                  if (account.signedIn)
                    TextButton(
                      key: const Key('deleteAccount'),
                      onPressed: () => showDeleteAccount(context, ref),
                      child: Text(context.l10n.deleteAccount),
                    ),
                ],
              ),
            ),
            MetricCard(
              title: context.l10n.notifications,
              child: NotificationPreferences(),
            ),
            const LanguageMenu(),
            MetricCard(
              title: context.l10n.appearanceLabel,
              child: ListTile(
                key: const Key('editAppearance'),
                contentPadding: EdgeInsets.zero,
                title: Text(appearanceLabel(s, data.settings.appearance)),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => editAppearance(context, data.settings.appearance),
              ),
            ),
            MetricCard(
              title: context.l10n.mascotAndExperience,
              child: MascotSoundToggle(),
            ),
            MetricCard(
              title: context.l10n.subscription,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    ref.watch(subscriptionProvider).entitlement.hasAccess
                        ? context.l10n.desvapeAccessActive
                        : context.l10n.subscriptionNotYetVerified,
                  ),
                  TextButton(
                    onPressed: () => context.push('/planos'),
                    child: Text(context.l10n.seePlans),
                  ),
                  AsyncActionButton(
                    label: context.l10n.restorePurchases,
                    secondary: true,
                    action: () async {
                      try {
                        await ref.read(subscriptionProvider.notifier).restore();
                        if (context.mounted) {
                          await info(
                            context.l10n.restorePurchases,
                            ref.read(subscriptionProvider).entitlement.hasAccess
                                ? context.l10n.yourSubscriptionIsActive
                                : context.l10n.noActiveSubscriptionWasFound,
                          );
                        }
                        return true;
                      } catch (_) {
                        if (context.mounted) {
                          await info(
                            context.l10n.restorePurchases,
                            context.l10n.couldNotVerifyYourPurchases,
                          );
                        }
                        return false;
                      }
                    },
                  ),
                  TextButton(
                    onPressed: () => openPublicLink(
                      context,
                      Theme.of(context).platform == TargetPlatform.iOS
                          ? 'https://apps.apple.com/account/subscriptions'
                          : 'https://play.google.com/store/account/subscriptions',
                    ),
                    child: Text(context.l10n.manageSubscriptionInTheStore),
                  ),
                ],
              ),
            ),
            MetricCard(
              title: context.l10n.privacyAndData,
              child: Column(
                children: [
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(context.l10n.whereIsMyDataStored),
                    onTap: () => info(
                      context.l10n.yourData,
                      context.l10n.yourJourneyIsKeptSeparate,
                    ),
                  ),
                  ListTile(
                    title: Text(context.l10n.privacyPolicy),
                    onTap: () => openPublicLink(context, AppConfig.privacyUrl),
                  ),
                  ListTile(
                    title: Text(context.l10n.termsOfUse),
                    onTap: () => openPublicLink(context, AppConfig.termsUrl),
                  ),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(context.l10n.exportData),
                    subtitle: Text(context.l10n.comingInAFutureUpdate),
                  ),
                ],
              ),
            ),
            MetricCard(
              title: context.l10n.about,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('DesVape • 0.1.0 (1)'),
                  Text(s.productNotice),
                  TextButton(
                    onPressed: () =>
                        openPublicLink(context, AppConfig.supportUrl),
                    child: Text(context.l10n.support),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
