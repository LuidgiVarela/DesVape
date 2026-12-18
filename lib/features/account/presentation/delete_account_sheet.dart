import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/l10n/localized_context.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/notifications/local_notifications.dart';
import '../../../core/observability/product_events.dart';
import '../../journey/presentation/journey_controller.dart';
import '../data/erase_local_account.dart';
import '../domain/delete_account.dart';
import 'account_controller.dart';

Future<void> showDeleteAccount(BuildContext context, WidgetRef ref) async {
  final account = ref.read(accountProvider);
  final client = ref.read(supabaseClientProvider);
  if (!account.signedIn || client == null) return;
  final db = ref.read(localDatabaseProvider);
  final controller = ref.read(accountProvider.notifier);
  final operation = DeleteAccount(
    remote: () async {
      if (client.auth.currentUser?.id != account.id) {
        throw StateError('Scope changed');
      }
      final result = await client.functions.invoke(
        'delete-account',
        body: {'confirmation': 'DELETE'},
      );
      if (result.status != 200 ||
          result.data is! Map ||
          result.data['code'] != 'deleted') {
        throw StateError('Deletion not confirmed');
      }
      productTelemetry.event(ProductEvent.accountDeleted);
    },
    local: () async {
      await eraseLocalAccount(db);
      await ref.read(localNotificationsProvider).cancelScheduled();
      PaintingBinding.instance.imageCache.clear();
      PaintingBinding.instance.imageCache.clearLiveImages();
    },
    signOut: () async {
      // Never sign out another account if identity changed during the request.
      if (client.auth.currentUser?.id == account.id ||
          client.auth.currentUser == null) {
        await controller.signOut();
      }
    },
  );
  if (!context.mounted) return;
  await showModalBottomSheet<void>(
    context: context,
    isDismissible: false,
    enableDrag: false,
    useSafeArea: true,
    isScrollControlled: true,
    builder: (_) => _DeleteSheet(
      operation: operation,
      apple: account.providers.contains('apple'),
    ),
  );
}

class _DeleteSheet extends StatefulWidget {
  const _DeleteSheet({required this.operation, required this.apple});
  final DeleteAccount operation;
  final bool apple;
  @override
  State<_DeleteSheet> createState() => _DeleteSheetState();
}

class _DeleteSheetState extends State<_DeleteSheet> {
  bool _confirmed = false, _busy = false;
  String? _error;
  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !_busy && !widget.operation.remoteDeleted,
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            context.l10n.deleteAccount,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 16),
          Text(context.l10n.yourAccountProfilePhotoAnd),
          const SizedBox(height: 12),
          Text(context.l10n.deletingYourAccountDoesNot),
          CheckboxListTile(
            value: _confirmed,
            onChanged: _busy
                ? null
                : (v) => setState(() => _confirmed = v ?? false),
            title: Text(context.l10n.iUnderstandAndWantTo),
          ),
          if (_error != null) Semantics(liveRegion: true, child: Text(_error!)),
          FilledButton(
            onPressed: !_confirmed || _busy
                ? null
                : () async {
                    setState(() {
                      _busy = true;
                      _error = null;
                    });
                    try {
                      await widget.operation.execute(confirmed: _confirmed);
                      if (context.mounted) Navigator.pop(context);
                    } catch (error) {
                      if (mounted) {
                        setState(
                          () => _error = deletionFeedback(
                            context.l10n,
                            error,
                            remoteDeleted: widget.operation.remoteDeleted,
                            apple: widget.apple,
                          ),
                        );
                      }
                    } finally {
                      if (mounted) setState(() => _busy = false);
                    }
                  },
            child: Text(
              _busy
                  ? context.l10n.deleting
                  : widget.operation.remoteDeleted
                  ? context.l10n.finishCleanupOnThisDevice
                  : context.l10n.deletePermanently,
            ),
          ),
          TextButton(
            onPressed: _busy || widget.operation.remoteDeleted
                ? null
                : () => Navigator.pop(context),
            child: Text(context.l10n.cancelButton),
          ),
        ],
      ),
    ),
  );
}

String deletionFeedback(
  AppLocalizations s,
  Object error, {
  required bool remoteDeleted,
  required bool apple,
}) {
  if (remoteDeleted) {
    return s.yourAccountWasDeletedFrom;
  }
  final details = error is FunctionException ? error.details : null;
  final code = details is Map ? details['code'] : null;
  if (code == 'apple_revocation_required' || apple) {
    return s.deletingAnAppleLinkedAccount;
  }
  if (code == 'avatar_cleanup_failed' || code == 'account_delete_failed') {
    return s.deletionDidNotFinishYour;
  }
  if (code == 'unauthorized') {
    return s.couldNotConfirmDeletionWith;
  }
  return s.couldNotConfirmDeletionYour;
}
