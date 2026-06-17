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

  testWidgets('tap again resumes', (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(body: ExerciseTimer(durationSeconds: 30, onCompleted: () {})),
    ));
    await tester.tap(find.byType(ExerciseTimer));
    await tester.pump();
    await tester.tap(find.byType(ExerciseTimer));
    await tester.pump();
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
