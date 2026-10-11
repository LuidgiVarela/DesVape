import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/generated/app_localizations.dart';
import '../../../shared/widgets/async_action_button.dart';
import '../../account/presentation/account_controller.dart';
import 'name_editor.dart';
import 'account_profile_controller.dart';
import 'photo_service.dart';
import 'profile_avatar.dart';
import '../../plans/presentation/subscription_controller.dart';
import '../../plans/domain/entitlement.dart';

final photoServiceProvider = Provider((ref) => PhotoService());

class AccountProfileHeader extends ConsumerStatefulWidget {
  const AccountProfileHeader({super.key});
  @override
  ConsumerState<AccountProfileHeader> createState() =>
      _AccountProfileHeaderState();
}

class _AccountProfileHeaderState extends ConsumerState<AccountProfileHeader>
    with WidgetsBindingObserver {
  bool _photoBusy = false;
  bool _syncFailed = false;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      await _sync();
      if (!mounted || !ref.read(accountProvider).signedIn) return;
      final owner = ref.read(accountProvider).id;
      try {
        final lost = await ref.read(photoServiceProvider).recover();
        if (mounted && ref.read(accountProvider).id == owner && lost != null) {
          await _confirmPhoto(lost, owner);
        }
      } catch (_) {
        if (mounted) _photoError();
      }
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _sync();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  Future<void> _sync() async {
    try {
      await ref.read(accountProfileProvider.future);
      if (!mounted) return;
      await ref.read(accountProfileProvider.notifier).synchronize();
      if (mounted) setState(() => _syncFailed = false);
    } catch (_) {
      if (mounted) setState(() => _syncFailed = true);
    }
  }

  void _photoError() => ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(AppLocalizations.of(context).photoError)),
  );
  Future<void> _pickPhoto() async {
    if (_photoBusy) return;
    final owner = ref.read(accountProvider).id;
    if (owner == null) return;
    setState(() => _photoBusy = true);
    try {
      final bytes = await ref.read(photoServiceProvider).pick();
      if (mounted && bytes != null && ref.read(accountProvider).id == owner) {
        await _confirmPhoto(bytes, owner);
      }
    } catch (_) {
      if (mounted) _photoError();
    } finally {
      if (mounted) setState(() => _photoBusy = false);
    }
  }

  Future<void> _confirmPhoto(Uint8List bytes, String? owner) async {
    final s = AppLocalizations.of(context);
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (sheetContext) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                s.photoPreview,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 24),
              Center(
                child: ProfileAvatar(name: '', photo: bytes, size: 180),
              ),
              const SizedBox(height: 20),
              Text(s.photoHint),
              const SizedBox(height: 20),
              AsyncActionButton(
                key: const Key('confirmPhoto'),
                label: s.photoConfirm,
                action: () async {
                  if (!mounted || ref.read(accountProvider).id != owner) {
                    return false;
                  }
                  return ref
                      .read(accountProfileProvider.notifier)
                      .savePhoto(bytes);
                },
                onSuccess: () => Navigator.pop(sheetContext),
              ),
              TextButton(
                onPressed: () => Navigator.pop(sheetContext),
                child: Text(s.cancelButton),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _editName(String current) async {
    final owner = ref.read(accountProvider).localScope;
    final saved = await showModalBottomSheet<bool>(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      builder: (_) => NameEditor(
        name: current,
        onPhoto: ref.read(accountProvider).signedIn ? _pickPhoto : null,
        onSave: (name) async {
          if (!mounted || ref.read(accountProvider).localScope != owner) {
            return false;
          }
          return ref.read(accountProfileProvider.notifier).saveName(name);
        },
      ),
    );
    if (saved == true &&
        mounted &&
        ref.read(accountProvider).localScope == owner) {
      await _sync();
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    final account = ref.watch(accountProvider);
    final subscription = ref.watch(subscriptionProvider);
    final planLabel = subscription.developmentAccess
        ? s.subscriptionPreview
        : switch (subscription.entitlement.status) {
            SubscriptionStatus.trial when subscription.entitlement.verified =>
              s.subscriptionTrial,
            SubscriptionStatus.active when subscription.entitlement.verified =>
              s.subscriptionActive,
            SubscriptionStatus.expired => s.subscriptionExpired,
            _ => s.subscriptionInactive,
          };
    return ref
        .watch(accountProfileProvider)
        .when(
          skipLoadingOnReload: false,
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, _) => TextButton(
            onPressed: () => ref.invalidate(accountProfileProvider),
            child: Text(s.loadRetry),
          ),
          data: (profile) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Semantics(
                    label: account.signedIn ? s.changePhoto : s.profileNameOnly,
                    child: InkWell(
                      key: const Key('choosePhoto'),
                      onTap: account.signedIn && !_photoBusy
                          ? _pickPhoto
                          : null,
                      borderRadius: BorderRadius.circular(40),
                      child: ProfileAvatar(
                        name: profile.name,
                        photo: profile.photo,
                      ),
                    ),
                  ),
                  const SizedBox(width: 18),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          profile.name.isEmpty
                              ? s.personalFallback
                              : profile.name,
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                        Text(
                          account.signedIn ? account.email : s.guestAccount,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          planLabel,
                          style: Theme.of(context).textTheme.labelMedium,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                children: [
                  TextButton(
                    key: const Key('editProfile'),
                    onPressed: () => _editName(profile.name),
                    child: Text(s.editPersonal),
                  ),
                  if (account.signedIn)
                    TextButton(
                      onPressed: _photoBusy ? null : _pickPhoto,
                      child: Text(_photoBusy ? s.saving : s.changePhoto),
                    ),
                ],
              ),
              if (profile.pendingName)
                Text(
                  s.profilePending,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              if (_syncFailed)
                Text(
                  s.profileSyncError,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              if (account.signedIn && (profile.pendingName || _syncFailed))
                TextButton(onPressed: _sync, child: Text(s.syncProfile)),
            ],
          ),
        );
  }
}
