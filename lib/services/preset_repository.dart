import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';
import '../models/preset.dart';
import '../models/workout_config.dart';

class DuplicateNameException implements Exception {
  final String name;
  const DuplicateNameException(this.name);
  @override
  String toString() => 'A preset named "$name" already exists.';
}

class PresetRepository {
  static const _boxName = 'presets';
  static const _uuid = Uuid();

  Box<Preset> get _box => Hive.box<Preset>(_boxName);

  List<Preset> getAll() {
    final presets = _box.values.toList();
    presets.sort((a, b) => a.createdAt.compareTo(b.createdAt));
    return presets;
  }

  Future<Preset> save(String name, WorkoutConfig config) async {
    _assertUniqueName(name, excludeId: null);
    final preset = Preset(
      id: _uuid.v4(),
      name: name,
      config: config,
      createdAt: DateTime.now().toUtc(),
    );
    await _box.put(preset.id, preset);
    return preset;
  }

  Future<void> update(String id, {String? name, WorkoutConfig? config}) async {
    final preset = _box.get(id);
    if (preset == null) return;
    if (name != null && name != preset.name) {
      _assertUniqueName(name, excludeId: id);
      preset.name = name;
    }
    if (config != null) preset.config = config;
    await preset.save();
  }

  Future<void> delete(String id) async {
    await _box.delete(id);
  }

  void _assertUniqueName(String name, {required String? excludeId}) {
    final duplicate = _box.values.any(
      (p) => p.name == name && p.id != excludeId,
    );
    if (duplicate) throw DuplicateNameException(name);
  }
}
