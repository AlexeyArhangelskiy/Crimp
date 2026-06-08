import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:crimp/models/session_state.dart';
import 'package:crimp/models/workout_config.dart';
import 'package:crimp/services/timer_service.dart';

void main() {
  late TimerService service;

  setUp(() => service = TimerService());
  tearDown(service.stop);

  const base = WorkoutConfig(
    name: 'Test',
    hangDuration: 3,
    restBetweenReps: 2,
    repsPerSet: 2,
    restBetweenSets: 4,
    sets: 2,
  );

  List<SessionState> collectSync(WorkoutConfig config, int seconds) {
    final states = <SessionState>[];
    fakeAsync((async) {
      service.start(config);
      service.stream!.listen(states.add);
      async.elapse(Duration(seconds: seconds));
    });
    return states;
  }

  group('phase sequence', () {
    test('first emission is HANG set=1 rep=1 remaining=hangDuration', () {
      final states = collectSync(base, 0);
      expect(states.first.phase, Phase.hang);
      expect(states.first.currentSet, 1);
      expect(states.first.currentRep, 1);
      expect(states.first.remainingSeconds, 3);
    });

    test('full 2×2 sequence ends with DONE', () {
      // 2 sets, 2 reps: hang3 restRep2 hang3 restSet4 hang3 restRep2 hang3 = 20s + 1 initial emit
      final states = collectSync(base, 22);
      expect(states.last.phase, Phase.done);
    });

    test('transitions: HANG→REST_REP between reps', () {
      final states = collectSync(base, 4);
      final phases = states.map((s) => s.phase).toList();
      expect(phases, containsAllInOrder([Phase.hang, Phase.restRep]));
    });

    test('transitions: REST_REP→HANG for next rep', () {
      final states = collectSync(base, 6);
      final phases = states.map((s) => s.phase).toList();
      expect(phases, containsAllInOrder([Phase.restRep, Phase.hang]));
    });

    test('transitions: last rep of set → REST_SET', () {
      final states = collectSync(base, 10);
      final phases = states.map((s) => s.phase).toList();
      expect(phases, containsAllInOrder([Phase.hang, Phase.restSet]));
    });
  });

  group('edge cases', () {
    test('restBetweenReps=0: HANG transitions directly to next HANG', () {
      final c = base.copyWith(restBetweenReps: 0);
      final states = collectSync(c, 5);
      final phases = states.map((s) => s.phase).toList();
      expect(phases.contains(Phase.restRep), isFalse);
    });

    test('restBetweenSets=0: last rep of set transitions directly to next HANG', () {
      final c = base.copyWith(restBetweenSets: 0);
      final states = collectSync(c, 14);
      final phases = states.map((s) => s.phase).toList();
      expect(phases.contains(Phase.restSet), isFalse);
    });

    test('sets=1: no REST_SET phase emitted', () {
      final c = base.copyWith(sets: 1);
      final states = collectSync(c, 10);
      expect(states.any((s) => s.phase == Phase.restSet), isFalse);
    });
  });

  group('pause and resume', () {
    test('pause stops countdown', () {
      fakeAsync((async) {
        service.start(base);
        final states = <SessionState>[];
        service.stream!.listen(states.add);
        async.elapse(const Duration(seconds: 1));
        service.pause();
        final countAtPause = states.last.remainingSeconds;
        async.elapse(const Duration(seconds: 3));
        expect(states.last.remainingSeconds, countAtPause);
        expect(states.last.paused, isTrue);
      });
    });

    test('resume continues from frozen second', () {
      fakeAsync((async) {
        service.start(base);
        final states = <SessionState>[];
        service.stream!.listen(states.add);
        async.elapse(const Duration(seconds: 1));
        service.pause();
        final frozenRemaining = states.last.remainingSeconds;
        async.elapse(const Duration(seconds: 5));
        service.resume();
        async.elapse(const Duration(seconds: 1));
        expect(states.last.remainingSeconds, frozenRemaining - 1);
        expect(states.last.paused, isFalse);
      });
    });
  });

  group('stop', () {
    test('stop closes stream', () {
      bool closed = false;
      fakeAsync((async) {
        service.start(base);
        service.stream!.listen((_) {}, onDone: () => closed = true);
        async.elapse(const Duration(seconds: 1));
        service.stop();
        async.elapse(const Duration(milliseconds: 100));
      });
      expect(closed, isTrue);
    });
  });
}
