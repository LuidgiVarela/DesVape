import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:desvape/app/desvape_app.dart';
import 'package:desvape/core/database/app_database.dart';
import 'package:desvape/features/account/data/erase_local_account.dart';
import 'package:desvape/features/account/domain/account_repository.dart';
import 'package:desvape/features/account/presentation/account_controller.dart';
import 'package:desvape/features/distractions/domain/activity_session.dart';
import 'package:desvape/features/gamification/presentation/recovery_rewards.dart';
import 'package:desvape/features/gamification/data/gamification_cache.dart';
import 'package:desvape/features/gamification/data/gamification_repository.dart';
import 'package:desvape/features/gamification/domain/gamification.dart';
import 'package:desvape/features/gamification/presentation/gamification_providers.dart';
import 'package:desvape/features/journey/presentation/journey_controller.dart';
import 'package:drift/native.dart';
import 'package:flutter/widgets.dart' show AppLifecycleState, SizedBox;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show PostgrestException;

const day = '2026-12-13';
Json snapshot(int revision, {int minute = 2, int balance = 10}) => {
  'server_time': '${day}T11:0$minute:00Z',
  'utc_day': day,
  'revision': revision,
  'balance': balance,
  'daily_coin_limit': 15,
  'earned_today': 5,
  'missions': [
    {
      'mission': 'puzzle_completed',
      'coins': 5,
      'daily_steps': 2,
      'steps': 1,
      'earned': 5,
    },
  ],
  'rewarded_games': ['paths'],
  'catalog': [
    {
      'item_id': 'cap',
      'category': 'head',
      'display_name': 'Boné',
      'price': 5,
      'listed': true,
    },
  ],
  'inventory': ['cap'],
  'equipped': {'head': 'cap'},
};

Json receipt(GamificationAction action, int revision) => {
  'request_id': action.requestId,
  'operation': action.operation.name,
  'arguments': action.arguments,
  'revision': revision,
  'occurred_at': '${day}T11:00:00Z',
  'utc_day': day,
  'balance_after': 10,
  'delta': switch (action.operation) {
    Operation.reward => 5,
    Operation.purchase => -5,
    Operation.equip => 0,
  },
};

Matcher fails(GamificationIssue issue) => throwsA(
  isA<GamificationException>().having((e) => e.issue, 'issue', issue),
);

class Accounts extends AccountController {
  @override
  AccountSession build() => const AccountSession();
  void setUser(String? id, {bool recovery = false}) =>
      state = AccountSession(id: id, recovery: recovery);
}

void main() {
  group('gamification', repositoryTests);
  test(
    'v8 upgrades in place and scoped cache and pending survive reopening',
    () async {
      final dir = await Directory.systemTemp.createTemp('desvape-v8-');
      final file = File('${dir.path}/test.sqlite');
      var disk = AppDatabase(NativeDatabase(file));
      try {
        await disk.customStatement(
          "UPDATE app_settings SET display_name='persisted'",
        );
        await disk.customStatement('DROP TABLE gamification_cache');
        await disk.customStatement('DROP TABLE pending_rewards');
        await disk.customStatement('PRAGMA user_version = 8');
        await disk.close();
        disk = AppDatabase(NativeDatabase(file));
        final original = GamificationCache(disk, 'A');
        await original.save(GamificationSnapshot.fromJson(snapshot(2)));
        final action = RewardRequest.pause(day);
        await original.enqueue(action);
        await disk.close();
        disk = AppDatabase(NativeDatabase(file));
        final restored = GamificationCache(disk, 'A');
        expect((await restored.read())?.revision, 2);
        expect((await restored.pending()).single.params, action.params);
        expect(await GamificationCache(disk, 'B').pending(), isEmpty);
        expect(await GamificationCache(disk, 'B').read(), isNull);
        expect(
          (await disk
                  .customSelect('SELECT display_name FROM app_settings')
                  .getSingle())
              .read<String>('display_name'),
          'persisted',
        );
        await eraseLocalAccount(disk);
        for (final table in ['pending_rewards', 'gamification_cache']) {
          expect(
            await disk.customSelect('SELECT * FROM $table').get(),
            isEmpty,
          );
        }
        await expectLater(
          restored.enqueue(action),
          fails(GamificationIssue.session),
        );
      } finally {
        await disk.close();
        await dir.delete(recursive: true);
      }
    },
  );
}

void repositoryTests() {
  late AppDatabase db;
  late GamificationCache cache;
  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    cache = GamificationCache(db, 'A');
  });
  tearDown(() => db.close());

  test('resume and concurrent submissions share one pending RPC', () async {
    final started = Completer<void>();
    final response = Completer<Json>();
    var calls = 0;
    final request = RewardRequest.pause(day);
    final repo = GamificationRepository(cache, (_, _) {
      calls++;
      if (!started.isCompleted) started.complete();
      return response.future;
    });
    final first = repo.submit(request);
    await started.future;
    final replay = repo.retryPending();
    final duplicate = repo.submit(request);
    await cache.pending();
    response.complete(receipt(request, 1));
    await first;
    await duplicate;
    await replay;
    expect(calls, 1);
    expect(await cache.pending(), isEmpty);
  });

  test('typed snapshot round trip, commands and history pagination', () async {
    final parsed = GamificationSnapshot.fromJson(snapshot(2));
    final copy = GamificationSnapshot.fromJson(
      jsonDecode(jsonEncode(parsed.toJson())) as Json,
    );
    expect(copy.toJson(), parsed.toJson());
    expect(copy.missions.single.type, MissionType.puzzle);
    expect(copy.rewardedGames, {PuzzleGame.paths});
    final reward = RewardRequest.puzzle(day, PuzzleGame.garden);
    final purchase = PurchaseRequest('cap', 5);
    final equip = EquipRequest('head', null);
    expect(reward.params, {
      'p_request_id': reward.requestId,
      'p_day': day,
      'p_mission': 'puzzle_completed',
      'p_game': 'garden',
    });
    expect(purchase.params, {
      'p_request_id': purchase.requestId,
      'p_item_id': 'cap',
      'p_expected_price': 5,
    });
    expect(equip.params, {
      'p_request_id': equip.requestId,
      'p_category': 'head',
      'p_item_id': null,
    });
    final repo = GamificationRepository(cache, (name, params) async {
      expect(name, 'gamification_history');
      expect(params, {'p_after': 1, 'p_limit': 3});
      return [receipt(reward, 2), receipt(purchase, 3), receipt(equip, 4)];
    });
    final page = await repo.history(after: 1, limit: 3);
    expect(page.map((r) => r.action.params), [
      reward.params,
      purchase.params,
      equip.params,
    ]);
  });

  test('replay preserves the UUID and day after timeout and drops definitive rejection', () async {
    final reward = RewardRequest.puzzle(day, PuzzleGame.details);
    final calls = <Json>[];
    final repo = GamificationRepository(cache, (name, args) async {
      expect(name, 'gamification_reward');
      calls.add(args);
      if (calls.length == 1) throw TimeoutException('lost reply');
      if (calls.length == 2) {
        throw const PostgrestException(message: 'expired', code: 'PGRST301');
      }
      if (calls.length == 3) return receipt(reward, 3);
      throw const PostgrestException(message: 'day_changed', code: 'P0001');
    });
    await expectLater(
      repo.submit(reward),
      fails(GamificationIssue.unavailable),
    );
    await expectLater(repo.retryPending(), fails(GamificationIssue.session));
    expect((await cache.pending()).single.params, reward.params);
    await expectLater(
      repo.submit(RewardRequest.pause(day, requestId: reward.requestId)),
      fails(GamificationIssue.rejected),
    );
    await repo.retryPending();
    expect(calls, [reward.params, reward.params, reward.params]);
    expect(await cache.pending(), isEmpty);
    await cache.enqueue(RewardRequest.pause(day));
    await repo.retryPending();
    expect(await cache.pending(), isEmpty);
    await expectLater(
      cache.save(GamificationSnapshot.fromJson(snapshot(2))),
      fails(GamificationIssue.stale),
    );
  });

  test(
    'late snapshots never roll back revisions or same-revision server time',
    () async {
      final first = Completer<Json>();
      var calls = 0;
      final repo = GamificationRepository(
        cache,
        (_, _) async => ++calls == 1 ? first.future : snapshot(4),
      );
      final slow = repo.sync();
      await repo.sync();
      first.complete(snapshot(3, minute: 5));
      expect((await slow).revision, 4);
      await cache.save(GamificationSnapshot.fromJson(snapshot(4, minute: 4)));
      await cache.save(GamificationSnapshot.fromJson(snapshot(4, minute: 1)));
      expect((await cache.read())?.serverTime.minute, 4);
      await cache.confirm(
        GamificationReceipt.fromJson(receipt(EquipRequest('head', null), 5)),
      );
      await expectLater(repo.sync(), fails(GamificationIssue.stale));
      await expectLater(
        GamificationRepository(cache, (_, _) async => {'revision': 6}).sync(),
        fails(GamificationIssue.invalidResponse),
      );
      expect(await cache.read(), isNull);
    },
  );

  ProviderContainer scope(
    GamificationRpc a, {
    GamificationRpc? b,
    bool start = true,
  }) {
    final c = ProviderContainer(
      overrides: [
        accountProvider.overrideWith(Accounts.new),
        localDatabaseProvider.overrideWithValue(db),
        gamificationRpcProvider('A').overrideWithValue(a),
        if (b != null) gamificationRpcProvider('B').overrideWithValue(b),
      ],
    );
    addTearDown(c.dispose);
    if (start) c.listen(gamificationProvider, (_, _) {});
    return c;
  }

  Future<void> waitFor(
    ProviderContainer c,
    bool Function(GamificationState) ready,
  ) async {
    final done = Completer<void>();
    final subscription = c.listen(gamificationProvider, (_, next) {
      if (ready(next) && !done.isCompleted) done.complete();
    }, fireImmediately: true);
    try {
      await done.future.timeout(const Duration(seconds: 5));
    } finally {
      subscription.close();
    }
  }

  test('one puzzle event persists offline and replays the original UUID even when sync fails', () async {
    final calls = <Json>[];
    var online = false;
    final c = scope((name, args) async {
      if (name == 'gamification_sync') {
        if (online) throw TimeoutException('lost sync');
        return snapshot(1);
      }
      calls.add(args);
      if (!online) throw const SocketException('offline');
      return receipt(
        RewardRequest.puzzle(
          args['p_day'] as String,
          PuzzleGame.paths,
          requestId: args['p_request_id'] as String,
        ),
        2,
      );
    });
    (c.read(accountProvider.notifier) as Accounts).setUser('A');
    await waitFor(c, (s) => s.snapshot != null);
    final completed = c
        .read(recoveryRewardsProvider)
        .puzzle(ActivityGame.paths);
    await Future.wait([completed(), completed()]);
    await completed();
    expect(calls, hasLength(1));
    expect((await cache.pending()).single.params, calls.single);
    expect(c.read(coinBalanceProvider), 10);
    online = true;
    await c.read(gamificationProvider.notifier).sync();
    await completed();
    expect(calls, hasLength(2));
    expect(calls.first, calls.last);
    expect(await cache.pending(), isEmpty);
    expect(c.read(gamificationProvider).issue, GamificationIssue.unavailable);
    expect(c.read(gamificationProvider).snapshot?.revision, 1);
  });

  test('old pause callback and offline outbox never cross accounts', () async {
    final calls = <String>[];
    GamificationRpc rpc(String owner) => (name, args) async {
      if (name == 'gamification_sync') return snapshot(1);
      calls.add(owner);
      throw const SocketException('offline');
    };
    final c = scope(rpc('A'), b: rpc('B'));
    final accounts = c.read(accountProvider.notifier) as Accounts;
    accounts.setUser('A');
    await waitFor(c, (s) => s.snapshot != null);
    final rewards = c.read(recoveryRewardsProvider);
    final oldPause = rewards.pause();
    await rewards.pause()();
    accounts.setUser('B');
    await waitFor(c, (s) => s.snapshot != null && s.issue == null);
    await oldPause();
    expect(calls, ['A']);
    expect(await cache.pending(), hasLength(1));
    expect(await GamificationCache(db, 'B').pending(), isEmpty);
    await c.read(recoveryRewardsProvider).pause()();
    expect(calls, ['A', 'B']);
  });

  testWidgets('app starts sync on login and refreshes when resumed', (
    tester,
  ) async {
    final calls = <String>[];
    final c = scope((name, args) async {
      calls.add(name);
      return snapshot(calls.length);
    }, start: false);
    await tester.runAsync(() => c.read(journeyProvider.future));
    await tester.pumpWidget(
      UncontrolledProviderScope(container: c, child: const DesVapeApp()),
    );
    await tester.pumpAndSettle();
    expect(calls, isEmpty);
    (c.read(accountProvider.notifier) as Accounts).setUser('A');
    await tester.pumpAndSettle();
    expect(calls, ['gamification_sync']);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(calls, ['gamification_sync', 'gamification_sync']);
    expect(c.read(gamificationProvider).snapshot?.revision, 2);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  test('offline login uses cache, only rewards queue, reconnect refreshes all projections', () async {
    await cache.save(GamificationSnapshot.fromJson(snapshot(1, balance: 5)));
    var online = false;
    final request = RewardRequest.pause(day);
    final calls = <String>[];
    final c = scope((name, args) async {
      if (!online) throw const SocketException('offline');
      calls.add(name);
      if (name == 'gamification_reward') {
        expect(args, request.params);
        return receipt(request, 2);
      }
      return snapshot(2);
    });
    expect(c.read(coinBalanceProvider), isNull);
    (c.read(accountProvider.notifier) as Accounts).setUser('A');
    await waitFor(c, (s) => s.issue == GamificationIssue.unavailable);
    final controller = c.read(gamificationProvider.notifier);
    expect(c.read(coinBalanceProvider), 5);
    for (final action in <GamificationAction>[
      PurchaseRequest('cap', 5),
      EquipRequest('head', 'cap'),
      request,
    ]) {
      await expectLater(
        controller.submit(action),
        fails(GamificationIssue.unavailable),
      );
    }
    expect((await cache.pending()).single.requestId, request.requestId);
    expect(c.read(coinBalanceProvider), 5);
    online = true;
    await controller.sync();
    expect(calls, ['gamification_reward', 'gamification_sync']);
    expect(c.read(coinBalanceProvider), 10);
    expect(c.read(cosmeticCatalogProvider)?.single.name, 'Boné');
    expect(c.read(inventoryProvider), {'cap'});
    expect(c.read(equippedItemsProvider), {'head': 'cap'});
    expect(c.read(dailyMissionsProvider)?.single.steps, 1);
    expect(await cache.pending(), isEmpty);
    expect(c.read(gamificationProvider).issue, isNull);
  });

  test(
    'revocation hides cached balance even if a previous sync arrives late',
    () async {
      final started = Completer<void>();
      final lateReply = Completer<Json>();
      var calls = 0;
      final c = scope((_, _) async {
        switch (++calls) {
          case 1:
            return snapshot(1, balance: 70);
          case 2:
            started.complete();
            return lateReply.future;
          case 3:
            throw const PostgrestException(
              message: 'account_required',
              code: '42501',
            );
          default:
            return snapshot(3, balance: 40);
        }
      });
      (c.read(accountProvider.notifier) as Accounts).setUser('A');
      await waitFor(c, (s) => s.snapshot?.balance == 70);
      final controller = c.read(gamificationProvider.notifier);
      final pending = controller.sync();
      await started.future;
      await controller.sync();
      expect(c.read(coinBalanceProvider), isNull);
      lateReply.complete(snapshot(2, balance: 65));
      await pending;
      expect(c.read(gamificationProvider).issue, GamificationIssue.session);
      expect(c.read(coinBalanceProvider), isNull);
      await controller.sync();
      expect(c.read(coinBalanceProvider), 40);
    },
  );

  test(
    'late responses cannot leak into a new account, recovery or logout',
    () async {
      final started = Completer<void>();
      final lateReply = Completer<Json>();
      final c = scope((_, _) {
        started.complete();
        return lateReply.future;
      }, b: (_, _) async => snapshot(1, balance: 2));
      final accounts = c.read(accountProvider.notifier) as Accounts;
      accounts.setUser('A');
      await started.future.timeout(const Duration(seconds: 5));
      accounts.setUser('B');
      await waitFor(c, (s) => s.snapshot?.balance == 2);
      lateReply.complete(snapshot(99, balance: 99));
      await c.pump();
      expect(c.read(coinBalanceProvider), 2);
      expect(await cache.read(), isNull);
      accounts.setUser('B', recovery: true);
      expect(c.read(coinBalanceProvider), isNull);
      accounts.setUser(null);
      await expectLater(
        c.read(gamificationProvider.notifier).submit(RewardRequest.pause(day)),
        fails(GamificationIssue.session),
      );
    },
  );

  test(
    'confirmed mutation refreshes; lost sync never resubmits purchase',
    () async {
      final buy = PurchaseRequest('cap', 5);
      final equip = EquipRequest('head', 'cap');
      var revision = 1;
      var purchases = 0;
      var offline = false;
      final c = scope((name, args) async {
        if (name == 'gamification_purchase') {
          purchases++;
          offline = true;
          return receipt(buy, ++revision);
        }
        if (name == 'gamification_equip') return receipt(equip, ++revision);
        if (offline) throw TimeoutException('offline');
        return snapshot(revision);
      });
      (c.read(accountProvider.notifier) as Accounts).setUser('A');
      await waitFor(c, (s) => s.snapshot != null);
      final controller = c.read(gamificationProvider.notifier);
      expect((await controller.submit(buy)).revision, 2);
      expect(c.read(gamificationProvider).issue, GamificationIssue.unavailable);
      expect(c.read(coinBalanceProvider), isNull);
      expect(await cache.read(), isNull);
      expect(await cache.pending(), isEmpty);
      offline = false;
      await controller.sync();
      await controller.submit(equip);
      expect(c.read(gamificationProvider).snapshot?.revision, 3);
      expect(purchases, 1);
    },
  );
}
