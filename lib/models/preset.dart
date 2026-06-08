import 'package:hive/hive.dart';
import 'workout_config.dart';

part 'preset.g.dart';

@HiveType(typeId: 0)
class Preset extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  String name;

  @HiveField(2)
  WorkoutConfig config;

  @HiveField(3)
  final DateTime createdAt;

  Preset({
    required this.id,
    required this.name,
    required this.config,
    required this.createdAt,
  });

  String get summary {
    final sets = config.sets;
    return '${config.repsPerSet} × ${config.hangDuration}s hang · '
        '$sets ${sets == 1 ? "set" : "sets"}';
  }
}
