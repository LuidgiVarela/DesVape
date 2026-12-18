import '../../../core/l10n/localized_context.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'journey_sync_controller.dart';
import '../../account/presentation/account_controller.dart';

class JourneySyncTile extends ConsumerWidget {
  const JourneySyncTile({super.key, this.restore = false});
  final bool restore;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = ref.watch(journeySyncProvider);
    if (status == JourneySyncStatus.unavailable) return const SizedBox.shrink();
    final enabled =
        status == JourneySyncStatus.pending ||
        status == JourneySyncStatus.synced;
    final busy = status == JourneySyncStatus.syncing;
    final controller = ref.read(journeySyncProvider.notifier);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextButton.icon(
          icon: Icon(
            enabled ? Icons.cloud_sync_outlined : Icons.cloud_outlined,
          ),
          label: Text(
            busy
                ? context.l10n.syncingYourJourney
                : enabled
                ? context.l10n.syncNow
                : restore
                ? context.l10n.restoreAndSyncYourJourney
                : context.l10n.turnOnJourneySync,
          ),
          onPressed: busy
              ? null
              : () async {
                  if (enabled) return controller.sync();
                  final owner = ref.read(accountProvider).id;
                  final accepted = await showDialog<bool>(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: Text(context.l10n.syncYourJourney),
                      content: SingleChildScrollView(
                        child: Text(context.l10n.yourSupabaseAccountWillStore),
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context, false),
                          child: Text(context.l10n.cancelButton),
                        ),
                        FilledButton(
                          onPressed: () => Navigator.pop(context, true),
                          child: Text(context.l10n.turnOn),
                        ),
                      ],
                    ),
                  );
                  if (accepted == true &&
                      context.mounted &&
                      owner == ref.read(accountProvider).id &&
                      status == ref.read(journeySyncProvider)) {
                    await controller.sync(enable: true);
                  }
                },
        ),
        if (status == JourneySyncStatus.pending)
          Text(context.l10n.syncPendingYourLocalData),
        if (status == JourneySyncStatus.failed)
          Text(context.l10n.couldNotTurnOnSync),
        if (status == JourneySyncStatus.synced)
          Text(
            restore
                ? context.l10n.noJourneyWasFoundYou
                : context.l10n.journeySynced,
          ),
        if (enabled)
          TextButton(
            onPressed: () => controller.sync(enable: false),
            child: Text(context.l10n.pauseOnThisDevice),
          ),
      ],
    );
  }
}
