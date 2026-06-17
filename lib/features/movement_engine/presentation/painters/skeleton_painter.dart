import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../data/keyframe_database.dart';
import '../../domain/exercise_mapper.dart';
import '../../domain/models/pose2d.dart';

enum SkeletonView { front, side }

class SkeletonPainter extends CustomPainter {
  final Pose2D pose;
  final SkeletonView view;
  final String? exerciseId;
  final double? t;

  SkeletonPainter({
    required this.pose,
    required this.view,
    this.exerciseId,
    this.t,
  });

  Offset _joint(Offset parent, double angle, double length) {
    final canvasAngle = angle + pi / 2;
    return Offset(
      parent.dx + length * cos(canvasAngle),
      parent.dy + length * sin(canvasAngle),
    );
  }

  void _drawBone(Canvas canvas, Offset from, Offset to, Paint paint) {
    canvas.drawLine(from, to, paint);
  }

  void _drawJoint(Canvas canvas, Offset center, Paint paint, double radius) {
    canvas.drawCircle(center, radius, paint);
  }

  void _drawLimb(
    Canvas canvas,
    Offset shoulder,
    Offset elbow,
    Offset wrist,
    Paint bonePaint,
    Paint jointPaint,
  ) {
    _drawBone(canvas, shoulder, elbow, bonePaint);
    _drawBone(canvas, elbow, wrist, bonePaint);
    _drawJoint(canvas, shoulder, jointPaint, 5);
    _drawJoint(canvas, elbow, jointPaint, 4);
    _drawJoint(canvas, wrist, jointPaint, 3);
  }

  void _drawLeg(
    Canvas canvas,
    Offset hip,
    Offset knee,
    Offset ankle,
    Paint bonePaint,
    Paint jointPaint,
  ) {
    _drawBone(canvas, hip, knee, bonePaint);
    _drawBone(canvas, knee, ankle, bonePaint);
    _drawJoint(canvas, hip, jointPaint, 5);
    _drawJoint(canvas, knee, jointPaint, 4);
    _drawJoint(canvas, ankle, jointPaint, 3);
  }

  void _drawSpine(
    Canvas canvas,
    Offset hipCenter,
    Offset shoulderCenter,
    double spineCurve,
    double scale,
    Paint bonePaint,
    Paint jointPaint,
  ) {
    final spineControlDx = spineCurve * 30 * scale;
    final spineMid = Offset(
      shoulderCenter.dx + spineControlDx,
      (hipCenter.dy + shoulderCenter.dy) / 2,
    );
    final spinePath = ui.Path()
      ..moveTo(hipCenter.dx, hipCenter.dy)
      ..quadraticBezierTo(
        spineMid.dx,
        spineMid.dy,
        shoulderCenter.dx,
        shoulderCenter.dy,
      );
    canvas.drawPath(spinePath, bonePaint);
    _drawJoint(canvas, hipCenter, jointPaint, 5);
    _drawJoint(canvas, shoulderCenter, jointPaint, 5);
  }

  void _drawHead(
    Canvas canvas,
    Offset shoulderCenter,
    double headX,
    double headY,
    double scale,
  ) {
    final headRadius = 12 * scale;
    final headCenter = Offset(
      shoulderCenter.dx + headX * 25 * scale,
      shoulderCenter.dy - headY * 40 * scale,
    );

    final headFill = Paint()
      ..color = const Color(0xFF3B82F6).withAlpha(30)
      ..style = PaintingStyle.fill;

    final headStroke = Paint()
      ..color = const Color(0xFFE2E8F0)
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    canvas.drawCircle(headCenter, headRadius, headFill);
    canvas.drawCircle(headCenter, headRadius, headStroke);
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (exerciseId != null && t != null) {
      final viewKey = view == SkeletonView.front ? 'front' : 'side';
      var keyframes = KeyframeDatabase.poses[exerciseId]?[viewKey];
      if (keyframes == null) {
        final groupKey = _groupKeyForExercise(exerciseId!);
        if (groupKey != null) {
          keyframes = KeyframeDatabase.allPoses[groupKey]?[viewKey];
        }
      }
      if (keyframes != null && keyframes.length >= 2) {
        _drawFromKeyframes(canvas, size, keyframes, t!);
        return;
      }
    }

    final scale = min(size.width / 300, size.height / 500);

    final hipCenter = Offset(
      size.width / 2,
      size.height * 0.55 - pose.hipHeight * 40 * scale,
    );

    final shoulderCenter = _joint(hipCenter, pi, 80 * scale);

    final shoulderSpread = pose.shoulderWidth * 25 * scale;
    final lShoulder = Offset(
      shoulderCenter.dx - shoulderSpread,
      shoulderCenter.dy,
    );
    final rShoulder = Offset(
      shoulderCenter.dx + shoulderSpread,
      shoulderCenter.dy,
    );

    final upperArmLen = 55 * scale;
    final forearmLen = 50 * scale;
    final upperLegLen = 70 * scale;
    final lowerLegLen = 65 * scale;

    final lElbow = _joint(lShoulder, pose.leftShoulderAngle, upperArmLen);
    final rElbow = _joint(rShoulder, pose.rightShoulderAngle, upperArmLen);

    final lWrist = _joint(
      lElbow,
      pose.leftShoulderAngle + pose.leftElbowAngle,
      forearmLen,
    );
    final rWrist = _joint(
      rElbow,
      pose.rightShoulderAngle + pose.rightElbowAngle,
      forearmLen,
    );

    final hipSpread = 12 * scale;
    final lHip = Offset(hipCenter.dx - hipSpread, hipCenter.dy);
    final rHip = Offset(hipCenter.dx + hipSpread, hipCenter.dy);

    final lKnee = _joint(lHip, pose.leftHipAngle, upperLegLen);
    final rKnee = _joint(rHip, pose.rightHipAngle, upperLegLen);

    final lAnkle = _joint(
      lKnee,
      pose.leftHipAngle + pose.leftKneeAngle,
      lowerLegLen,
    );
    final rAnkle = _joint(
      rKnee,
      pose.rightHipAngle + pose.rightKneeAngle,
      lowerLegLen,
    );

    final bonePaint = Paint()
      ..color = const Color(0xFFE2E8F0)
      ..strokeWidth = 4.0
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final jointPaint = Paint()
      ..color = const Color(0xFF3B82F6)
      ..style = PaintingStyle.fill;

    final farBonePaint = Paint()
      ..color = const Color(0xFFE2E8F0).withAlpha(100)
      ..strokeWidth = 4.0
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final farJointPaint = Paint()
      ..color = const Color(0xFF3B82F6).withAlpha(100)
      ..style = PaintingStyle.fill;

    if (view == SkeletonView.side) {
      _drawLimb(
        canvas, rShoulder, rElbow, rWrist, farBonePaint, farJointPaint,
      );
      _drawLeg(
        canvas, rHip, rKnee, rAnkle, farBonePaint, farJointPaint,
      );
      _drawLimb(
        canvas, lShoulder, lElbow, lWrist, bonePaint, jointPaint,
      );
      _drawLeg(
        canvas, lHip, lKnee, lAnkle, bonePaint, jointPaint,
      );
    } else {
      _drawLimb(
        canvas, lShoulder, lElbow, lWrist, bonePaint, jointPaint,
      );
      _drawLimb(
        canvas, rShoulder, rElbow, rWrist, bonePaint, jointPaint,
      );
      _drawLeg(
        canvas, lHip, lKnee, lAnkle, bonePaint, jointPaint,
      );
      _drawLeg(
        canvas, rHip, rKnee, rAnkle, bonePaint, jointPaint,
      );
    }

    _drawSpine(
      canvas, hipCenter, shoulderCenter, pose.spineCurve, scale,
      bonePaint, jointPaint,
    );

    _drawHead(canvas, shoulderCenter, pose.headX, pose.headY, scale);
  }

  String? _groupKeyForExercise(String exerciseId) {
    final mapping = getExerciseMapping(exerciseId);
    final templateType = mapping.template.runtimeType.toString();
    switch (templateType) {
      case 'SquatTemplate':
        return 'group_squat';
      case 'LungeTemplate':
        return 'group_lunge';
      case 'PushTemplate':
        return 'group_push';
      case 'PlankTemplate':
        return 'group_plank';
      case 'JumpTemplate':
        return 'group_jump';
      case 'MobilityTemplate':
        return 'group_mobility';
      default:
        return null;
    }
  }

  void _drawFromKeyframes(
    Canvas canvas,
    Size size,
    List<KeyframePose> keyframes,
    double animT,
  ) {
    KeyframePose? prev;
    KeyframePose? next;
    for (int i = 0; i < keyframes.length - 1; i++) {
      if (animT >= keyframes[i].t && animT <= keyframes[i + 1].t) {
        prev = keyframes[i];
        next = keyframes[i + 1];
        break;
      }
    }
    if (prev == null || next == null) {
      prev = keyframes.first;
      next = keyframes.last;
    }

    final range = next.t - prev.t;
    final factor = range > 0 ? (animT - prev.t) / range : 0.0;

    final joints = <JointType, Offset>{};
    for (final joint in JointType.values) {
      final p1 = prev.joints[joint] ?? Offset.zero;
      final p2 = next.joints[joint] ?? Offset.zero;
      joints[joint] = Offset.lerp(p1, p2, factor)!;
    }

    final drawScale = size.height / 220;
    final centerX = size.width / 2;
    final centerY = size.height * 0.45;

    Offset scaled(JointType j) {
      final p = joints[j] ?? Offset.zero;
      return Offset(centerX + p.dx * drawScale, centerY + p.dy * drawScale);
    }

    final bonePaint = Paint()
      ..color = const Color(0xFFE2E8F0)
      ..strokeWidth = 4.0
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final jointPaint = Paint()
      ..color = const Color(0xFF3B82F6)
      ..style = PaintingStyle.fill;

    final headPaint = Paint()
      ..color = const Color(0xFF3B82F6).withAlpha(30)
      ..style = PaintingStyle.fill;

    void bone(JointType from, JointType to) {
      canvas.drawLine(scaled(from), scaled(to), bonePaint);
    }

    final spinePath = ui.Path()
      ..moveTo(scaled(JointType.hip).dx, scaled(JointType.hip).dy)
      ..quadraticBezierTo(
        (scaled(JointType.hip).dx + scaled(JointType.shoulderL).dx) / 2,
        (scaled(JointType.hip).dy + scaled(JointType.shoulderL).dy) / 2,
        scaled(JointType.shoulderL).dx,
        scaled(JointType.shoulderL).dy,
      );
    canvas.drawPath(spinePath, bonePaint);

    bone(JointType.shoulderL, JointType.shoulderR);

    final farPaint = Paint()
      ..color = const Color(0xFFE2E8F0).withAlpha(100)
      ..strokeWidth = 4.0
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    if (view == SkeletonView.side) {
      canvas.drawLine(
        scaled(JointType.shoulderR), scaled(JointType.elbowR), farPaint);
      canvas.drawLine(
        scaled(JointType.elbowR), scaled(JointType.wristR), farPaint);
      canvas.drawLine(
        scaled(JointType.hip), scaled(JointType.kneeR), farPaint);
      canvas.drawLine(
        scaled(JointType.kneeR), scaled(JointType.ankleR), farPaint);

      bone(JointType.shoulderL, JointType.elbowL);
      bone(JointType.elbowL, JointType.wristL);
      bone(JointType.hip, JointType.kneeL);
      bone(JointType.kneeL, JointType.ankleL);
    } else {
      bone(JointType.shoulderL, JointType.elbowL);
      bone(JointType.elbowL, JointType.wristL);
      bone(JointType.shoulderR, JointType.elbowR);
      bone(JointType.elbowR, JointType.wristR);
      bone(JointType.hip, JointType.kneeL);
      bone(JointType.kneeL, JointType.ankleL);
      bone(JointType.hip, JointType.kneeR);
      bone(JointType.kneeR, JointType.ankleR);
    }

    canvas.drawCircle(scaled(JointType.head), 10 * drawScale, headPaint);
    canvas.drawCircle(scaled(JointType.head), 10 * drawScale,
        bonePaint..style = PaintingStyle.stroke);

    for (final joint in [
      JointType.shoulderL,
      JointType.elbowL,
      JointType.kneeL,
      JointType.ankleL,
    ]) {
      canvas.drawCircle(scaled(joint), 4 * drawScale, jointPaint);
    }
  }

  @override
  bool shouldRepaint(covariant SkeletonPainter oldDelegate) =>
      oldDelegate.pose != pose ||
      oldDelegate.view != view ||
      oldDelegate.exerciseId != exerciseId ||
      oldDelegate.t != t;
}
