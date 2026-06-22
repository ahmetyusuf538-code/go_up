import 'dart:math';

import '../domain/movement_template.dart';
import '../domain/models/pose2d.dart';
import '../domain/models/movement_params.dart';
import '../domain/models/movement_phase.dart';

class PushTemplate extends MovementTemplate {
  @override
  Pose2D frontPose(double t, MovementParams params) {
    final et = ease(t);
    final m = sin(et * pi);
    final d = params.depth;

    return Pose2D(
      headY: -0.05 * d * m,
      shoulderWidth: 0.6,
      hipHeight: 0.9 - 0.05 * d * m,
      spineCurve: 0,
      leftShoulderAngle: d * 0.8 * m,
      rightShoulderAngle: d * 0.8 * m,
      leftElbowAngle: d * 1.8 * m,
      rightElbowAngle: d * 1.8 * m,
      leftHipAngle: 0.1 * d * m,
      rightHipAngle: 0.1 * d * m,
      leftKneeAngle: 0,
      rightKneeAngle: 0,
    );
  }

  @override
  Pose2D sidePose(double t, MovementParams params) {
    final et = ease(t);
    final m = sin(et * pi);
    final d = params.depth;

    return Pose2D(
      headX: -0.15 * d * m,
      headY: -0.05 * d * m,
      shoulderWidth: 0.6,
      hipHeight: 0.9 - 0.05 * d * m,
      spineCurve: 0,
      leftShoulderAngle: d * 0.8 * m,
      rightShoulderAngle: d * 0.8 * m,
      leftElbowAngle: d * 1.8 * m,
      rightElbowAngle: d * 1.8 * m,
      leftHipAngle: 0.1 * d * m,
      rightHipAngle: 0.1 * d * m,
      leftKneeAngle: 0,
      rightKneeAngle: 0,
    );
  }

  @override int get baseDurationMs => 3000;
  @override bool get isCyclic => true;
  @override bool get tracksTime => false;

  @override
  String narrativeKey(MovementPhase phase, MovementParams params) {
    switch (phase) {
      case MovementPhase.eccentric:
        return 'push_eccentric';
      case MovementPhase.hold:
        return 'push_hold';
      case MovementPhase.concentric:
        return 'push_concentric';
      default:
        return '';
    }
  }
}
