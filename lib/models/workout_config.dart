import 'package:hive/hive.dart';

part 'workout_config.g.dart';

@HiveType(typeId: 1)
class WorkoutConfig {
  @HiveField(0)
  final String name;

  @HiveField(1)
  final int hangDuration;

  @HiveField(2)
  final int restBetweenReps;

  @HiveField(3)
  final int repsPerSet;

  @HiveField(4)
  final int restBetweenSets;

  @HiveField(5)
  final int sets;

  const WorkoutConfig({
    required this.name,
    required this.hangDuration,
    required this.restBetweenReps,
    required this.repsPerSet,
    required this.restBetweenSets,
    required this.sets,
  });

  static const nameMaxLength = 50;
  static const hangDurationMin = 1, hangDurationMax = 60;
  static const restBetweenRepsMin = 0, restBetweenRepsMax = 120;
  static const repsPerSetMin = 1, repsPerSetMax = 20;
  static const restBetweenSetsMin = 0, restBetweenSetsMax = 300;
  static const setsMin = 1, setsMax = 10;

  bool get isValid =>
      name.isNotEmpty &&
      name.length <= nameMaxLength &&
      hangDuration >= hangDurationMin &&
      hangDuration <= hangDurationMax &&
      restBetweenReps >= restBetweenRepsMin &&
      restBetweenReps <= restBetweenRepsMax &&
      repsPerSet >= repsPerSetMin &&
      repsPerSet <= repsPerSetMax &&
      restBetweenSets >= restBetweenSetsMin &&
      restBetweenSets <= restBetweenSetsMax &&
      sets >= setsMin &&
      sets <= setsMax;

  int get totalDurationSeconds {
    final perSet = repsPerSet * hangDuration +
        (repsPerSet - 1) * restBetweenReps;
    final setRests = (sets - 1) * restBetweenSets;
    return sets * perSet + setRests;
  }

  WorkoutConfig copyWith({
    String? name,
    int? hangDuration,
    int? restBetweenReps,
    int? repsPerSet,
    int? restBetweenSets,
    int? sets,
  }) =>
      WorkoutConfig(
        name: name ?? this.name,
        hangDuration: hangDuration ?? this.hangDuration,
        restBetweenReps: restBetweenReps ?? this.restBetweenReps,
        repsPerSet: repsPerSet ?? this.repsPerSet,
        restBetweenSets: restBetweenSets ?? this.restBetweenSets,
        sets: sets ?? this.sets,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is WorkoutConfig &&
          name == other.name &&
          hangDuration == other.hangDuration &&
          restBetweenReps == other.restBetweenReps &&
          repsPerSet == other.repsPerSet &&
          restBetweenSets == other.restBetweenSets &&
          sets == other.sets;

  @override
  int get hashCode => Object.hash(
      name, hangDuration, restBetweenReps, repsPerSet, restBetweenSets, sets);
}
