import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/session_state.dart';
import '../models/workout_config.dart';
import '../providers/session_provider.dart';
import '../services/audio_service.dart';
import '../services/haptics_service.dart';

class TimerScreen extends ConsumerStatefulWidget {
  final WorkoutConfig config;

  const TimerScreen({super.key, required this.config});

  @override
  ConsumerState<TimerScreen> createState() => _TimerScreenState();
}

class _TimerScreenState extends ConsumerState<TimerScreen> {
  final _audio = AudioService();
  final _haptics = HapticsService();
  Phase? _lastPhase;

  @override
  void initState() {
    super.initState();
    _audio.init();
  }

  @override
  void dispose() {
    _audio.dispose();
    super.dispose();
  }

  void _handleSideEffects(SessionState state) {
    if (state.paused) return;
    final phase = state.phase;
    if (phase == _lastPhase) return;

    if (phase == Phase.hang) {
      // Play end cue for previous hang if we're coming from hang (via zero remaining).
      if (_lastPhase == Phase.hang) _audio.playEndCue();
      _audio.playStartCue();
      _haptics.vibrate();
    } else if (phase != Phase.done) {
      if (_lastPhase == Phase.hang) _audio.playEndCue();
      _haptics.vibrate();
    } else {
      // Done — fire end cue for last hang.
      if (_lastPhase == Phase.hang) _audio.playEndCue();
      _haptics.vibrate();
    }
    _lastPhase = phase;
  }

  Future<bool> _confirmStop() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Stop session?'),
        content:
            const Text('Your progress will be lost. Stop anyway?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Stop'),
          ),
        ],
      ),
    );
    return confirmed ?? false;
  }

  String _phaseLabel(Phase phase) => switch (phase) {
        Phase.hang => 'HANG',
        Phase.restRep || Phase.restSet => 'REST',
        Phase.done => 'DONE',
      };

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(sessionStreamProvider(widget.config));
    final service = ref.read(timerServiceProvider);

    return PopScope(
      canPop: false,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Session'),
          automaticallyImplyLeading: false,
        ),
        body: session.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('Error: $e')),
          data: (state) {
            _handleSideEffects(state);
            if (state.isDone) return _DoneView(onHome: () => Navigator.pop(context));

            return Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  _phaseLabel(state.phase),
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 8),
                Text(
                  'Set ${state.currentSet} / ${widget.config.sets}  ·  '
                  'Rep ${state.currentRep} / ${widget.config.repsPerSet}',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 24),
                Text(
                  '${state.remainingSeconds}',
                  // ≥ 72 pt equivalent countdown.
                  style: const TextStyle(fontSize: 96, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 40),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    ElevatedButton(
                      onPressed: state.paused ? service.resume : service.pause,
                      child: Text(state.paused ? 'Resume' : 'Pause'),
                    ),
                    const SizedBox(width: 16),
                    OutlinedButton(
                      onPressed: () async {
                        if (await _confirmStop() && mounted) {
                          service.stop();
                          Navigator.pop(context);
                        }
                      },
                      child: const Text('Stop'),
                    ),
                  ],
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _DoneView extends StatelessWidget {
  final VoidCallback onHome;

  const _DoneView({required this.onHome});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('DONE', style: Theme.of(context).textTheme.displayMedium),
          const SizedBox(height: 8),
          const Text('Great work! Session complete.'),
          const SizedBox(height: 32),
          ElevatedButton(onPressed: onHome, child: const Text('Back to Home')),
        ],
      ),
    );
  }
}
