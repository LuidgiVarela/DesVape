import 'dart:convert';

import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../domain/gamification.dart';

class GamificationCache {
  GamificationCache(this.db, this.owner);
  final AppDatabase db;
  final String owner;

  void _check() {
    if (db.accountErased) {
      throw const GamificationException(GamificationIssue.session);
    }
  }

  Future<QueryRow?> _row() {
    _check();
    return db
        .customSelect(
          'SELECT * FROM gamification_cache WHERE owner = ?',
          variables: [Variable(owner)],
        )
        .getSingleOrNull();
  }

  GamificationSnapshot? _decode(QueryRow? row) {
    final raw = row?.readNullable<String>('snapshot');
    if (raw == null) return null;
    try {
      return GamificationSnapshot.fromJson(jsonDecode(raw) as Json);
    } catch (_) {
      // A damaged cache is replaceable by a full sync.
      return null;
    }
  }

  Future<GamificationSnapshot?> read() async {
    final row = await _row();
    final snapshot = _decode(row);
    if (snapshot == null ||
        snapshot.revision < row!.read<int>('min_revision')) {
      return null;
    }
    return snapshot;
  }

  Future<GamificationSnapshot> save(GamificationSnapshot next) =>
      db.transaction(() async {
        final row = await _row();
        final previous = _decode(row);
        final minimum = row?.read<int>('min_revision') ?? 0;
        if (next.revision < minimum && (previous?.revision ?? -1) < minimum) {
          throw const GamificationException(GamificationIssue.stale);
        }
        if (!next.supersedes(previous)) return previous!;
        _check();
        await db.customStatement(
          '''INSERT INTO gamification_cache(owner,snapshot,min_revision)
      VALUES (?,?,?) ON CONFLICT(owner) DO UPDATE SET
      snapshot=excluded.snapshot, min_revision=excluded.min_revision''',
          [owner, jsonEncode(next.toJson()), next.revision],
        );
        return next;
      });

  Future<void> enqueue(RewardRequest request) => db.transaction(() async {
    _check();
    final body = jsonEncode(request.arguments);
    await db.customStatement(
      'INSERT OR IGNORE INTO pending_rewards(owner,request_id,arguments) VALUES (?,?,?)',
      [owner, request.requestId, body],
    );
    final row = await db
        .customSelect(
          'SELECT arguments FROM pending_rewards WHERE owner=? AND request_id=?',
          variables: [Variable(owner), Variable(request.requestId)],
        )
        .getSingle();
    if (row.read<String>('arguments') != body) {
      throw const GamificationException(
        GamificationIssue.rejected,
        'request_conflict',
      );
    }
  });

  Future<List<RewardRequest>> pending() async {
    _check();
    final rows = await db
        .customSelect(
          'SELECT request_id, arguments FROM pending_rewards WHERE owner=? ORDER BY rowid',
          variables: [Variable(owner)],
        )
        .get();
    return rows
        .map(
          (row) => RewardRequest.fromArguments(
            row.read<String>('request_id'),
            jsonDecode(row.read<String>('arguments')) as Json,
          ),
        )
        .toList();
  }

  Future<void> remove(RewardRequest request) {
    _check();
    return db.customStatement(
      'DELETE FROM pending_rewards WHERE owner=? AND request_id=?',
      [owner, request.requestId],
    );
  }

  // Persist the revision barrier even if the subsequent full sync fails.
  Future<void> confirm(GamificationReceipt receipt) => db.transaction(() async {
    _check();
    await db.customStatement(
      '''INSERT INTO gamification_cache(owner,min_revision)
      VALUES (?,?) ON CONFLICT(owner) DO UPDATE SET
      min_revision=MAX(min_revision,excluded.min_revision)''',
      [owner, receipt.revision],
    );
    final action = receipt.action;
    if (action is RewardRequest) await remove(action);
  });
}
