import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:go_up/features/movement_engine/domain/models/pose2d.dart';
import 'package:go_up/features/movement_engine/presentation/painters/skeleton_painter.dart';
import 'package:go_up/features/movement_engine/presentation/widgets/pose_viewer.dart';

void main() {
  group('SkeletonPainter', () {
    test('shouldRepaint returns false for same pose and view', () {
      final pose = const Pose2D();
      final p1 = SkeletonPainter(pose: pose, view: SkeletonView.front);
      final p2 = SkeletonPainter(pose: pose, view: SkeletonView.front);
      expect(p1.shouldRepaint(p2), false);
    });

    test('shouldRepaint returns true for different pose', () {
      final p1 = SkeletonPainter(
        pose: const Pose2D(),
        view: SkeletonView.front,
      );
      final p2 = SkeletonPainter(
        pose: const Pose2D(leftKneeAngle: 0.5),
        view: SkeletonView.front,
      );
      expect(p1.shouldRepaint(p2), true);
    });

    test('shouldRepaint returns true for different view', () {
      final pose = const Pose2D();
      final p1 = SkeletonPainter(pose: pose, view: SkeletonView.front);
      final p2 = SkeletonPainter(pose: pose, view: SkeletonView.side);
      expect(p1.shouldRepaint(p2), true);
    });

    testWidgets('front view paints without error', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 300,
              height: 500,
              child: CustomPaint(
                painter: SkeletonPainter(
                  pose: const Pose2D(),
                  view: SkeletonView.front,
                ),
              ),
            ),
          ),
        ),
      );
    });

    testWidgets('side view paints without error', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 300,
              height: 500,
              child: CustomPaint(
                painter: SkeletonPainter(
                  pose: const Pose2D(),
                  view: SkeletonView.side,
                ),
              ),
            ),
          ),
        ),
      );
    });

    testWidgets('squat pose paints without error', (tester) async {
      const squatPose = Pose2D(
        leftHipAngle: 1.0,
        rightHipAngle: 1.0,
        leftKneeAngle: 1.5,
        rightKneeAngle: 1.5,
        spineCurve: 0.15,
        hipHeight: 0.8,
      );
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 300,
              height: 500,
              child: CustomPaint(
                painter: SkeletonPainter(
                  pose: squatPose,
                  view: SkeletonView.side,
                ),
              ),
            ),
          ),
        ),
      );
    });

    testWidgets('PoseViewer renders dual viewport', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 600,
              height: 500,
              child: PoseViewer(
                frontPose: Pose2D(),
                sidePose: Pose2D(),
              ),
            ),
          ),
        ),
      );
    });
  });
}
