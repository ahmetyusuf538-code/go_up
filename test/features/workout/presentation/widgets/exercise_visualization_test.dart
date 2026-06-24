import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_up/features/workout/presentation/models/exercise_visualization_layout.dart';
import 'package:go_up/features/workout/presentation/widgets/exercise_visualization.dart';

void main() {
  group('ExerciseVisualization', () {
    testWidgets('renders for known exercise', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: ExerciseVisualization(
              exerciseId: 'ex_legs_001',
              exerciseName: 'Squat',
            ),
          ),
        ),
      );

      await tester.pump();
      expect(find.byType(ExerciseVisualization), findsOneWidget);
    });

    testWidgets('renders for unknown exercise without crash', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: ExerciseVisualization(
              exerciseId: 'ex_nonexistent',
              exerciseName: 'Unknown',
            ),
          ),
        ),
      );

      await tester.pump();
      expect(find.byType(ExerciseVisualization), findsOneWidget);
    });
  });
}
