import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:crimp/main.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('full session: builder → timer → DONE', (tester) async {
    app.main();
    await tester.pumpAndSettle();

    // Navigate to builder.
    await tester.tap(find.text('Create your first workout'));
    await tester.pumpAndSettle();

    // Fill in a short session (2s hang, 1s rest, 2 reps, 0 rest-set, 1 set).
    await tester.enterText(find.byKey(const Key('field_name')), 'Integration');
    await tester.enterText(find.byKey(const Key('field_hangDuration')), '2');
    await tester.enterText(find.byKey(const Key('field_restBetweenReps')), '1');
    await tester.enterText(find.byKey(const Key('field_repsPerSet')), '2');
    await tester.enterText(find.byKey(const Key('field_restBetweenSets')), '0');
    await tester.enterText(find.byKey(const Key('field_sets')), '1');
    await tester.pump();

    // Start session.
    await tester.tap(find.text('Start'));
    await tester.pumpAndSettle();

    // Timer screen is shown with HANG phase.
    expect(find.text('HANG'), findsOneWidget);

    // Wait for the full session: 2+1+2 = 5 seconds.
    await tester.pump(const Duration(seconds: 6));
    await tester.pumpAndSettle();

    // DONE screen is shown.
    expect(find.text('DONE'), findsOneWidget);
    expect(find.text('Back to Home'), findsOneWidget);
  });
}
