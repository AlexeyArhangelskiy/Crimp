import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/preset.dart';
import '../providers/preset_provider.dart';
import '../services/preset_repository.dart';
import '../widgets/preset_card.dart';
import 'timer_screen.dart';
import 'workout_builder_screen.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  Future<void> _confirmDelete(
      BuildContext context, WidgetRef ref, Preset preset) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete preset?'),
        content: Text('Delete "${preset.name}"? This cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await ref.read(presetProvider.notifier).delete(preset.id);
    }
  }

  Future<void> _savePreset(
      BuildContext context, WidgetRef ref, String name, Preset preset) async {
    try {
      await ref.read(presetProvider.notifier).update(preset.id, name: name);
    } on DuplicateNameException catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.toString())));
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final presets = ref.watch(presetProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Crimp')),
      body: presets.isEmpty ? _EmptyState() : _PresetList(presets: presets),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const WorkoutBuilderScreen()),
        ),
        icon: const Icon(Icons.add),
        label: const Text('New Workout'),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.fitness_center, size: 64, color: Colors.grey),
          const SizedBox(height: 16),
          Text('No workouts yet',
              style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          const Text('Tap + New Workout to get started'),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const WorkoutBuilderScreen()),
            ),
            child: const Text('Create your first workout'),
          ),
        ],
      ),
    );
  }
}

class _PresetList extends ConsumerWidget {
  final List<Preset> presets;

  const _PresetList({required this.presets});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ListView.builder(
      itemCount: presets.length,
      itemBuilder: (context, i) {
        final preset = presets[i];
        return PresetCard(
          preset: preset,
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => TimerScreen(config: preset.config),
            ),
          ),
          onEdit: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => WorkoutBuilderScreen(
                editPresetId: preset.id,
                initialConfig: preset.config,
              ),
            ),
          ),
          onDelete: () => _confirmDelete(context, ref, preset),
        );
      },
    );
  }

  Future<void> _confirmDelete(
      BuildContext context, WidgetRef ref, Preset preset) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete preset?'),
        content: Text('Delete "${preset.name}"? This cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await ref.read(presetProvider.notifier).delete(preset.id);
    }
  }
}
