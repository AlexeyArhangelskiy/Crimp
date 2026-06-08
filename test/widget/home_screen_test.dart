import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:crimp/models/preset.dart';
import 'package:crimp/models/workout_config.dart';
import 'package:crimp/providers/preset_provider.dart';
import 'package:crimp/screens/home_screen.dart';

const _config = WorkoutConfig(
  name: 'Crimps',
  hangDuration: 7,
  restBetweenReps: 3,
  repsPerSet: 6,
  restBetweenSets: 180,
  sets: 5,
);

Preset _makePreset(String id, String name) => Preset(
      id: id,
      name: name,
      config: _config,
      createdAt: DateTime(2026, 1, 1),
    );

Widget buildWithPresets(List<Preset> presets) {
  return ProviderScope(
    overrides: [
      presetProvider.overrideWith(
        (ref) => _FakePresetNotifier(presets),
      ),
    ],
    child: const MaterialApp(home: HomeScreen()),
  );
}

class _FakePresetNotifier extends StateNotifier<List<Preset>> {
  _FakePresetNotifier(super.state);
  @override
  Future<void> delete(String id) async =>
      state = state.where((p) => p.id != id).toList();
  @override
  Future<void> save(String name, WorkoutConfig config) async {}
  @override
  Future<void> update(String id, {String? name, WorkoutConfig? config}) async {}
}

void main() {
  group('HomeScreen — empty state', () {
    testWidgets('shows empty state CTA when no presets', (tester) async {
      await tester.pumpWidget(buildWithPresets([]));
      expect(find.text('Create your first workout'), findsOneWidget);
    });

    testWidgets('does not show preset list when empty', (tester) async {
      await tester.pumpWidget(buildWithPresets([]));
      expect(find.byType(ListView), findsNothing);
    });
  });

  group('HomeScreen — populated state', () {
    testWidgets('shows preset cards', (tester) async {
      final presets = [_makePreset('1', 'My Preset')];
      await tester.pumpWidget(buildWithPresets(presets));
      expect(find.text('My Preset'), findsOneWidget);
    });

    testWidgets('shows correct summary text', (tester) async {
      final presets = [_makePreset('1', 'My Preset')];
      await tester.pumpWidget(buildWithPresets(presets));
      expect(find.textContaining('6 × 7s hang'), findsOneWidget);
    });

    testWidgets('delete shows confirmation dialog', (tester) async {
      final presets = [_makePreset('1', 'My Preset')];
      await tester.pumpWidget(buildWithPresets(presets));
      await tester.tap(find.byIcon(Icons.more_vert));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();
      expect(find.text('Delete preset?'), findsOneWidget);
    });

    testWidgets('cancel on delete dialog keeps preset', (tester) async {
      final presets = [_makePreset('1', 'My Preset')];
      await tester.pumpWidget(buildWithPresets(presets));
      await tester.tap(find.byIcon(Icons.more_vert));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(find.text('My Preset'), findsOneWidget);
    });
  });
}
