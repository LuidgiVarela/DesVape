import 'dart:math';

class SceneTarget {
  const SceneTarget(this.id, this.x, this.y, this.width, this.height);
  final String id;
  final double x, y, width, height;
  bool contains(double px, double py) =>
      px >= x && px <= x + width && py >= y && py <= y + height;
}

class DetailScene {
  const DetailScene(this.id, this.asset, this.targets, {this.mirrored = false});
  final bool mirrored;
  final String id, asset;
  final List<SceneTarget> targets;
}

abstract final class DetailScenes {
  static DetailScene at(int index) {
    if (index < all.length) return all[index];
    final base = all[index % all.length];
    final cycle = index ~/ all.length;
    final mirrored = cycle.isOdd;
    // Rotate the omitted object and vary which other object is omitted.
    final offset = (cycle + index % all.length) % base.targets.length;
    final count = 3 + (cycle ~/ 5 + index % all.length) % 2;
    final targets = <SceneTarget>[];
    for (var i = 0; i < count; i++) {
      final t = base.targets[(offset + i) % base.targets.length];
      targets.add(
        mirrored
            ? SceneTarget(t.id, 1 - t.x - t.width, t.y, t.width, t.height)
            : t,
      );
    }
    targets.shuffle(Random(index));
    return DetailScene(base.id, base.asset, targets, mirrored: mirrored);
  }

  // Normalized image coordinates, measured on the bundled, uncropped square assets.
  static const all = [
    DetailScene('garden', 'assets/activities/garden.png', [
      SceneTarget('key', .228, .077, .099, .052),
      SceneTarget('blueCup', .598, .084, .099, .067),
      SceneTarget('scissors', .458, .409, .143, .049),
      SceneTarget('wateringCan', .13, .64, .282, .22),
      SceneTarget('butterfly', .81, .775, .083, .07),
    ]),
    DetailScene('lake', 'assets/activities/lake.png', [
      SceneTarget('apple', .054, .304, .084, .062),
      SceneTarget('bird', .833, .053, .121, .101),
      SceneTarget('book', .214, .552, .249, .117),
      SceneTarget('whiteCup', .655, .511, .125, .075),
      SceneTarget('shell', .765, .831, .105, .071),
    ]),
    DetailScene('study', 'assets/activities/study.png', [
      SceneTarget('key', .095, .083, .100, .055),
      SceneTarget('blueCup', .810, .373, .125, .090),
      SceneTarget('scissors', .410, .522, .215, .060),
      SceneTarget('ochreBook', .005, .538, .316, .128),
      SceneTarget('apple', .846, .610, .123, .123),
    ]),
    DetailScene('kitchen', 'assets/activities/kitchen.png', [
      SceneTarget('blueCup', .096, .084, .087, .064),
      SceneTarget('apple', .144, .470, .073, .075),
      SceneTarget('key', .631, .263, .037, .096),
      SceneTarget('whiteCup', .763, .737, .149, .125),
      SceneTarget('butterfly', .884, .061, .083, .078),
    ]),
    DetailScene('balcony', 'assets/activities/balcony.png', [
      SceneTarget('butterfly', .113, .034, .119, .112),
      SceneTarget('bird', .863, .237, .107, .090),
      SceneTarget('book', .445, .572, .190, .074),
      SceneTarget('wateringCan', .066, .705, .271, .195),
      SceneTarget('blueCup', .847, .621, .118, .091),
    ]),
    DetailScene('reading', 'assets/activities/reading.png', [
      SceneTarget('whiteCup', .098, .063, .086, .063),
      SceneTarget('key', .709, .095, .039, .093),
      SceneTarget('ochreBook', .448, .563, .167, .075),
      SceneTarget('apple', .109, .531, .072, .072),
      SceneTarget('bird', .870, .400, .096, .084),
    ]),
    DetailScene('park', 'assets/activities/park.png', [
      SceneTarget('bird', .072, .055, .121, .116),
      SceneTarget('butterfly', .854, .150, .114, .099),
      SceneTarget('book', .202, .500, .188, .077),
      SceneTarget('apple', .481, .432, .076, .052),
      SceneTarget('key', .454, .856, .120, .074),
    ]),
    DetailScene('beach', 'assets/activities/beach.png', [
      SceneTarget('shell', .047, .781, .186, .129),
      SceneTarget('blueCup', .295, .563, .173, .131),
      SceneTarget('book', .591, .658, .379, .172),
      SceneTarget('apple', .073, .319, .114, .078),
      SceneTarget('butterfly', .859, .063, .108, .115),
    ]),
  ];
}

class DetailsGame {
  DetailsGame(this.scene);
  final DetailScene scene;
  final Set<String> found = {};
  bool get solved => found.length == scene.targets.length;
  SceneTarget? get hint {
    for (final target in scene.targets) {
      if (!found.contains(target.id)) return target;
    }
    return null;
  }

  String? tap(double x, double y) {
    for (final target in scene.targets) {
      if (!found.contains(target.id) && target.contains(x, y)) {
        found.add(target.id);
        return target.id;
      }
    }
    return null;
  }
}
