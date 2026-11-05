import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/observability/product_events.dart';

import '../../account/presentation/account_controller.dart';
import '../../journey/presentation/journey_controller.dart';
import '../data/profile_repository.dart';
import '../data/supabase_profile_remote.dart';
import '../domain/account_profile.dart';

final profileRepositoryProvider = Provider((ref) {
  final owner = ref.watch(accountProvider.select((s) => s.id));
  final client = ref.watch(supabaseClientProvider);
  return ProfileRepository(
    ref.watch(localDatabaseProvider),
    owner != null && client != null
        ? SupabaseProfileRemote(client, owner)
        : null,
  );
});
final accountProfileProvider =
    AsyncNotifierProvider<AccountProfileController, AccountProfile>(
      AccountProfileController.new,
    );

class AccountProfileController extends AsyncNotifier<AccountProfile> {
  bool _busy = false;
  @override
  Future<AccountProfile> build() => ref.watch(profileRepositoryProvider).load();
  Future<bool> _run(Future<void> Function(ProfileRepository) operation) async {
    if (_busy) return false;
    _busy = true;
    final repo = ref.read(profileRepositoryProvider);
    try {
      await operation(repo);
      final result = await repo.load();
      if (!ref.mounted ||
          !identical(repo, ref.read(profileRepositoryProvider))) {
        return false;
      }
      state = AsyncData(result);
      return true;
    } catch (_) {
      productTelemetry.failure(FailureArea.storage);
      rethrow;
    } finally {
      _busy = false;
    }
  }

  Future<bool> saveName(String name) => _run((repo) => repo.saveName(name));
  Future<bool> synchronize() => _run((repo) => repo.synchronize());
  Future<bool> savePhoto(Uint8List bytes) =>
      _run((repo) => repo.savePhoto(bytes));
}
