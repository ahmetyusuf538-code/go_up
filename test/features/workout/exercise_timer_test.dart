import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_up/features/workout/presentation/widgets/exercise_timer.dart';

void main() {
  group('ExerciseTimer', () {
    testWidgets('displays remaining duration', (tester) async {
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: ExerciseTimer(
            remainingSeconds: 30,
            totalSeconds: 30,
            onTogglePause: () {},
          ),
        ),
      ));
      expect(find.text('00:30'), findsOneWidget);
    });

    testWidgets('shows play icon when paused', (tester) async {
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: ExerciseTimer(
            remainingSeconds: 25,
            totalSeconds: 30,
            isPaused: true,
            onTogglePause: () {},
          ),
        ),
      ));
      expect(find.byIcon(Icons.play_arrow_rounded), findsOneWidget);
    });

    testWidgets('shows check icon when completed', (tester) async {
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: ExerciseTimer(
            remainingSeconds: 0,
            totalSeconds: 30,
            isCompleted: true,
            onTogglePause: () {},
          ),
        ),
      ));
      expect(find.byIcon(Icons.check), findsOneWidget);
    });

    testWidgets('tap invokes onTogglePause', (tester) async {
      var toggled = false;
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: ExerciseTimer(
            remainingSeconds: 30,
            totalSeconds: 30,
            onTogglePause: () => toggled = true,
          ),
        ),
      ));
      await tester.tap(find.byType(ExerciseTimer));
      await tester.pump();
      expect(toggled, isTrue);
    });

    testWidgets('does not count down on its own', (tester) async {
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: ExerciseTimer(
            remainingSeconds: 30,
            totalSeconds: 30,
            onTogglePause: () {},
          ),
        ),
      ));
      await tester.pump(const Duration(seconds: 2));
      expect(find.text('00:30'), findsOneWidget);
    });
  });
}
