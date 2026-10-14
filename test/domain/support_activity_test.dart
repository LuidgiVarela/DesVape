import 'dart:math';

import 'package:desvape/features/craving/presentation/memory_round.dart';
import 'package:desvape/features/craving/presentation/support_activity.dart';
import 'package:desvape/features/journey/presentation/duration_parts.dart';
import 'package:test/test.dart';

void main() {
  test('memory has exactly 8 pairs, without score or automatic replay', () {
    final round = MemoryRound(random: Random(1));
    expect(round.cards, hasLength(16));
    for (var symbol = 0; symbol < 8; symbol++) {
      expect(round.cards.where((card) => card == symbol), hasLength(2));
    }
    for (var symbol = 0; symbol < 8; symbol++) {
      final indices = [
        for (var i = 0; i < 16; i++)
          if (round.cards[i] == symbol) i,
      ];
      expect(round.reveal(indices[0]), isTrue);
      expect(round.reveal(indices[1]), isTrue);
    }
    expect(round.solved, isTrue);
    expect(round.reveal(0), isFalse);
    expect(round.matched, hasLength(16));
  });
  test('same tile cannot match itself and a mismatch temporarily locks other tiles', () {
    final round = MemoryRound(random: Random(2));
    round.reveal(0);
    expect(round.reveal(0), isFalse);
    final different = round.cards.indexWhere(
      (value) => value != round.cards.first,
    );
    round.reveal(different);
    expect(round.waiting, isTrue);
    expect(round.reveal(15), isFalse);
    expect(round.matched, isEmpty);
    round.hideMismatch();
    expect(round.visible(0), isFalse);
    expect(round.waiting, isFalse);
  });
  test('memory ignores invalid positions', () {
    final round = MemoryRound();
    expect(round.reveal(-1), isFalse);
    expect(round.reveal(16), isFalse);
  });
  for (final activity in SupportActivity.values) {
    test('${activity.name} clips elapsed time and never finishes early', () {
      final start = DateTime(2026, 10, 10);
      expect(
        activity.elapsed(start, start.subtract(const Duration(seconds: 1))),
        0,
      );
      expect(activity.ready(activity.seconds - 1), isFalse);
      expect(
        activity.elapsed(start, start.add(const Duration(hours: 1))),
        activity.seconds,
      );
      expect(
        activity.ready(activity.seconds),
        activity != SupportActivity.fitting,
      );
    });
  }
  test(
    'fitting finishes only on solution; time alone never solves a silhouette',
    () {
      expect(SupportActivity.puzzle.ready(20, puzzleSolved: true), isTrue);
      expect(SupportActivity.breathing.ready(20, puzzleSolved: true), isFalse);
      expect(SupportActivity.fitting.ready(20, puzzleSolved: true), isTrue);
      expect(SupportActivity.fitting.ready(999), isFalse);
      expect(SupportActivity.fitting.seconds, 60);
    },
  );
  test('compact time separates days from hours and minutes', () {
    expect(DurationParts(const Duration(minutes: 7)).remainder, '7 min');
    expect(
      DurationParts(const Duration(hours: 1, minutes: 42)).remainder,
      '1h 42min',
    );
    final parts = DurationParts(const Duration(days: 2, hours: 5, minutes: 18));
    expect(parts.days, 2);
    expect(parts.remainder, '5h 18min');
    expect(DurationParts(const Duration(minutes: -1)).remainder, '0 min');
  });
}
