import 'dart:async';
import 'package:audio_session/audio_session.dart';
import '../models/session_state.dart';
import '../models/workout_config.dart';

class TimerService {
  WorkoutConfig? _config;
  StreamController<SessionState>? _controller;
  Timer? _ticker;
  SessionState? _current;

  Stream<SessionState>? get stream => _controller?.stream;

  void start(WorkoutConfig config) {
    stop();
    _config = config;
    _controller = StreamController<SessionState>.broadcast();

    _current = SessionState(
      phase: Phase.hang,
      currentSet: 1,
      currentRep: 1,
      remainingSeconds: config.hangDuration,
      paused: false,
    );
    _emit(_current!);
    _listenForInterruptions();
    _startTicker();
  }

  void pause() {
    if (_current == null || _current!.paused || _current!.isDone) return;
    _ticker?.cancel();
    _current = _current!.copyWith(paused: true);
    _emit(_current!);
  }

  void resume() {
    if (_current == null || !_current!.paused || _current!.isDone) return;
    _current = _current!.copyWith(paused: false);
    _emit(_current!);
    _startTicker();
  }

  void stop() {
    _ticker?.cancel();
    _ticker = null;
    _controller?.close();
    _controller = null;
    _current = null;
    _config = null;
    _interruptionSubscription?.cancel();
    _interruptionSubscription = null;
  }

  StreamSubscription? _interruptionSubscription;

  void _listenForInterruptions() {
    _interruptionSubscription?.cancel();
    _interruptionSubscription =
        AudioSession.instance.asStream().asyncExpand((session) {
      return session.interruptionEventStream;
    }).listen((event) {
      if (event.begin) pause();
    });
  }

  void _startTicker() {
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  void _tick() {
    if (_current == null || _config == null) return;
    final s = _current!;
    if (s.paused || s.isDone) return;

    if (s.remainingSeconds > 1) {
      _current = s.copyWith(remainingSeconds: s.remainingSeconds - 1);
      _emit(_current!);
      return;
    }

    // Current phase expired — advance to next.
    _current = _nextState(s, _config!);
    _emit(_current!);
    if (_current!.isDone) {
      _ticker?.cancel();
    }
  }

  static SessionState _nextState(SessionState s, WorkoutConfig c) {
    switch (s.phase) {
      case Phase.hang:
        // End of a hang — go to rest-rep, rest-set, or next hang / done.
        final isLastRep = s.currentRep == c.repsPerSet;
        final isLastSet = s.currentSet == c.sets;

        if (!isLastRep) {
          if (c.restBetweenReps > 0) {
            return s.copyWith(
              phase: Phase.restRep,
              remainingSeconds: c.restBetweenReps,
            );
          }
          // restBetweenReps == 0: skip directly to next hang.
          return s.copyWith(
            phase: Phase.hang,
            currentRep: s.currentRep + 1,
            remainingSeconds: c.hangDuration,
          );
        }

        if (!isLastSet) {
          if (c.restBetweenSets > 0) {
            return s.copyWith(
              phase: Phase.restSet,
              currentRep: 1,
              remainingSeconds: c.restBetweenSets,
            );
          }
          // restBetweenSets == 0: skip directly to next set.
          return s.copyWith(
            phase: Phase.hang,
            currentSet: s.currentSet + 1,
            currentRep: 1,
            remainingSeconds: c.hangDuration,
          );
        }

        return s.copyWith(phase: Phase.done, remainingSeconds: 0);

      case Phase.restRep:
        return s.copyWith(
          phase: Phase.hang,
          currentRep: s.currentRep + 1,
          remainingSeconds: c.hangDuration,
        );

      case Phase.restSet:
        return s.copyWith(
          phase: Phase.hang,
          currentSet: s.currentSet + 1,
          remainingSeconds: c.hangDuration,
        );

      case Phase.done:
        return s;
    }
  }

  void _emit(SessionState state) => _controller?.add(state);
}
