import 'dart:math';

import '../domain/movement_template.dart';
import '../domain/models/pose2d.dart';
import '../domain/models/movement_params.dart';
import '../domain/models/movement_phase.dart';

class LungeTemplate extends MovementTemplate {
  @override
  Pose2D frontPose(double t, MovementParams params) {
    final et = ease(t);
    final m = sin(et * pi);
    final d = params.depth;
    final w = params.width;
    final a = params.asymmetry;
    final leftMult = 1 + a * 0.3;
    final rightMult = 1 - a * 0.3;

    return Pose2D(
      shoulderWidth: 0.5 + 0.1 * w,
      hipHeight: 1.0 - 0.2 * d * w * m,
      spineCurve: 0.05,
      leftHipAngle: d * 1.0 * m * leftMult,
      leftKneeAngle: d * 1.5 * m * leftMult,
      rightHipAngle: -0.5 * d * m * rightMult,
      rightKneeAngle: 0.3 * d * m * rightMult,
    );
  }

  @override
  Pose2D sidePose(double t, MovementParams params) {
    final et = ease(t);
    final m = sin(et * pi);
    final d = params.depth;
    final w = params.width;
    final a = params.asymmetry;
    final leftMult = 1 + a * 0.3;
    final rightMult = 1 - a * 0.3;

    return Pose2D(
      shoulderWidth: 0.5 + 0.1 * w,
      hipHeight: 1.0 - 0.2 * d * w * m,
      spineCurve: 0.1,
      leftHipAngle: d * 1.0 * m * leftMult,
      leftKneeAngle: d * 1.5 * m * leftMult,
      rightHipAngle: -0.5 * d * m * rightMult,
      rightKneeAngle: 0.3 * d * m * rightMult,
    );
  }

  @override int get baseDurationMs => 3500;
  @override bool get isCyclic => true;
  @override bool get tracksTime => false;

  @override
  String narrativeKey(MovementPhase phase, MovementParams params) {
    switch (phase) {
      case MovementPhase.eccentric:
        return 'lunge_eccentric';
      case MovementPhase.hold:
        return 'lunge_hold';
      case MovementPhase.concentric:
        return 'lunge_concentric';
      default:
        return '';
    }
  }
}
