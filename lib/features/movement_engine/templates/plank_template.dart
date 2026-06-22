import '../domain/movement_template.dart';
import '../domain/easing.dart';
import '../domain/models/pose2d.dart';
import '../domain/models/movement_params.dart';
import '../domain/models/movement_phase.dart';

class PlankTemplate extends MovementTemplate {
  @override
  double ease(double t) => sinusoidal(t);

  @override
  Pose2D frontPose(double t, MovementParams params) {
    final et = ease(t);
    final o = et * params.intensity * 0.02;

    return Pose2D(
      headY: -0.05 + o * 0.5,
      shoulderWidth: 0.65,
      hipHeight: 0.95,
      spineCurve: 0,
      leftShoulderAngle: 0.05 + o,
      rightShoulderAngle: 0.05 + o,
      leftElbowAngle: 0.1 + o * 2,
      rightElbowAngle: 0.1 + o * 2,
      leftHipAngle: 0.05 + o,
      rightHipAngle: 0.05 + o,
      leftKneeAngle: 0,
      rightKneeAngle: 0,
    );
  }

  @override
  Pose2D sidePose(double t, MovementParams params) {
    final et = ease(t);
    final o = et * params.intensity * 0.02;

    return Pose2D(
      headX: 0.02 + o * 0.3,
      headY: -0.05 + o * 0.5,
      shoulderWidth: 0.65,
      hipHeight: 0.95,
      spineCurve: 0,
      leftShoulderAngle: 0.05 + o,
      rightShoulderAngle: 0.05 + o,
      leftElbowAngle: 0.1 + o * 2,
      rightElbowAngle: 0.1 + o * 2,
      leftHipAngle: 0.05 + o,
      rightHipAngle: 0.05 + o,
      leftKneeAngle: 0,
      rightKneeAngle: 0,
    );
  }

  @override
  Map<String, double> constraints() => const {
    'spineCurve': 0.05,
  };

  @override int get baseDurationMs => 30000;
  @override bool get isCyclic => false;
  @override bool get tracksTime => true;

  @override
  String narrativeKey(MovementPhase phase, MovementParams params) {
    if (phase == MovementPhase.hold) return 'plank_hold';
    return '';
  }
}
