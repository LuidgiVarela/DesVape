import 'package:desvape/features/mascot/domain/mascot_state.dart';
import 'package:desvape/features/journey/domain/models.dart';
import 'package:test/test.dart';

import '../support/fixtures.dart';

void main() {
  test(
    'recent puff gives brief support, expires and respects undo/future time',
    () {
      JourneySnapshot data({int puffs = 1, DateTime? at}) => snapshot(
        days: [
          DailyProgress(
            date: dayKey(start),
            puffCount: puffs,
            target: 160,
            completedGoal: false,
            consumptionRecorded: true,
            cravingsHandled: 0,
            createdAt: start,
            updatedAt: start,
            lastPuffAt: at ?? start,
          ),
        ],
      );
      expect(MascotState.context(data(), start), MascotMood.support);
      expect(
        MascotState.context(data(), start.add(const Duration(minutes: 4))),
        MascotMood.support,
      );
      expect(
        MascotState.context(data(), start.add(const Duration(minutes: 5))),
        MascotMood.calm,
      );
      expect(MascotState.context(data(puffs: 0), start), MascotMood.calm);
      expect(
        MascotState.context(
          data(at: start.add(const Duration(minutes: 1))),
          start,
        ),
        MascotMood.calm,
      );
    },
  );
  test('no context remains calm', () {
    expect(MascotState.context(snapshot(), start), MascotMood.calm);
  });
  test('one recent puff is not a difficult day', () {
    expect(
      MascotState.context(
        snapshot(days: [progressDay(start, puffs: 1)]),
        start,
      ),
      MascotMood.calm,
    );
  });
  test('reduce considers target and time of day', () {
    final data = snapshot(days: [progressDay(start, puffs: 80)]);
    expect(MascotState.context(data, start), MascotMood.calm);
    expect(
      MascotState.context(data, start.add(const Duration(hours: 6))),
      MascotMood.bright,
    );
    expect(
      MascotState.context(
        snapshot(days: [progressDay(start, puffs: 170)]),
        start,
      ),
      MascotMood.support,
    );
  });
  test('quit distinguishes first start from recent resumption', () {
    final current = QuitSession(id: 2, startedAt: start);
    expect(
      MascotState.context(
        snapshot(goal: GoalType.quit, sessions: [current]),
        start,
      ),
      MascotMood.calm,
    );
    expect(
      MascotState.context(
        snapshot(goal: GoalType.quit, sessions: [current]),
        start.add(const Duration(hours: 6)),
      ),
      MascotMood.bright,
    );
    final resumed = snapshot(
      goal: GoalType.quit,
      sessions: [
        QuitSession(
          id: 1,
          startedAt: start.subtract(const Duration(days: 1)),
          endedAt: start,
        ),
        current,
      ],
    );
    expect(
      MascotState.context(resumed, start.add(const Duration(minutes: 5))),
      MascotMood.support,
    );
    expect(
      MascotState.context(resumed, start.add(const Duration(hours: 3))),
      MascotMood.calm,
    );
  });
  test('celebration returns to contextual mood', () {
    for (final mood in [
      MascotMood.calm,
      MascotMood.bright,
      MascotMood.support,
    ]) {
      for (final event in [
        MascotEvent.craving,
        MascotEvent.phase,
        MascotEvent.milestone,
      ]) {
        expect(
          MascotState.during(mood, event, Duration.zero),
          MascotMood.celebration,
        );
        expect(
          MascotState.during(mood, event, const Duration(milliseconds: 2400)),
          mood,
        );
      }
      expect(MascotState.during(mood, MascotEvent.puff, Duration.zero), mood);
    }
  });
  test('first puff is not a celebration milestone', () {
    expect(
      MascotState.milestones(
        snapshot(days: [progressDay(start, puffs: 1)]),
        start,
      ),
      0,
    );
  });
  test('tap sound never immediately repeats', () {
    final selector = MascotReactionSelector();
    String? last;
    final sounds = <String>{};
    for (var i = 0; i < 20; i++) {
      final next = selector.select(MascotEvent.tap);
      expect(next.sound, isNot(last));
      last = next.sound;
      sounds.add(last);
    }
    expect(sounds.length, 4);
    final craving = selector.select(MascotEvent.craving);
    expect(selector.select(MascotEvent.tap).sound, isNot(craving.sound));
    expect(selector.select(MascotEvent.puff).sound, 'attention');
    expect(selector.select(MascotEvent.phase).sound, 'celebrate');
    expect(selector.select(MascotEvent.milestone).sound, 'curious');
    expect(selector.select(MascotEvent.craving).sound, 'happy2');
  });
}
