import 'dart:math';

import '../domain/movement_template.dart';
import '../domain/models/pose2d.dart';
import '../domain/models/movement_params.dart';
import '../domain/models/movement_phase.dart';

class SquatTemplate extends MovementTemplate {
  @override
  Pose2D frontPose(double t, MovementParams params) {
    final et = ease(t);
    final m = sin(et * pi);
    final d = params.depth;
    final w = params.width;
    final asymFactor = 1.0 - params.asymmetry * 0.15;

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
      rightHipAngle: d * 1.2 * m * asymFactor,
      leftKneeAngle: d * 1.5 * m,
      rightKneeAngle: d * 1.5 * m * asymFactor,
    );
  }

  @override
  Pose2D sidePose(double t, MovementParams params) {
    final et = ease(t);
    final m = sin(et * pi);
    final d = params.depth;
    final w = params.width;
    final asymFactor = 1.0 - params.asymmetry * 0.15;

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
      rightHipAngle: d * 1.2 * m * asymFactor,
      leftKneeAngle: d * 1.5 * m,
      rightKneeAngle: d * 1.5 * m * asymFactor,
    );
  }

  @override int get baseDurationMs => 3000;
  @override bool get isCyclic => true;
  @override bool get tracksTime => false;

  @override
  String narrativeKey(MovementPhase phase, MovementParams params) {
    switch (phase) {
      case MovementPhase.eccentric:
        return params.depth > 0.8 ? 'squat_eccentric_deep' : 'squat_eccentric_normal';
      case MovementPhase.hold:
        return 'squat_hold';
      case MovementPhase.concentric:
        return 'squat_concentric';
      default:
        return '';
    }
  }

  @override
  double getLeftKneeAngle(double t, MovementParams params) {
    final et = ease(t);
    return params.depth * 1.5 * sin(et * pi);
  }

  @override
  double getRightKneeAngle(double t, MovementParams params) {
    final et = ease(t);
    return params.depth * 1.5 * sin(et * pi) * (1.0 - params.asymmetry * 0.15);
  }

  @override
  double getLeftHipAngle(double t, MovementParams params) {
    final et = ease(t);
    return params.depth * 1.2 * sin(et * pi);
  }

  @override
  double getRightHipAngle(double t, MovementParams params) {
    final et = ease(t);
    return params.depth * 1.2 * sin(et * pi) * (1.0 - params.asymmetry * 0.15);
  }

  @override
  double getLeftShoulderAngle(double t, MovementParams params) {
    final et = ease(t);
    return 0.3 * sin(et * pi);
  }

  @override
  double getRightShoulderAngle(double t, MovementParams params) {
    final et = ease(t);
    return 0.3 * sin(et * pi);
  }

  @override
  double getLeftElbowAngle(double t, MovementParams params) => 0.0;
  @override
  double getRightElbowAngle(double t, MovementParams params) => 0.0;
}
