import 'dart:math';

import '../domain/movement_template.dart';
import '../domain/easing.dart';
import '../domain/models/pose2d.dart';
import '../domain/models/movement_params.dart';
import '../domain/models/movement_phase.dart';

class MobilityTemplate extends MovementTemplate {
  @override
  double ease(double t) => linear(t);

  @override
  Pose2D frontPose(double t, MovementParams params) {
    final et = ease(t);
    final d = params.depth * params.width;
    final a = params.asymmetry;

    return Pose2D(
      shoulderWidth: 0.5,
      hipHeight: 0.95,
      spineCurve: sin(et * pi) * d * 0.15 * a,
      leftShoulderAngle: sin(et * 2 * pi) * d * 1.2,
      rightShoulderAngle: sin(et * 2 * pi + a * pi) * d * 1.2,
      leftElbowAngle: 0.1,
      rightElbowAngle: 0.1,
      leftHipAngle: 0,
      rightHipAngle: 0,
      leftKneeAngle: 0,
      rightKneeAngle: 0,
    );
  }

  @override
  Pose2D sidePose(double t, MovementParams params) {
    final et = ease(t);
    final d = params.depth * params.width;
    final a = params.asymmetry;

    return Pose2D(
      headX: sin(et * 2 * pi) * d * 0.1,
      shoulderWidth: 0.5,
      hipHeight: 0.95,
      spineCurve: sin(et * pi) * d * 0.15 * a,
      leftShoulderAngle: sin(et * 2 * pi) * d * 1.2,
      rightShoulderAngle: sin(et * 2 * pi + a * pi) * d * 1.2,
      leftElbowAngle: 0.1,
      rightElbowAngle: 0.1,
      leftHipAngle: 0,
      rightHipAngle: 0,
      leftKneeAngle: 0,
      rightKneeAngle: 0,
    );
  }

  @override int get baseDurationMs => 4000;
  @override bool get isCyclic => true;
  @override bool get tracksTime => false;

  @override
  String narrativeKey(MovementPhase phase, MovementParams params) {
    switch (phase) {
      case MovementPhase.eccentric:
        return 'mobility_eccentric';
      case MovementPhase.concentric:
        return 'mobility_concentric';
      default:
        return '';
    }
  }
}
