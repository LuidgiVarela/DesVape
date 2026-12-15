import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/database/app_database.dart';
import 'journey_changes.dart';
import 'journey_projection.dart';

typedef JourneyExchange = Future<Payload> Function(
  String owner,
  int after,
  List<Payload> changes,
);

JourneyExchange supabaseJourney(SupabaseClient client) =>
    (owner, after, changes) async {
      final session = client.auth.currentSession;
      if (session == null || session.user.id != owner || session.isExpired) {
        throw StateError('Session unavailable');
      }
      final response = await client
          .rpc<Payload>(
            'journey_sync',
            params: {'p_owner': owner, 'p_after': after, 'p_changes': changes},
          )
          .timeout(const Duration(seconds: 20));
      if (client.auth.currentSession?.user.id != owner) {
        throw StateError('Session changed');
      }
      return response;
    };

class JourneySync {
  JourneySync(this.db, this.owner, this.exchange);
  final AppDatabase db;
  final String owner;
  final JourneyExchange exchange;
  bool _closed = false;
  Future<bool>? _flight;

  void close() => _closed = true;

  void _check() {
    if (_closed || db.accountErased) throw StateError('Inactive account');
  }

  Future<QueryRow?> _state() async {
    _check();
    final row = await db
        .customSelect('SELECT * FROM journey_sync_state')
        .getSingleOrNull();
    if (row != null && row.data['owner'] != owner) {
      throw StateError('Account mismatch');
    }
    _check();
    return row;
  }

  Future<bool> enabled() async => (await _state())?.data['enabled'] == 1;

  Future<void> setEnabled(bool value) => db.transaction(() async {
    if (await _state() == null) {
      if (!value) return;
      await db.customStatement(
        'INSERT INTO journey_sync_state(id,owner,enabled) VALUES(1,?,1)',
        [owner],
      );
      await db.seedJourney();
    } else {
      await db.customStatement('UPDATE journey_sync_state SET enabled=?', [
        value ? 1 : 0,
      ]);
    }
    _check();
  });

  Future<bool> run() => _flight ??= _run().whenComplete(() => _flight = null);

  Future<bool> _run() async {
    var pulling = false;
    var deferGames = false;
    while (true) {
      final state = await _state();
      if (state == null || state.data['enabled'] != 1) return false;
      final after = state.read<int>('cursor');
      final batch = <Payload>[];
      final pendingFilter = deferGames
          ? "revision IS NULL AND kind != 'game'"
          : "revision IS NULL";
      if (!pulling) {
        final rows = await db
            .customSelect(
              'SELECT * FROM journey_changes WHERE $pendingFilter ORDER BY seq LIMIT 100',
            )
            .get();
        for (final row in rows) {
          batch.add({
            'id': row.data['op_id'],
            'kind': row.data['kind'],
            'data': changeData(row),
          });
        }
      }
      _check();
      final Payload reply;
      try {
        reply = await exchange(owner, after, batch);
      } on PostgrestException catch (error) {
        // Older validators reject the entire batch at the last authored phase.
        // Keep the original game operation IDs and retry on the next sync.
        final extended = batch.any((op) {
          if (op['kind'] != 'game') return false;
          final data = op['data'] as Payload;
          return (data['unlocked'] as int) >=
              (data['game'] == 'details' ? 8 : 12);
        });
        if (deferGames ||
            !extended ||
            error.code != '22023' ||
            error.message != 'invalid_change') {
          rethrow;
        }
        deferGames = true;
        continue;
      }
      _check();
      final head = reply['head'] as int;
      final page = reply['changes'] as List;
      if (head < after || page.length != (head - after).clamp(0, 100)) {
        throw const FormatException('Invalid journey page');
      }
      final result = await db.transaction<bool?>(() async {
        final current = await _state();
        if (current == null || current.data['enabled'] != 1) return false;
        if (current.data['cursor'] != after) throw StateError('Stale cursor');
        var cursor = after;
        for (final entry in page.cast<Payload>()) {
          if (entry['revision'] != ++cursor) {
            throw const FormatException('Revision gap');
          }
          await _accept(entry, cursor);
        }
        pulling = cursor < head;
        if (!pulling && batch.isNotEmpty) {
          final unacknowledged = await db
              .customSelect(
                'SELECT op_id FROM journey_changes WHERE $pendingFilter ORDER BY seq LIMIT 1',
              )
              .getSingleOrNull();
          if (unacknowledged != null &&
              batch.first['id'] == unacknowledged.data['op_id']) {
            throw const FormatException('Missing acknowledgement');
          }
        }
        final pending =
            pulling ||
            await db
                    .customSelect(
                      'SELECT 1 FROM journey_changes WHERE $pendingFilter LIMIT 1',
                    )
                    .getSingleOrNull() !=
                null;
        final applied = current.read<int>('applied');
        final changed =
            !pending &&
            cursor > applied &&
            await JourneyProjection(db).apply(applied);
        if (cursor != after || !pending && cursor != applied) {
          await db.customStatement(
            'UPDATE journey_sync_state SET cursor=?,applied=?',
            [cursor, pending ? applied : cursor],
          );
        }
        _check();
        return pending ? null : changed;
      });
      if (result != null) return result;
    }
  }

  Future<void> _accept(Payload entry, int revision) async {
    final id = entry['id'] as String;
    final kind = entry['kind'] as String;
    final data = entry['data'] as Payload;
    final prior = await db
        .customSelect(
          'SELECT * FROM journey_changes WHERE op_id=?',
          variables: [Variable(id)],
        )
        .getSingleOrNull();
    if (prior != null) {
      if (prior.data['revision'] != null ||
          prior.data['kind'] != kind ||
          !mapEquals(changeData(prior), data)) {
        throw const FormatException('Journey operation conflict');
      }
      await db.customStatement(
        'UPDATE journey_changes SET revision=? WHERE op_id=?',
        [revision, id],
      );
      return;
    }
    await db.customStatement(
      '''INSERT INTO journey_changes
      (op_id,kind,data,day,stamp,reference,revision,imported) VALUES(?,?,?,?,?,?,?,1)''',
      [
        id,
        kind,
        jsonEncode(data),
        data['day'],
        data['at'],
        data['ref'] ?? data['session'],
        revision,
      ],
    );
  }
}
