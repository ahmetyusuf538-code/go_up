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

    // Let 5 seconds pass — timer shows ~00:25
    await tester.pump(const Duration(seconds: 5));

    // Pause — text disappears, play icon appears
    await tester.tap(find.byType(ExerciseTimer));
    await tester.pump();
    expect(find.byIcon(Icons.play_arrow_rounded), findsOneWidget);

    // Pump 5 more seconds while paused — icon still visible (timer frozen)
    await tester.pump(const Duration(seconds: 5));
    expect(find.byIcon(Icons.play_arrow_rounded), findsOneWidget);

    // Resume
    await tester.tap(find.byType(ExerciseTimer));
    await tester.pump();
    expect(find.byIcon(Icons.play_arrow_rounded), findsNothing);

    // Pump 2 more seconds — countdown continues from ~25, now ~23
    await tester.pump(const Duration(seconds: 2));
    // Text should contain "00:2" (00:23 range, NOT 00:28 which would mean it restarted)
    final found = find.textContaining('00:2');
    expect(found, findsOneWidget);
    // Verify it's NOT 00:28 (which would mean timer reset instead of continuing)
    expect(find.text('00:28'), findsNothing);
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
