import 'package:desvape/features/context/domain/quick_context.dart';
import 'package:test/test.dart';

void main() {
  final now = DateTime(2026, 10, 13, 18);
  CravingContext pause(
    int id, {
    UrgeIntensity? before = UrgeIntensity.strong,
    UrgeIntensity? after = UrgeIntensity.medium,
  }) => CravingContext(
    id: '$id',
    startedAt: now.subtract(const Duration(minutes: 5)),
    finishedAt: now,
    before: before,
    after: after,
  );
  test('improvement is ordinal, never an automatic handled confirmation', () {
    expect(pause(1).improved, isTrue);
    expect(pause(1).handled, isFalse);
    expect(
      pause(
        1,
        before: UrgeIntensity.medium,
        after: UrgeIntensity.strong,
      ).improved,
      isFalse,
    );
    expect(
      pause(
        1,
        before: UrgeIntensity.light,
        after: UrgeIntensity.light,
      ).improved,
      isFalse,
    );
    expect(pause(1, before: null).paired, isFalse);
    expect(pause(1, after: null).improved, isFalse);
  });
  test('trigger thresholds, top three, tie and seven civil day window', () {
    final records = [
      for (var i = 0; i < 3; i++) TriggerRecord(now, PuffTrigger.boredom),
      TriggerRecord(now, PuffTrigger.anxiety),
    ];
    expect(ContextInsights(ContextData(records, []), now).top, isEmpty);
    records.add(TriggerRecord(now, PuffTrigger.stress));
    final insight = ContextInsights(ContextData(records, []), now);
    expect(insight.top.length, 3);
    expect(insight.dominant, PuffTrigger.boredom);
    expect(insight.tagged, 5);
    records.addAll([
      TriggerRecord(now, PuffTrigger.anxiety),
      TriggerRecord(now, PuffTrigger.anxiety),
    ]);
    expect(ContextInsights(ContextData(records, []), now).dominant, isNull);
    records.add(
      TriggerRecord(now.subtract(const Duration(days: 7)), PuffTrigger.boredom),
    );
    records.add(
      TriggerRecord(now.add(const Duration(minutes: 1)), PuffTrigger.boredom),
    );
    expect(ContextInsights(ContextData(records, []), now).tagged, 7);
  });
  test(
    'pause insight requires five paired records, excludes skips and caps ten',
    () {
      final pauses = [
        for (var i = 0; i < 4; i++) pause(i),
        pause(5, before: null),
      ];
      expect(
        ContextInsights(ContextData([], pauses), now).enoughPauses,
        isFalse,
      );
      pauses.add(pause(6));
      final insight = ContextInsights(ContextData([], pauses), now);
      expect(insight.enoughPauses, isTrue);
      expect(insight.improved, 5);
      expect(
        ContextInsights(
          ContextData([], [for (var i = 0; i < 12; i++) pause(i)]),
          now,
        ).recent.length,
        10,
      );
      expect(
        ContextInsights(
          ContextData([], pauses),
          now.add(const Duration(days: 31)),
        ).enoughPauses,
        isFalse,
      );
    },
  );
}
