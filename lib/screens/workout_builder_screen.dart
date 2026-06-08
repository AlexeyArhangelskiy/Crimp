import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/workout_config.dart';
import '../providers/preset_provider.dart';
import '../widgets/duration_summary.dart';
import '../widgets/field_input.dart';
import '../widgets/preset_name_dialog.dart';
import 'timer_screen.dart';

class WorkoutBuilderScreen extends ConsumerStatefulWidget {
  /// When non-null the builder is in edit-preset mode.
  final String? editPresetId;
  final WorkoutConfig? initialConfig;

  const WorkoutBuilderScreen({
    super.key,
    this.editPresetId,
    this.initialConfig,
  });

  @override
  ConsumerState<WorkoutBuilderScreen> createState() =>
      _WorkoutBuilderScreenState();
}

class _WorkoutBuilderScreenState extends ConsumerState<WorkoutBuilderScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _hang;
  late final TextEditingController _restRep;
  late final TextEditingController _reps;
  late final TextEditingController _restSet;
  late final TextEditingController _sets;

  @override
  void initState() {
    super.initState();
    final c = widget.initialConfig;
    _name = TextEditingController(text: c?.name ?? '');
    _hang = TextEditingController(text: c != null ? '${c.hangDuration}' : '');
    _restRep =
        TextEditingController(text: c != null ? '${c.restBetweenReps}' : '');
    _reps = TextEditingController(text: c != null ? '${c.repsPerSet}' : '');
    _restSet =
        TextEditingController(text: c != null ? '${c.restBetweenSets}' : '');
    _sets = TextEditingController(text: c != null ? '${c.sets}' : '');
    for (final ctrl in _controllers) {
      ctrl.addListener(() => setState(() {}));
    }
  }

  List<TextEditingController> get _controllers =>
      [_name, _hang, _restRep, _reps, _restSet, _sets];

  WorkoutConfig? get _currentConfig {
    final n = _name.text.trim();
    final hang = int.tryParse(_hang.text);
    final rr = int.tryParse(_restRep.text);
    final reps = int.tryParse(_reps.text);
    final rs = int.tryParse(_restSet.text);
    final sets = int.tryParse(_sets.text);
    if (hang == null || rr == null || reps == null || rs == null || sets == null) {
      return null;
    }
    final cfg = WorkoutConfig(
      name: n,
      hangDuration: hang,
      restBetweenReps: rr,
      repsPerSet: reps,
      restBetweenSets: rs,
      sets: sets,
    );
    return cfg.isValid ? cfg : null;
  }

  void _start() {
    final cfg = _currentConfig;
    if (cfg == null) return;
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => TimerScreen(config: cfg)),
    );
  }

  Future<void> _saveAsPreset() async {
    final cfg = _currentConfig;
    if (cfg == null) return;
    final presets = ref.read(presetProvider.notifier);
    final name = await showDialog<String>(
      context: context,
      builder: (_) => PresetNameDialog(initialName: cfg.name),
    );
    if (name == null || !mounted) return;
    try {
      if (widget.editPresetId != null) {
        await presets.update(widget.editPresetId!, name: name, config: cfg);
      } else {
        await presets.save(name, cfg);
      }
      if (mounted) Navigator.popUntil(context, (r) => r.isFirst);
    } on DuplicateNameException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.toString())));
      }
    }
  }

  @override
  void dispose() {
    for (final c in _controllers) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isValid = _currentConfig != null;
    return Scaffold(
      appBar: AppBar(title: const Text('Workout Builder')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              key: const Key('field_name'),
              controller: _name,
              decoration: const InputDecoration(
                labelText: 'Exercise name',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 8),
            FieldInput(
              key: const Key('field_hangDuration'),
              label: 'Hang duration',
              unit: 'sec',
              min: WorkoutConfig.hangDurationMin,
              max: WorkoutConfig.hangDurationMax,
              controller: _hang,
              onChanged: (_) => setState(() {}),
            ),
            FieldInput(
              key: const Key('field_restBetweenReps'),
              label: 'Rest between reps',
              unit: 'sec',
              min: WorkoutConfig.restBetweenRepsMin,
              max: WorkoutConfig.restBetweenRepsMax,
              controller: _restRep,
              onChanged: (_) => setState(() {}),
            ),
            FieldInput(
              key: const Key('field_repsPerSet'),
              label: 'Reps per set',
              unit: 'reps',
              min: WorkoutConfig.repsPerSetMin,
              max: WorkoutConfig.repsPerSetMax,
              controller: _reps,
              onChanged: (_) => setState(() {}),
            ),
            FieldInput(
              key: const Key('field_restBetweenSets'),
              label: 'Rest between sets',
              unit: 'sec',
              min: WorkoutConfig.restBetweenSetsMin,
              max: WorkoutConfig.restBetweenSetsMax,
              controller: _restSet,
              onChanged: (_) => setState(() {}),
            ),
            FieldInput(
              key: const Key('field_sets'),
              label: 'Sets',
              unit: 'sets',
              min: WorkoutConfig.setsMin,
              max: WorkoutConfig.setsMax,
              controller: _sets,
              onChanged: (_) => setState(() {}),
            ),
            DurationSummary(
              totalSeconds: isValid ? _currentConfig!.totalDurationSeconds : null,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: isValid ? _start : null,
              style: ElevatedButton.styleFrom(minimumSize: const Size.fromHeight(52)),
              child: const Text('Start'),
            ),
            const SizedBox(height: 8),
            OutlinedButton(
              onPressed: isValid ? _saveAsPreset : null,
              style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
              child: const Text('Save as Preset'),
            ),
          ],
        ),
      ),
    );
  }
}
