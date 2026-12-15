import 'package:flutter/foundation.dart' show mapEquals;
import 'package:supabase_flutter/supabase_flutter.dart';

import '../domain/gamification.dart';
import 'gamification_cache.dart';

typedef GamificationRpc = Future<Object?> Function(String name, Json params);

GamificationRpc supabaseRpc(SupabaseClient client, String owner) {
  final auth = client.auth;
  Session ownedSession() {
    final session = auth.currentSession;
    if (session == null || session.user.id != owner) {
      throw const GamificationException(GamificationIssue.session);
    }
    return session;
  }

  return (name, params) async {
    final initial = ownedSession();
    if (initial.isExpired) {
      // GoTrue shares an in-flight renewal and signs out on a revoked refresh token.
      await auth.refreshSession();
    } else {
      // A JWT may still verify in PostgREST after logout on another device.
      try {
        await auth.getUser(initial.accessToken);
      } on AuthException catch (error) {
        if (error.statusCode != '401' && error.statusCode != '403') rethrow;
        if (ownedSession().accessToken == initial.accessToken) {
          await auth.refreshSession();
        }
      }
    }
    final session = ownedSession();
    // Pin this request to the session that owns its arguments, even if
    // the shared Supabase client changes account while preparing the call.
    final result = await client
        .rpc<Object?>(name, params: params)
        .setHeader('Authorization', 'Bearer ${session.accessToken}');
    if (auth.currentUser?.id != owner) {
      throw const GamificationException(GamificationIssue.session);
    }
    return result;
  };
}

class GamificationRepository {
  GamificationRepository(this.cache, this._rpc);
  final GamificationCache cache;
  final GamificationRpc _rpc;
  bool _closed = false;
  void close() => _closed = true;

  void _check() {
    if (_closed || cache.db.accountErased) {
      throw const GamificationException(GamificationIssue.session);
    }
  }

  Future<T> _call<T>(
    String name,
    Json params,
    T Function(Object?) decode,
  ) async {
    _check();
    final Object? result;
    try {
      result = await _rpc(
        'gamification_$name',
        params,
      ).timeout(const Duration(seconds: 15));
    } on GamificationException {
      rethrow;
    } on PostgrestException catch (e) {
      switch (e.code) {
        case '42501' || 'PGRST301' || 'PGRST302' || 'PGRST303' || '401':
          throw const GamificationException(GamificationIssue.session);
        case 'P0001' || '22023':
          throw GamificationException(GamificationIssue.rejected, e.message);
        case '22P02' || '22007' || '22008':
          throw const GamificationException(
            GamificationIssue.rejected,
            'invalid_request',
          );
        default:
          throw GamificationException(GamificationIssue.unavailable, e.code);
      }
    } on AuthRetryableFetchException {
      throw const GamificationException(GamificationIssue.unavailable);
    } on AuthException {
      throw const GamificationException(GamificationIssue.session);
    } on Exception {
      throw const GamificationException(GamificationIssue.unavailable);
    }
    _check();
    try {
      return decode(result);
    } catch (_) {
      throw const GamificationException(GamificationIssue.invalidResponse);
    }
  }

  Future<List<GamificationReceipt>> history({int after = 0, int limit = 50}) =>
      _call(
        'history',
        {'p_after': after, 'p_limit': limit},
        (value) => (value as List<Object?>)
            .map((j) => GamificationReceipt.fromJson(j as Json))
            .toList(),
      );

  Future<GamificationSnapshot> sync() async {
    final next = await _call(
      'sync',
      {},
      (j) => GamificationSnapshot.fromJson(j as Json),
    );
    _check();
    return cache.save(next);
  }

  final _sending =
      <String, ({RewardRequest request, Future<GamificationReceipt> result})>{};

  Future<GamificationReceipt> submit(GamificationAction action) async {
    _check();
    if (action is RewardRequest) return _reward(action, enqueue: true);
    return _send(action);
  }

  // A resume can race the original submission after it reaches SQLite.
  Future<GamificationReceipt> _reward(
    RewardRequest action, {
    required bool enqueue,
  }) async {
    final id = action.requestId;
    final active = _sending[id];
    if (active != null) {
      if (!mapEquals(active.request.arguments, action.arguments)) {
        throw const GamificationException(
          GamificationIssue.rejected,
          'request_conflict',
        );
      }
      return active.result;
    }
    final result = enqueue
        ? cache.enqueue(action).then((_) => _send(action))
        : _send(action);
    _sending[id] = (request: action, result: result);
    try {
      return await result;
    } finally {
      _sending.remove(id);
    }
  }

  Future<GamificationReceipt> _send(GamificationAction action) async {
    try {
      final receipt = await _call(
        action.operation.name,
        action.params,
        (j) => GamificationReceipt.fromJson(j as Json),
      );
      if (receipt.action.operation != action.operation ||
          receipt.action.requestId != action.requestId ||
          !mapEquals(receipt.action.arguments, action.arguments) ||
          receipt.revision < 1 ||
          receipt.balanceAfter < 0) {
        throw const GamificationException(GamificationIssue.invalidResponse);
      }
      _check();
      await cache.confirm(receipt);
      return receipt;
    } on GamificationException catch (e) {
      _check();
      if (action is RewardRequest && e.issue == GamificationIssue.rejected) {
        await cache.remove(action);
      }
      rethrow;
    }
  }

  Future<void> retryPending() async {
    _check();
    for (final reward in await cache.pending()) {
      try {
        await _reward(reward, enqueue: false);
      } on GamificationException catch (e) {
        if (e.issue != GamificationIssue.rejected) rethrow;
      }
    }
  }
}
