import 'package:flutter/material.dart';

import '../../domain/models/pose2d.dart';
import '../painters/skeleton_painter.dart';

class PoseViewer extends StatelessWidget {
  final Pose2D frontPose;
  final Pose2D sidePose;

  const PoseViewer({
    super.key,
    required this.frontPose,
    required this.sidePose,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: ClipRect(
            child: CustomPaint(
              size: Size.infinite,
              painter: SkeletonPainter(
                pose: frontPose,
                view: SkeletonView.front,
              ),
            ),
          ),
        ),
        Container(width: 1, color: Colors.white12),
        Expanded(
          child: ClipRect(
            child: CustomPaint(
              size: Size.infinite,
              painter: SkeletonPainter(
                pose: sidePose,
                view: SkeletonView.side,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
