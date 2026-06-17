import 'dart:math';

import '../domain/movement_template.dart';
import '../domain/easing.dart';
import '../domain/models/pose2d.dart';
import '../domain/models/movement_params.dart';
import '../domain/models/movement_phase.dart';

class JumpTemplate extends MovementTemplate {
  @override
  double ease(double t) => cubicEaseOut(t);

  @override
  Pose2D frontPose(double t, MovementParams params) {
    final et = ease(t);
    final i = params.intensity;
    final jumpCurve = i * sin(et * pi) * (1 - et);
    final landingCurve = i * 0.5 * sin(et * pi) * et;
    final angle = jumpCurve + landingCurve;

    return Pose2D(
      hipHeight: 1.0 - angle * 0.25,
      spineCurve: angle * 0.1,
      leftShoulderAngle: angle * 0.2,
      rightShoulderAngle: angle * 0.2,
      leftElbowAngle: angle * 0.3,
      rightElbowAngle: angle * 0.3,
      leftHipAngle: angle,
      rightHipAngle: angle,
      leftKneeAngle: angle * 1.5,
      rightKneeAngle: angle * 1.5,
    );
  }

  @override
  Pose2D sidePose(double t, MovementParams params) {
    final et = ease(t);
    final i = params.intensity;
    final jumpCurve = i * sin(et * pi) * (1 - et);
    final landingCurve = i * 0.5 * sin(et * pi) * et;
    final angle = jumpCurve + landingCurve;

    return Pose2D(
      hipHeight: 1.0 - angle * 0.25,
      spineCurve: angle * 0.1,
      leftShoulderAngle: angle * 0.2,
      rightShoulderAngle: angle * 0.2,
      leftElbowAngle: angle * 0.3,
      rightElbowAngle: angle * 0.3,
      leftHipAngle: angle,
      rightHipAngle: angle,
      leftKneeAngle: angle * 1.5,
      rightKneeAngle: angle * 1.5,
    );
  }

  @override int get baseDurationMs => 2000;
  @override bool get isCyclic => false;
  @override bool get tracksTime => false;

  @override
  String narrativeKey(MovementPhase phase, MovementParams params) {
    switch (phase) {
      case MovementPhase.eccentric:
        return 'jump_eccentric';
      case MovementPhase.concentric:
        return 'jump_concentric';
      case MovementPhase.end:
        return 'jump_end';
      default:
        return '';
    }
  }
}
