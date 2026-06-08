enum Phase { hang, restRep, restSet, done }

class SessionState {
  final Phase phase;
  final int currentSet;
  final int currentRep;
  final int remainingSeconds;
  final bool paused;

  const SessionState({
    required this.phase,
    required this.currentSet,
    required this.currentRep,
    required this.remainingSeconds,
    required this.paused,
  });

  bool get isDone => phase == Phase.done;

  SessionState copyWith({
    Phase? phase,
    int? currentSet,
    int? currentRep,
    int? remainingSeconds,
    bool? paused,
  }) =>
      SessionState(
        phase: phase ?? this.phase,
        currentSet: currentSet ?? this.currentSet,
        currentRep: currentRep ?? this.currentRep,
        remainingSeconds: remainingSeconds ?? this.remainingSeconds,
        paused: paused ?? this.paused,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SessionState &&
          phase == other.phase &&
          currentSet == other.currentSet &&
          currentRep == other.currentRep &&
          remainingSeconds == other.remainingSeconds &&
          paused == other.paused;

  @override
  int get hashCode =>
      Object.hash(phase, currentSet, currentRep, remainingSeconds, paused);

  @override
  String toString() =>
      'SessionState(phase: $phase, set: $currentSet, rep: $currentRep, '
      'remaining: $remainingSeconds, paused: $paused)';
}
