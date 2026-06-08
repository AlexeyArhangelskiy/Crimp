import 'package:flutter_test/flutter_test.dart';
import 'package:crimp/models/workout_config.dart';

void main() {
  const valid = WorkoutConfig(
    name: 'Test',
    hangDuration: 7,
    restBetweenReps: 3,
    repsPerSet: 6,
    restBetweenSets: 180,
    sets: 5,
  );

  group('WorkoutConfig.isValid', () {
    test('valid config passes', () => expect(valid.isValid, isTrue));

    test('empty name fails', () {
      expect(valid.copyWith(name: '').isValid, isFalse);
    });

    test('name over 50 chars fails', () {
      expect(valid.copyWith(name: 'x' * 51).isValid, isFalse);
    });

    test('hangDuration below min fails', () {
      expect(valid.copyWith(hangDuration: 0).isValid, isFalse);
    });

    test('hangDuration above max fails', () {
      expect(valid.copyWith(hangDuration: 61).isValid, isFalse);
    });

    test('restBetweenReps = 0 is valid (no rest between reps)', () {
      expect(valid.copyWith(restBetweenReps: 0).isValid, isTrue);
    });

    test('restBetweenReps above max fails', () {
      expect(valid.copyWith(restBetweenReps: 121).isValid, isFalse);
    });

    test('repsPerSet below min fails', () {
      expect(valid.copyWith(repsPerSet: 0).isValid, isFalse);
    });

    test('repsPerSet above max fails', () {
      expect(valid.copyWith(repsPerSet: 21).isValid, isFalse);
    });

    test('restBetweenSets = 0 is valid (no rest between sets)', () {
      expect(valid.copyWith(restBetweenSets: 0).isValid, isTrue);
    });

    test('restBetweenSets above max fails', () {
      expect(valid.copyWith(restBetweenSets: 301).isValid, isFalse);
    });

    test('sets below min fails', () {
      expect(valid.copyWith(sets: 0).isValid, isFalse);
    });

    test('sets above max fails', () {
      expect(valid.copyWith(sets: 11).isValid, isFalse);
    });
  });

  group('WorkoutConfig.totalDurationSeconds', () {
    test('standard config: 7s hang, 3s rest-rep, 6 reps, 180s rest-set, 5 sets', () {
      // Per set: 6×7 + 5×3 = 42+15 = 57s; set rests: 4×180 = 720s; total: 5×57+720 = 1005s
      expect(valid.totalDurationSeconds, 1005);
    });

    test('single set: no set rest', () {
      final c = valid.copyWith(sets: 1);
      // 6×7 + 5×3 = 57
      expect(c.totalDurationSeconds, 57);
    });

    test('restBetweenReps = 0: no rest between reps', () {
      final c = valid.copyWith(restBetweenReps: 0);
      // Per set: 6×7 + 5×0 = 42; set rests: 4×180=720; total: 5×42+720=930
      expect(c.totalDurationSeconds, 930);
    });

    test('restBetweenSets = 0: no rest between sets', () {
      final c = valid.copyWith(restBetweenSets: 0);
      // Per set: 57; total: 5×57 = 285
      expect(c.totalDurationSeconds, 285);
    });

    test('single rep single set: just hang duration', () {
      final c = WorkoutConfig(
        name: 'x', hangDuration: 10,
        restBetweenReps: 5, repsPerSet: 1,
        restBetweenSets: 60, sets: 1,
      );
      expect(c.totalDurationSeconds, 10);
    });
  });
}
