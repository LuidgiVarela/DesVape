enum UrgeIntensity { light, medium, strong }

enum PuffTrigger {
  boredom,
  anxiety,
  stress,
  afterMeal,
  friends,
  alcohol,
  work,
  habit,
  other,
}

class CravingContext {
  const CravingContext({
    required this.id,
    required this.startedAt,
    this.before,
    this.after,
    this.finishedAt,
    this.activities = const [],
    this.handled = false,
  });
  final String id;
  final DateTime startedAt;
  final DateTime? finishedAt;
  final UrgeIntensity? before, after;
  final List<String> activities;
  final bool handled;
  bool get paired => before != null && after != null && finishedAt != null;
  bool get improved => paired && after!.index < before!.index;
}

class TriggerRecord {
  const TriggerRecord(this.timestamp, this.trigger);
  final DateTime timestamp;
  final PuffTrigger trigger;
}

class ContextData {
  const ContextData(this.triggers, this.pauses);
  final List<TriggerRecord> triggers;
  final List<CravingContext> pauses;
}

class ContextInsights {
  ContextInsights(ContextData data, DateTime now) {
    final local = now.toLocal();
    final start = DateTime(local.year, local.month, local.day - 6);
    for (final record in data.triggers) {
      if (!record.timestamp.isBefore(start) && !record.timestamp.isAfter(now)) {
        counts.update(record.trigger, (v) => v + 1, ifAbsent: () => 1);
      }
    }
    final paired =
        data.pauses
            .where(
              (p) =>
                  p.paired &&
                  !p.finishedAt!.isAfter(now) &&
                  !p.finishedAt!.isBefore(
                    now.subtract(const Duration(days: 30)),
                  ),
            )
            .toList()
          ..sort((a, b) => b.finishedAt!.compareTo(a.finishedAt!));
    recent = paired.take(10).toList();
  }
  final counts = <PuffTrigger, int>{};
  late final List<CravingContext> recent;
  int get tagged => counts.values.fold(0, (a, b) => a + b);
  bool get enoughTriggers => tagged >= 5;
  List<PuffTrigger> get top {
    if (!enoughTriggers) return [];
    return (counts.keys.toList()..sort((a, b) {
          final n = counts[b]!.compareTo(counts[a]!);
          return n == 0 ? a.index.compareTo(b.index) : n;
        }))
        .take(3)
        .toList();
  }

  PuffTrigger? get dominant =>
      top.isNotEmpty &&
          counts[top.first]! >= 3 &&
          (top.length == 1 || counts[top[0]] != counts[top[1]])
      ? top.first
      : null;
  bool get enoughPauses => recent.length >= 5;
  int get improved => recent.where((p) => p.improved).length;
}
