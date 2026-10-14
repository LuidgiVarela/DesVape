enum ActivityGame { paths, shapes, garden, details }

enum UrgeResult { passed, reduced, strong }

class ActivitySession {
  ActivitySession(this.id, this.startedAt) : windowStart = startedAt;
  final String id;
  final DateTime startedAt;
  DateTime windowStart;
  int boundaries = 0;
  int phaseLimit = 2;
  final Set<String> _boundaries = {};
  bool boundary(String attempt, DateTime now) {
    if (_boundaries.add(attempt)) boundaries++;
    return boundaries >= phaseLimit ||
        now.difference(windowStart) >= const Duration(minutes: 2);
  }

  void extend(DateTime now, {bool onePhase = false}) {
    boundaries = 0;
    windowStart = now;
    phaseLimit = onePhase ? 1 : 2;
  }

  static bool recordsCraving(UrgeResult result) => result == UrgeResult.passed;
}
