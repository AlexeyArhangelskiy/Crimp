import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:crimp/models/session_state.dart';
import 'package:crimp/models/workout_config.dart';
import 'package:crimp/providers/session_provider.dart';
import 'package:crimp/screens/timer_screen.dart';

const _config = WorkoutConfig(
  name: 'Test',
  hangDuration: 5,
  restBetweenReps: 3,
  repsPerSet: 2,
  restBetweenSets: 10,
  sets: 2,
);

Widget buildSubject(StreamController<SessionState> ctrl) {
  return ProviderScope(
    overrides: [
      sessionStreamProvider(_config).overrideWith(
        (ref, _) => ctrl.stream,
      ),
    ],
    child: MaterialApp(
      home: TimerScreen(config: _config),
    ),
  );
}

void main() {
  group('TimerScreen', () {
    testWidgets('shows HANG label and countdown in running state',
        (tester) async {
      final ctrl = StreamController<SessionState>.broadcast();
      await tester.pumpWidget(buildSubject(ctrl));

      ctrl.add(const SessionState(
        phase: Phase.hang,
        currentSet: 1,
        currentRep: 1,
        remainingSeconds: 5,
        paused: false,
      ));
      await tester.pump();

      expect(find.text('HANG'), findsOneWidget);
      expect(find.text('5'), findsOneWidget);
      expect(find.text('Pause'), findsOneWidget);
      expect(find.text('Stop'), findsOneWidget);
      await ctrl.close();
    });

    testWidgets('shows Resume instead of Pause when paused', (tester) async {
      final ctrl = StreamController<SessionState>.broadcast();
      await tester.pumpWidget(buildSubject(ctrl));

      ctrl.add(const SessionState(
        phase: Phase.hang,
        currentSet: 1,
        currentRep: 1,
        remainingSeconds: 3,
        paused: true,
      ));
      await tester.pump();

      expect(find.text('Resume'), findsOneWidget);
      expect(find.text('Pause'), findsNothing);
      await ctrl.close();
    });

    testWidgets('shows DONE state with Back to Home button', (tester) async {
      final ctrl = StreamController<SessionState>.broadcast();
      await tester.pumpWidget(buildSubject(ctrl));

      ctrl.add(const SessionState(
        phase: Phase.done,
        currentSet: 2,
        currentRep: 2,
        remainingSeconds: 0,
        paused: false,
      ));
      await tester.pump();

      expect(find.text('DONE'), findsOneWidget);
      expect(find.text('Back to Home'), findsOneWidget);
      await ctrl.close();
    });

    testWidgets('Stop button shows confirmation dialog', (tester) async {
      final ctrl = StreamController<SessionState>.broadcast();
      await tester.pumpWidget(buildSubject(ctrl));

      ctrl.add(const SessionState(
        phase: Phase.hang,
        currentSet: 1,
        currentRep: 1,
        remainingSeconds: 5,
        paused: false,
      ));
      await tester.pump();
      await tester.tap(find.text('Stop'));
      await tester.pump();

      expect(find.text('Stop session?'), findsOneWidget);
      await ctrl.close();
    });

    testWidgets('shows set and rep position indicator', (tester) async {
      final ctrl = StreamController<SessionState>.broadcast();
      await tester.pumpWidget(buildSubject(ctrl));

      ctrl.add(const SessionState(
        phase: Phase.hang,
        currentSet: 2,
        currentRep: 1,
        remainingSeconds: 5,
        paused: false,
      ));
      await tester.pump();

      expect(find.textContaining('Set 2'), findsOneWidget);
      expect(find.textContaining('Rep 1'), findsOneWidget);
      await ctrl.close();
    });
  });
}
