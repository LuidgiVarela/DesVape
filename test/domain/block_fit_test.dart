import 'package:desvape/features/craving/presentation/block_fit_round.dart';
import 'package:desvape/features/profile/domain/account_profile.dart';
import 'package:desvape/features/account/domain/account_repository.dart';
import 'package:desvape/features/plans/domain/entitlement.dart';
import 'package:test/test.dart';

void main() {
  test(
    'each stage is solvable, clears lines and the third ends the session',
    () {
      final game = BlockFitRound();
      for (var stage = 0; stage < 3; stage++) {
        expect(game.stage, stage);
        expect(game.stuck, isFalse);
        expect(game.next(), isFalse);
        for (var i = 0; i < game.pieces.length && !game.complete; i++) {
          expect(game.place(i, game.pieces[i].solution), isTrue);
          expect(game.place(i, game.pieces[i].solution), isFalse);
        }
        expect(game.complete, isTrue);
        expect(game.lines, greaterThanOrEqualTo(game.target));
        expect(game.solved, stage == 2);
        expect(game.next(), stage < 2);
      }
      expect(game.solved, isTrue);
      expect(game.next(), isFalse);
    },
  );
  test('invalid or overlapping placements never consume a piece', () {
    final game = BlockFitRound();
    final before = game.occupied.toSet();
    expect(game.place(-1, (0, 0)), isFalse);
    expect(game.place(0, (-1, 0)), isFalse);
    expect(game.place(0, (0, 5)), isFalse);
    expect(game.place(0, (0, 3)), isFalse);
    expect(game.used, isEmpty);
    expect(game.occupied, before);
    game.place(0, (0, 0));
    expect(game.lastCleared, isNotEmpty);
    expect(game.lastCleared.intersection(game.occupied), isEmpty);
    game.resetStage();
    expect(game.occupied, before);
    expect(game.used, isEmpty);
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
