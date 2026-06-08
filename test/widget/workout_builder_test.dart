import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:crimp/screens/workout_builder_screen.dart';

Widget buildSubject() => const ProviderScope(
      child: MaterialApp(home: WorkoutBuilderScreen()),
    );

void main() {
  group('WorkoutBuilderScreen', () {
    testWidgets('Start button disabled when fields are blank', (tester) async {
      await tester.pumpWidget(buildSubject());
      final btn = tester.widget<ElevatedButton>(
        find.widgetWithText(ElevatedButton, 'Start'),
      );
      expect(btn.onPressed, isNull);
    });

    testWidgets('Start button enabled when all fields valid', (tester) async {
      await tester.pumpWidget(buildSubject());
      await _fillValidForm(tester);
      await tester.pump();
      final btn = tester.widget<ElevatedButton>(
        find.widgetWithText(ElevatedButton, 'Start'),
      );
      expect(btn.onPressed, isNotNull);
    });

    testWidgets('shows live duration summary when all fields valid',
        (tester) async {
      await tester.pumpWidget(buildSubject());
      await _fillValidForm(tester);
      await tester.pump();
      expect(find.textContaining('Total:'), findsOneWidget);
    });

    testWidgets('shows inline error for out-of-range hang duration',
        (tester) async {
      await tester.pumpWidget(buildSubject());
      await tester.enterText(find.byKey(const Key('field_hangDuration')), '99');
      await tester.pump();
      expect(find.textContaining('1–60'), findsOneWidget);
    });

    testWidgets('Save as Preset button visible when config is valid',
        (tester) async {
      await tester.pumpWidget(buildSubject());
      await _fillValidForm(tester);
      await tester.pump();
      expect(find.text('Save as Preset'), findsOneWidget);
    });
  });
}

Future<void> _fillValidForm(WidgetTester tester) async {
  await tester.enterText(find.byKey(const Key('field_name')), 'Test');
  await tester.enterText(find.byKey(const Key('field_hangDuration')), '7');
  await tester.enterText(find.byKey(const Key('field_restBetweenReps')), '3');
  await tester.enterText(find.byKey(const Key('field_repsPerSet')), '6');
  await tester.enterText(find.byKey(const Key('field_restBetweenSets')), '180');
  await tester.enterText(find.byKey(const Key('field_sets')), '5');
}
