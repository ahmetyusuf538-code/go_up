import 'models/pose2d.dart';
import 'models/movement_params.dart';
import 'models/movement_phase.dart';
import 'easing.dart';

abstract class MovementTemplate {
  Pose2D frontPose(double t, MovementParams params);
  Pose2D sidePose(double t, MovementParams params);

  MovementPhase phase(double t) {
    if (t < 0.125) return MovementPhase.start;
    if (t < 0.375) return MovementPhase.eccentric;
    if (t < 0.625) return MovementPhase.hold;
    if (t < 0.875) return MovementPhase.concentric;
    return MovementPhase.end;
  }

  Map<String, double> constraints() => const {};

  double ease(double t) => cubicEaseInOut(t);

  String narrativeKey(MovementPhase phase, MovementParams params) => '';

  int get baseDurationMs => 3000;

  bool get isCyclic => true;

  bool get tracksTime => false;
}
