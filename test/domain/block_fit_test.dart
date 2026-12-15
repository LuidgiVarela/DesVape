import 'package:desvape/features/profile/domain/account_profile.dart';
import 'package:desvape/features/account/domain/account_repository.dart';
import 'package:desvape/features/plans/domain/entitlement.dart';
import 'package:desvape/features/craving/presentation/block_fit_round.dart';
import 'package:test/test.dart';

void main() {
  test(
    'snap accepts nearby centers for bars, squares and L in every level',
    () {
      for (var level = 0; level < FitLevels.all.length; level++) {
        final game = BlockFitRound(levelIndex: level);
        for (var i = 0; i < game.pieces.length; i++) {
          final cells = game.pieces[i].cells;
          final h = cells.map((c) => c.$1).reduce((a, b) => a > b ? a : b) + 1;
          final w = cells.map((c) => c.$2).reduce((a, b) => a > b ? a : b) + 1;
          final anchor = game.level.solution[i];
          final snap = game.snap(
            i,
            anchor.$1 + h / 2 + .25,
            anchor.$2 + w / 2 - .2,
          );
          expect(snap, anchor);
          expect(game.place(i, snap!), isTrue);
        }
        expect(game.solved, isTrue);
      }
    },
  );
  test('snap rejects distance, collisions and silhouette boundaries', () {
    final game = BlockFitRound();
    expect(game.snap(0, -3, -3), isNull);
    expect(game.snap(0, 4.5, 4.5), isNull);
    expect(game.snap(1, 0, 0), isNull);
    final collision = BlockFitRound(levelIndex: 6);
    collision.place(1, (2, 0));
    expect(collision.snap(2, 2.5, 1.5, tolerance: .2), isNull);
  });
  test(
    'all levels reject every footprint extending outside the silhouette',
    () {
      for (var level = 0; level < FitLevels.all.length; level++) {
        final game = BlockFitRound(levelIndex: level);
        for (var piece = 0; piece < game.pieces.length; piece++) {
          for (var row = -1; row <= 5; row++) {
            for (var col = -1; col <= 5; col++) {
              final anchor = (row, col);
              if (!game.level.targets.containsAll(
                game.footprint(piece, anchor),
              )) {
                expect(game.canPlace(piece, anchor), isFalse);
                expect(game.place(piece, anchor), isFalse);
                expect(game.occupied, isEmpty);
              }
            }
          }
        }
      }
    },
  );
  test(
    'valid placement; outside silhouette, bounds and invalid index rejected',
    () {
      final game = BlockFitRound();
      expect(game.place(0, (0, 1)), isTrue);
      final before = game.occupied;
      for (final attempt in [
        (-1, (0, 0)),
        (3, (0, 0)),
        (1, (-1, 0)),
        (1, (4, 4)),
        (1, (1, 0)),
        (1, (0, 5)),
      ]) {
        expect(game.place(attempt.$1, attempt.$2), isFalse);
        expect(game.occupied, before);
      }
    },
  );
  test('collision rejects movement and preserves original placement', () {
    final game = BlockFitRound(levelIndex: 6);
    expect(game.place(1, (2, 0)), isTrue);
    expect(game.place(2, (2, 0)), isFalse);
    expect(game.placements, {1: (2, 0)});
  });
  test('placed pieces can be moved, removed and placed again', () {
    final game = BlockFitRound(levelIndex: 3);
    expect(game.place(0, (0, 0)), isTrue);
    expect(game.place(0, (4, 2)), isTrue);
    expect(game.occupied, {(4, 2), (4, 3)});
    expect(game.remove(0), isTrue);
    expect(game.remove(0), isFalse);
    expect(game.occupied, isEmpty);
    expect(game.place(0, (0, 0)), isTrue);
  });
  test('each of twelve distinct layouts has a complete disjoint solution', () {
    expect(FitLevels.all, hasLength(12));
    expect(FitLevels.all.map((l) => l.rows.join()).toSet(), hasLength(12));
    for (var index = 0; index < FitLevels.all.length; index++) {
      final game = BlockFitRound(levelIndex: index);
      final level = game.level;
      expect(level.rows, hasLength(5));
      expect(level.rows.every((r) => r.length == 5), isTrue);
      expect(level.targets.length, lessThan(25));
      expect(
        level.pieces.fold<int>(0, (n, p) => n + p.cells.length),
        level.targets.length,
      );
      for (var i = 0; i < game.pieces.length; i++) {
        expect(game.solved, isFalse);
        expect(
          game.place(i, level.solution[i]),
          isTrue,
          reason: 'layout $index piece $i',
        );
      }
      expect(game.occupied, level.targets);
      expect(game.solved, isTrue);
      game.remove(0);
      expect(game.solved, isFalse);
    }
  });
  test('continuous shapes preserve the tiling and rotate silhouettes', () {
    final recent = <String>[];
    final distinct = <String>{};
    for (var index = 0; index < 600; index++) {
      final game = BlockFitRound(levelIndex: index);
      final board = game.level.rows.join();
      expect(recent, isNot(contains(board)), reason: 'phase $index');
      recent.add(board);
      if (recent.length > 8) recent.removeAt(0);
      distinct.add(board);
      for (var i = 0; i < game.pieces.length; i++) {
        final cells = game.footprint(i, game.level.solution[i]).toList()
          ..sort((a, b) => (a.$1 * 5 + a.$2).compareTo(b.$1 * 5 + b.$2));
        final tap = cells.first;
        expect(game.level.targets, contains(tap));
        expect(game.place(i, game.pieces[i].anchorForTap(tap)), isTrue);
      }
      expect(game.solved, isTrue);
      game.reset();
      for (final _ in game.pieces) {
        game.hint();
      }
      expect(game.solved, isTrue);
    }
    expect(distinct.length, greaterThan(70));
  });
  test(
    'initials, input validation, owner scope and entitlements are explicit',
    () async {
      expect(profileInitials('  Ana Maria Silva '), 'AS');
      expect(profileInitials('Érica'), 'É');
      expect(profileInitials(''), 'DV');
      expect(AccountValidation.email('a@example.com'), isTrue);
      expect(AccountValidation.email('not-an-email'), isFalse);
      expect(AccountValidation.password('1234567'), isFalse);
      expect(AccountValidation.password('12345678'), isTrue);
      expect(const AccountSession().localScope, 'locked');
      expect(const AccountSession(guest: true).localScope, 'guest');
      expect(const AccountSession(id: 'owner-a').localScope, 'owner-a');
      expect((await PreviewEntitlementSource().load()).hasAccess, isFalse);
      expect(
        const Entitlement(status: SubscriptionStatus.active).hasAccess,
        isFalse,
      );
    },
  );
}
