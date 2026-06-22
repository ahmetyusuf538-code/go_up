import 'dart:ui';

class PoseFrame {
  final Offset head;
  final Offset leftHand;
  final Offset rightHand;
  final Offset leftFoot;
  final Offset rightFoot;
  final double torsoAngle;

  const PoseFrame({
    required this.head,
    required this.leftHand,
    required this.rightHand,
    required this.leftFoot,
    required this.rightFoot,
    required this.torsoAngle,
  });

  PoseFrame lerp(PoseFrame other, double t) {
    return PoseFrame(
      head: Offset.lerp(head, other.head, t)!,
      leftHand: Offset.lerp(leftHand, other.leftHand, t)!,
      rightHand: Offset.lerp(rightHand, other.rightHand, t)!,
      leftFoot: Offset.lerp(leftFoot, other.leftFoot, t)!,
      rightFoot: Offset.lerp(rightFoot, other.rightFoot, t)!,
      torsoAngle: torsoAngle + (other.torsoAngle - torsoAngle) * t,
    );
  }
}
