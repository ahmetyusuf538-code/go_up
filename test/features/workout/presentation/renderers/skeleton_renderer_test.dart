import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_up/features/workout/presentation/renderers/exercise_renderer.dart';
import 'package:go_up/features/workout/presentation/models/exercise_visualization_config.dart';
import 'package:go_up/features/workout/presentation/renderers/skeleton_renderer.dart';
import 'package:go_up/features/workout/presentation/widgets/skeleton_preview.dart';

void main() {
  group('RendererType', () {
    test('webp and skeleton are distinct', () {
      expect(RendererType.webp, isNot(RendererType.skeleton));
    });
  });

  group('SkeletonAnimationData', () {
    test('stores exerciseId and exerciseName', () {
      const data = SkeletonAnimationData(
        exerciseId: 'ex_legs_001',
        exerciseName: 'Squat',
      );
      expect(data.exerciseId, 'ex_legs_001');
      expect(data.exerciseName, 'Squat');
    });
  });

  group('SkeletonRenderer', () {
    testWidgets('renders with exerciseId', (tester) async {
      const renderer = SkeletonRenderer(
        exerciseId: 'ex_legs_001',
        exerciseName: 'Squat',
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => renderer.build(context),
            ),
          ),
        ),
      );

      await tester.pump();
      expect(find.byType(SkeletonPreview), findsOneWidget);
    });
  });
}
