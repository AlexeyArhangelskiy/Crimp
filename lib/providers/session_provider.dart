import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/session_state.dart';
import '../models/workout_config.dart';
import '../services/timer_service.dart';

final timerServiceProvider = Provider<TimerService>((_) => TimerService());

final sessionStreamProvider =
    StreamProvider.family<SessionState, WorkoutConfig>((ref, config) {
  final service = ref.watch(timerServiceProvider);
  service.start(config);
  ref.onDispose(service.stop);
  return service.stream!;
});
