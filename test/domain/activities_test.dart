import 'dart:math';
import 'dart:io';

import 'package:test/test.dart';
import 'package:desvape/features/distractions/domain/paths_game.dart';
import 'package:desvape/features/distractions/domain/details_game.dart';
import 'package:desvape/features/distractions/domain/activity_session.dart';
import 'package:desvape/features/craving/presentation/memory_round.dart';
import 'package:desvape/features/craving/presentation/block_fit_round.dart';

void main() {
  test('ports rotate clockwise and return after four turns', () {
    expect(rotatePorts(10), 5);
    expect(rotatePorts(3), 6);
    var ports = 11;
    for (var i = 0; i < 4; i++) {
      ports = rotatePorts(ports);
    }
    expect(ports, 11);
  });
  test('all 12 authored paths are contiguous and have a working solution', () {
    expect(PathLevels.all, hasLength(12));
    for (final level in PathLevels.all) {
      expect(level.route.first % level.size, 0);
      expect(level.route.last % level.size, level.size - 1);
      expect(level.route.toSet().length, level.route.length);
      for (var i = 1; i < level.route.length; i++) {
        final a = level.route[i - 1], b = level.route[i];
        expect(
          (a ~/ level.size - b ~/ level.size).abs() +
              (a % level.size - b % level.size).abs(),
          1,
        );
      }
      final game = PathsGame(level);
      expect(
        game.solved,
        isFalse,
        reason: 'initial level must need interaction',
      );
      for (var hint = 0; hint < level.route.length; hint++) {
        game.hint();
      }
      expect(game.solved, isTrue);
    }
  });
  test(
    'invalid connection stays incomplete; undo and reset restore exact state',
    () {
      final game = PathsGame(PathLevels.all.first);
      final initial = List.of(game.cells);
      expect(game.solved, isFalse);
      game.rotate(4);
      expect(game.solved, isTrue);
      game.undo();
      expect(game.cells, initial);
      expect(game.solved, isFalse);
      game.rotate(0);
      game.reset();
      expect(game.cells, initial);
      expect(game.canUndo, isFalse);
      game.rotate(-1);
      game.rotate(99);
      expect(game.cells, initial);
    },
  );
  test(
    'shape hints, undo and reset preserve an exact solution in all 12 levels',
    () {
      expect(FitLevels.all, hasLength(12));
      for (var i = 0; i < FitLevels.all.length; i++) {
        final game = BlockFitRound(levelIndex: i);
        game.hint();
        final first = game.occupied;
        expect(first, isNotEmpty);
        game.undo();
        expect(game.occupied, isEmpty);
        for (var n = 0; n < game.pieces.length; n++) {
          game.hint();
        }
        expect(game.solved, isTrue);
        game.reset();
        expect(game.occupied, isEmpty);
        expect(game.canUndo, isFalse);
      }
    },
  );
  test(
    'garden has pairs, mismatch delay and completion for every difficulty',
    () {
      for (var pairs = 3; pairs <= 8; pairs++) {
        final game = MemoryRound(pairs: pairs, random: Random(2));
        expect(game.cards, hasLength(pairs * 2));
        game.reveal(0);
        expect(game.reveal(0), isFalse);
        final other = game.cards.indexWhere((v) => v != game.cards[0]);
        game.reveal(other);
        expect(game.waiting, isTrue);
        game.hideMismatch();
        expect(game.matched, isEmpty);
        for (var p = 0; p < pairs; p++) {
          final positions = [
            for (var i = 0; i < game.cards.length; i++)
              if (game.cards[i] == p) i,
          ];
          expect(positions, hasLength(2));
          game.reveal(positions[0]);
          game.reveal(positions[1]);
        }
        expect(game.solved, isTrue);
      }
    },
  );
  test(
    'scene hit regions reject misses and duplicates and finish exactly once',
    () {
      expect(DetailScenes.all, hasLength(8));
      expect(DetailScenes.all.map((s) => s.id).toSet(), hasLength(8));
      for (final scene in DetailScenes.all) {
        expect(File(scene.asset).existsSync(), isTrue);
        expect(scene.targets, hasLength(5));
        expect(scene.targets.map((t) => t.id).toSet(), hasLength(5));
        final game = DetailsGame(scene);
        expect(game.tap(-1, .5), isNull);
        expect(game.tap(1.1, 0), isNull);
        for (final target in scene.targets) {
          expect(
            target.x >= 0 &&
                target.y >= 0 &&
                target.x + target.width <= 1 &&
                target.y + target.height <= 1,
            isTrue,
          );
          expect(game.solved, isFalse);
          final x = target.x + target.width / 2,
              y = target.y + target.height / 2;
          expect(game.tap(x, y), target.id);
          expect(game.tap(x, y), isNull);
        }
        expect(game.solved, isTrue);
        expect(game.hint, isNull);
      }
    },
  );
  test('session checks only at boundaries; one-phase extension and answers are explicit', () {
    final now = DateTime(2026, 10, 11);
    final session = ActivitySession('test', now);
    expect(
      session.boundary('a', now.add(const Duration(seconds: 30))),
      isFalse,
    );
    expect(
      session.boundary('a', now.add(const Duration(seconds: 40))),
      isFalse,
    );
    expect(session.boundary('b', now.add(const Duration(seconds: 50))), isTrue);
    session.extend(now, onePhase: true);
    expect(session.boundary('c', now), isTrue);
    session.extend(now);
    expect(session.boundary('d', now.add(const Duration(minutes: 3))), isTrue);
    for (final result in UrgeResult.values) {
      expect(
        ActivitySession.recordsCraving(result),
        result == UrgeResult.passed,
      );
    }
  });
  test('partial paths highlight only cells reachable from the entry', () {
    final game = PathsGame(PathLevels.all.first);
    expect(game.connected, {3});
    game.rotate(3);
    expect(game.connected, isEmpty);
    game.undo();
    game.rotate(4);
    expect(game.connected, {3, 4, 5});
    expect(game.solved, isTrue);
  });
}
