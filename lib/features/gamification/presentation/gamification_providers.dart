import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../account/presentation/account_controller.dart';
import '../../journey/presentation/journey_controller.dart';
import '../data/gamification_cache.dart';
import '../data/gamification_repository.dart';
import '../domain/gamification.dart';

final gamificationRpcProvider = Provider.family<GamificationRpc?, String>((
  ref,
  owner,
) {
  final client = ref.watch(supabaseClientProvider);
  return client == null ? null : supabaseRpc(client, owner);
});

final gamificationRepositoryProvider = Provider<GamificationRepository?>((ref) {
  final owner = ref.watch(
    accountProvider.select((s) => s.recovery ? null : s.id),
  );
  if (owner == null) return null;
  final rpc = ref.watch(gamificationRpcProvider(owner));
  if (rpc == null) return null;
  final repo = GamificationRepository(
    GamificationCache(ref.watch(localDatabaseProvider), owner),
    rpc,
  );
  ref.onDispose(repo.close);
  return repo;
});

class GamificationState {
  const GamificationState({this.snapshot, this.issue});
  // Null means there is no confirmed snapshot for this account yet.
  final GamificationSnapshot? snapshot;
  final GamificationIssue? issue;
}

final gamificationProvider =
    NotifierProvider<GamificationController, GamificationState>(
      GamificationController.new,
    );

final coinBalanceProvider = Provider(
  (ref) => ref.watch(gamificationProvider.select((s) => s.snapshot?.balance)),
);
final cosmeticCatalogProvider = Provider(
  (ref) => ref.watch(gamificationProvider.select((s) => s.snapshot?.catalog)),
);
final inventoryProvider = Provider(
  (ref) => ref.watch(gamificationProvider.select((s) => s.snapshot?.inventory)),
);
final equippedItemsProvider = Provider(
  (ref) => ref.watch(gamificationProvider.select((s) => s.snapshot?.equipped)),
);
final dailyMissionsProvider = Provider(
  (ref) => ref.watch(gamificationProvider.select((s) => s.snapshot?.missions)),
);

class GamificationController extends Notifier<GamificationState> {
  int _attempt = 0;
  int _invalidatedThrough = 0;

  @override
  GamificationState build() {
    final repo = ref.watch(gamificationRepositoryProvider);
    if (repo != null) {
      unawaited(_start(repo));
      ref.listen(accountProvider, (previous, next) {
        if (next.id == repo.cache.owner &&
            !next.recovery &&
            state.issue == GamificationIssue.session) {
          unawaited(sync());
        }
      });
    }
    return const GamificationState();
  }

  bool _active(GamificationRepository repo) =>
      ref.mounted &&
      identical(ref.read(gamificationRepositoryProvider), repo) &&
      !repo.cache.db.accountErased;

  Future<void> _start(GamificationRepository repo) async {
    final attempt = _attempt;
    try {
      final cached = await repo.cache.read();
      if (_active(repo) &&
          attempt == _attempt &&
          cached != null &&
          cached.supersedes(state.snapshot)) {
        state = GamificationState(snapshot: cached);
      }
    } catch (_) {
      // The remote refresh can recover from a missing or invalid local snapshot.
    }
    if (_active(repo)) await sync();
  }

  Future<void> sync() async {
    final repo = ref.read(gamificationRepositoryProvider);
    if (repo != null) await _refresh(repo, replay: true);
  }

  Future<void> _refresh(
    GamificationRepository repo, {
    required bool replay,
  }) async {
    final attempt = ++_attempt;
    try {
      if (replay) await repo.retryPending();
      final next = await repo.sync();
      if (!_active(repo) || attempt <= _invalidatedThrough) return;
      if (next.supersedes(state.snapshot) || attempt == _attempt) {
        state = GamificationState(
          snapshot: next.supersedes(state.snapshot) ? next : state.snapshot,
        );
      }
    } catch (error) {
      if (_active(repo) && attempt == _attempt) _failure(error);
    }
  }

  void _failure(Object error) {
    final issue = error is GamificationException
        ? error.issue
        : GamificationIssue.storage;
    if (issue == GamificationIssue.session) {
      _invalidatedThrough = ++_attempt;
      state = const GamificationState(issue: GamificationIssue.session);
      return;
    }
    state = GamificationState(snapshot: state.snapshot, issue: issue);
  }

  Future<GamificationReceipt> submit(GamificationAction action) async {
    final repo = ref.read(gamificationRepositoryProvider);
    if (repo == null) {
      throw const GamificationException(GamificationIssue.session);
    }
    final GamificationReceipt receipt;
    try {
      receipt = await repo.submit(action);
    } catch (error) {
      if (!_active(repo)) {
        throw const GamificationException(GamificationIssue.session);
      }
      _failure(error);
      if (error is GamificationException &&
          error.issue == GamificationIssue.rejected) {
        await _refresh(repo, replay: false);
      }
      rethrow;
    }
    // A failed read after a committed write must not turn it into a new purchase.
    if (_active(repo)) {
      await _refresh(repo, replay: false);
      if (_active(repo) &&
          (state.snapshot?.revision ?? -1) < receipt.revision) {
        state = GamificationState(
          issue: state.issue ?? GamificationIssue.stale,
        );
      }
    }
    if (!_active(repo)) {
      throw const GamificationException(GamificationIssue.session);
    }
    return receipt;
  }
}
