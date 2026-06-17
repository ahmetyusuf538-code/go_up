import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_up/features/workout/presentation/widgets/exercise_timer.dart';

void main() {
  testWidgets('displays initial duration', (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(body: ExerciseTimer(durationSeconds: 30, onCompleted: () {})),
    ));
    expect(find.text('00:30'), findsOneWidget);
  });

  testWidgets('counts down after pump', (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(body: ExerciseTimer(durationSeconds: 30, onCompleted: () {})),
    ));
    await tester.pump(const Duration(seconds: 2));
    final found = find.textContaining('00:2');
    expect(found, findsOneWidget);
  });

  testWidgets('tap pauses and shows play icon', (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(body: ExerciseTimer(durationSeconds: 30, onCompleted: () {})),
    ));
    await tester.tap(find.byType(ExerciseTimer));
    await tester.pump();
    expect(find.byIcon(Icons.play_arrow_rounded), findsOneWidget);
  });

  testWidgets('pause freezes time, resume continues from freeze point', (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(body: ExerciseTimer(durationSeconds: 30, onCompleted: () {})),
    ));

    // Let 5 seconds pass
    await tester.pump(const Duration(seconds: 5));
    expect(find.textContaining('00:2'), findsOneWidget); // 00:25

    // Pause
    await tester.tap(find.byType(ExerciseTimer));
    await tester.pump();
    expect(find.byIcon(Icons.play_arrow_rounded), findsOneWidget);
    final pausedText = (tester.widget(find.textContaining('00:2')) as Text).data;
    await tester.pump(const Duration(seconds: 5));

    // After 5 more seconds of pump, timer text should NOT change (it's paused)
    expect(find.text(pausedText), findsOneWidget);

    // Resume
    await tester.tap(find.byType(ExerciseTimer));
    await tester.pump();

    // Now let 2 seconds pass and verify countdown continued
    await tester.pump(const Duration(seconds: 2));
    // Should have continued from ~25, now ~23 ago
    expect(find.textContaining('00:2'), findsOneWidget);
    expect(find.byIcon(Icons.play_arrow_rounded), findsNothing);
  });

  testWidgets('completes and fires callback', (tester) async {
    var completed = false;
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(body: ExerciseTimer(durationSeconds: 1, onCompleted: () => completed = true)),
    ));
    await tester.pump(const Duration(seconds: 2));
    expect(completed, true);
    expect(find.byIcon(Icons.check), findsOneWidget);
  });
}
