import 'dart:math';

import 'package:flutter/material.dart';
import '../widgets/pose_frame.dart';

class SilhouettePainter extends CustomPainter {
  final PoseFrame pose;

  SilhouettePainter({required this.pose});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    Offset s(Offset p) => Offset(p.dx * w, p.dy * h);

    final bonePaint = Paint()
      ..color = const Color(0xFFE2E8F0)
      ..strokeWidth = 4.0
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final jointPaint = Paint()
      ..color = const Color(0xFF3B82F6)
      ..style = PaintingStyle.fill;

    final head = s(pose.head);
    final leftHand = s(pose.leftHand);
    final rightHand = s(pose.rightHand);
    final leftFoot = s(pose.leftFoot);
    final rightFoot = s(pose.rightFoot);

    final hipX = w * 0.5;
    final hipY = h * 0.85;
    final torsoLen = (head - Offset(hipX, hipY)).distance * 0.6;
    final shoulderX = hipX + sin(pose.torsoAngle - 1.57) * torsoLen * 0.3;
    final shoulderY = hipY - cos(pose.torsoAngle - 1.57) * torsoLen * 0.3;
    final shoulder = Offset(shoulderX, shoulderY);

    canvas.drawLine(Offset(hipX, hipY), shoulder, bonePaint);
    canvas.drawLine(shoulder, head, bonePaint);

    canvas.drawLine(shoulder, leftHand, bonePaint);
    canvas.drawLine(shoulder, rightHand, bonePaint);

    final hip = Offset(hipX, hipY);
    canvas.drawLine(hip, leftFoot, bonePaint);
    canvas.drawLine(hip, rightFoot, bonePaint);

    canvas.drawCircle(head, h * 0.04, bonePaint
      ..style = PaintingStyle.fill
      ..color = const Color(0xFF3B82F6).withAlpha(30));
    canvas.drawCircle(head, h * 0.04, bonePaint
      ..style = PaintingStyle.stroke
      ..color = const Color(0xFFE2E8F0));

    for (final joint in [shoulder, leftHand, rightHand, leftFoot, rightFoot]) {
      canvas.drawCircle(joint, 4, jointPaint);
    }
  }

  @override
  bool shouldRepaint(covariant SilhouettePainter oldDelegate) =>
      oldDelegate.pose != pose;
}
