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

    // 5s -> 25
    await tester.pump(const Duration(seconds: 5));

    // Pause
    await tester.tap(find.byType(ExerciseTimer));
    await tester.pump();
    expect(find.byIcon(Icons.play_arrow_rounded), findsOneWidget);

    // 5s while paused — frozen
    await tester.pump(const Duration(seconds: 5));
    expect(find.byIcon(Icons.play_arrow_rounded), findsOneWidget);

    // Resume
    await tester.tap(find.byType(ExerciseTimer));
    await tester.pump();
    expect(find.byIcon(Icons.play_arrow_rounded), findsNothing);

    // 2s more: continued from 25 -> 23
    await tester.pump(const Duration(seconds: 2));
    expect(find.text('00:23'), findsOneWidget);
  });

  testWidgets('background pause auto-resumes on foreground return', (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(body: ExerciseTimer(durationSeconds: 30, onCompleted: () {})),
    ));

    // 3s -> 27
    await tester.pump(const Duration(seconds: 3));

    // Background: lifecycle triggers pause(background:true)
    final state = tester.state(find.byType(ExerciseTimer));
    (state as dynamic).didChangeAppLifecycleState(AppLifecycleState.paused);
    await tester.pump();
    expect(find.byIcon(Icons.play_arrow_rounded), findsOneWidget);

    // 5s in background — frozen
    await tester.pump(const Duration(seconds: 5));
    expect(find.byIcon(Icons.play_arrow_rounded), findsOneWidget);

    // Foreground: auto-resume because _pausedByBackground==true
    (state as dynamic).didChangeAppLifecycleState(AppLifecycleState.resumed);
    await tester.pump();
    expect(find.byIcon(Icons.play_arrow_rounded), findsNothing);

    // 2s more: continued from 27 -> 25
    await tester.pump(const Duration(seconds: 2));
    expect(find.text('00:25'), findsOneWidget);
  });

  testWidgets('manual pause + background return does NOT auto-resume', (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(body: ExerciseTimer(durationSeconds: 30, onCompleted: () {})),
    ));

    // 3s -> 27
    await tester.pump(const Duration(seconds: 3));

    // User manually pauses (_pausedByBackground = false)
    await tester.tap(find.byType(ExerciseTimer));
    await tester.pump();
    expect(find.byIcon(Icons.play_arrow_rounded), findsOneWidget);

    // Background while already paused — _pauseTimer guard returns early, flag stays false
    final state = tester.state(find.byType(ExerciseTimer));
    (state as dynamic).didChangeAppLifecycleState(AppLifecycleState.paused);
    await tester.pump();

    // Foreground: flag is false — no auto-resume, stays paused
    (state as dynamic).didChangeAppLifecycleState(AppLifecycleState.resumed);
    await tester.pump();
    expect(find.byIcon(Icons.play_arrow_rounded), findsOneWidget);

    // 3s pass, timer still frozen
    await tester.pump(const Duration(seconds: 3));
    expect(find.byIcon(Icons.play_arrow_rounded), findsOneWidget);

    // User resumes manually
    await tester.tap(find.byType(ExerciseTimer));
    await tester.pump();
    expect(find.byIcon(Icons.play_arrow_rounded), findsNothing);

    // 2s more: continued from 27 -> 25
    await tester.pump(const Duration(seconds: 2));
    expect(find.text('00:25'), findsOneWidget);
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
