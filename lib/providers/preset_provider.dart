import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/preset.dart';
import '../models/workout_config.dart';
import '../services/preset_repository.dart';

final presetRepositoryProvider = Provider<PresetRepository>(
  (_) => PresetRepository(),
);

class PresetNotifier extends StateNotifier<List<Preset>> {
  final PresetRepository _repo;

  PresetNotifier(this._repo) : super(_repo.getAll());

  Future<void> save(String name, WorkoutConfig config) async {
    await _repo.save(name, config);
    state = _repo.getAll();
  }

  Future<void> update(String id, {String? name, WorkoutConfig? config}) async {
    await _repo.update(id, name: name, config: config);
    state = _repo.getAll();
  }

  Future<void> delete(String id) async {
    await _repo.delete(id);
    state = _repo.getAll();
  }

  void refresh() => state = _repo.getAll();
}

final presetProvider =
    StateNotifierProvider<PresetNotifier, List<Preset>>((ref) {
  return PresetNotifier(ref.watch(presetRepositoryProvider));
});
