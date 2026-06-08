import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:crimp/models/preset.dart';
import 'package:crimp/models/workout_config.dart';
import 'package:crimp/services/preset_repository.dart';

void main() {
  late PresetRepository repo;

  const config = WorkoutConfig(
    name: 'Crimps',
    hangDuration: 7,
    restBetweenReps: 3,
    repsPerSet: 6,
    restBetweenSets: 180,
    sets: 5,
  );

  setUpAll(() async {
    await Hive.initFlutter();
    Hive.registerAdapter(WorkoutConfigAdapter());
    Hive.registerAdapter(PresetAdapter());
  });

  setUp(() async {
    await Hive.openBox<Preset>('presets');
    repo = PresetRepository();
  });

  tearDown(() async {
    await Hive.box<Preset>('presets').clear();
    await Hive.box<Preset>('presets').close();
  });

  group('save', () {
    test('saves preset and returns it with generated id', () async {
      final preset = await repo.save('My Preset', config);
      expect(preset.id, isNotEmpty);
      expect(preset.name, 'My Preset');
      expect(preset.config, config);
    });

    test('saved preset appears in getAll', () async {
      await repo.save('My Preset', config);
      expect(repo.getAll().length, 1);
    });

    test('throws DuplicateNameException for duplicate name', () async {
      await repo.save('My Preset', config);
      expect(
        () => repo.save('My Preset', config),
        throwsA(isA<DuplicateNameException>()),
      );
    });
  });

  group('getAll', () {
    test('returns presets sorted by createdAt ascending', () async {
      await repo.save('A', config);
      await Future.delayed(const Duration(milliseconds: 10));
      await repo.save('B', config.copyWith(name: 'B'));
      final all = repo.getAll();
      expect(all[0].name, 'A');
      expect(all[1].name, 'B');
    });

    test('returns empty list when no presets', () {
      expect(repo.getAll(), isEmpty);
    });
  });

  group('update', () {
    test('updates name and config in place', () async {
      final preset = await repo.save('Old', config);
      await repo.update(preset.id, name: 'New');
      expect(repo.getAll().first.name, 'New');
    });

    test('throws DuplicateNameException when renaming to existing name', () async {
      await repo.save('A', config);
      final b = await repo.save('B', config.copyWith(name: 'B'));
      expect(
        () => repo.update(b.id, name: 'A'),
        throwsA(isA<DuplicateNameException>()),
      );
    });

    test('allows updating to same name (no-op on uniqueness check)', () async {
      final preset = await repo.save('Same', config);
      await expectLater(
        repo.update(preset.id, name: 'Same'),
        completes,
      );
    });
  });

  group('delete', () {
    test('removes preset from store', () async {
      final preset = await repo.save('Gone', config);
      await repo.delete(preset.id);
      expect(repo.getAll(), isEmpty);
    });

    test('no-op on unknown id', () async {
      await expectLater(repo.delete('nonexistent'), completes);
    });
  });
}
