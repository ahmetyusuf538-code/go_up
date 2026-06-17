import 'package:flutter/material.dart';
import 'pose_frame.dart';

class SilhouettePainter extends CustomPainter {
  final PoseFrame pose;
  final double progress;
  final Color color;

  SilhouettePainter({
    required this.pose,
    this.progress = 0.5,
    this.color = Colors.white,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final head = Offset(pose.head.dx * size.width, pose.head.dy * size.height);
    final leftHand = Offset(pose.leftHand.dx * size.width, pose.leftHand.dy * size.height);
    final rightHand = Offset(pose.rightHand.dx * size.width, pose.rightHand.dy * size.height);
    final leftFoot = Offset(pose.leftFoot.dx * size.width, pose.leftFoot.dy * size.height);
    final rightFoot = Offset(pose.rightFoot.dx * size.width, pose.rightFoot.dy * size.height);

    final shoulderCenter = Offset(head.dx, head.dy + size.height * 0.06);
    final hipCenter = Offset(head.dx, (leftFoot.dy + rightFoot.dy) / 2 - size.height * 0.12);

    final strokePaint = Paint()
      ..color = color
      ..strokeWidth = 3.5
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final thickPaint = Paint()
      ..color = color
      ..strokeWidth = 5.0
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final fillPaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    canvas.drawCircle(head, size.width * 0.045, fillPaint);
    canvas.drawLine(shoulderCenter, hipCenter, thickPaint);
    canvas.drawLine(shoulderCenter, leftHand, strokePaint);
    canvas.drawLine(shoulderCenter, rightHand, strokePaint);
    canvas.drawLine(hipCenter, leftFoot, strokePaint);
    canvas.drawLine(hipCenter, rightFoot, strokePaint);

    final jointRadius = size.width * 0.012;
    for (final joint in [leftHand, rightHand, leftFoot, rightFoot]) {
      canvas.drawCircle(joint, jointRadius, fillPaint);
    }
  }

  @override
  bool shouldRepaint(covariant SilhouettePainter oldDelegate) =>
      oldDelegate.pose != pose || oldDelegate.progress != progress;
}
