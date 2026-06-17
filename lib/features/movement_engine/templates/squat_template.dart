import 'dart:math';

import '../domain/movement_template.dart';
import '../domain/models/pose2d.dart';
import '../domain/models/movement_params.dart';

class SquatTemplate extends MovementTemplate {
  @override
  Pose2D frontPose(double t, MovementParams params) {
    final et = ease(t);
    final m = sin(et * pi);
    final d = params.depth;
    final w = params.width;

    return Pose2D(
      headY: 0.1 * m,
      shoulderWidth: 0.5 + 0.1 * w,
      hipHeight: 1.0 - 0.25 * d * m,
      spineCurve: 0.15 * m,
      leftShoulderAngle: 0.3 * m,
      rightShoulderAngle: 0.3 * m,
      leftElbowAngle: 0,
      rightElbowAngle: 0,
      leftHipAngle: d * 1.2 * m,
      rightHipAngle: d * 1.2 * m,
      leftKneeAngle: d * 1.5 * m,
      rightKneeAngle: d * 1.5 * m,
    );
  }

  @override
  Pose2D sidePose(double t, MovementParams params) {
    final et = ease(t);
    final m = sin(et * pi);
    final d = params.depth;
    final w = params.width;

    return Pose2D(
      headX: -0.1 * m,
      headY: 0.1 * m,
      shoulderWidth: 0.5 + 0.1 * w,
      hipHeight: 1.0 - 0.25 * d * m,
      spineCurve: 0.3 * m,
      leftShoulderAngle: 0.3 * m,
      rightShoulderAngle: 0.3 * m,
      leftElbowAngle: 0,
      rightElbowAngle: 0,
      leftHipAngle: d * 1.2 * m,
      rightHipAngle: d * 1.2 * m,
      leftKneeAngle: d * 1.5 * m,
      rightKneeAngle: d * 1.5 * m,
    );
  }
}
