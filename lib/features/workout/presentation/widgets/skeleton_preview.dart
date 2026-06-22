import 'package:flutter/material.dart';
import 'package:go_up/features/movement_engine/domain/exercise_mapper.dart';
import 'package:go_up/features/movement_engine/domain/models/movement_params.dart';
import 'package:go_up/features/movement_engine/domain/movement_template.dart';
import 'package:go_up/features/movement_engine/presentation/painters/skeleton_painter.dart';

class SkeletonPreview extends StatefulWidget {
  final String exerciseId;
  final double height;

  const SkeletonPreview({
    super.key,
    required this.exerciseId,
    this.height = 160,
  });

  @override
  State<SkeletonPreview> createState() => _SkeletonPreviewState();
}

class _SkeletonPreviewState extends State<SkeletonPreview>
    with TickerProviderStateMixin {
  late final AnimationController _controller;
  late final MovementTemplate _template;
  late final MovementParams _params;

  @override
  void initState() {
    super.initState();
    final mapping = getExerciseMapping(widget.exerciseId);
    _template = mapping.template;
    _params = mapping.params;
    _controller = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: _template.baseDurationMs),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final t = _controller.value;
        final frontPose = _template.frontPose(t, _params);
        final sidePose = _template.sidePose(t, _params);

        return SizedBox(
          height: widget.height,
          child: Row(
            children: [
              Expanded(
                child: ClipRect(
                  child: CustomPaint(
                    size: Size.infinite,
                    painter: SkeletonPainter(
                      pose: frontPose,
                      view: SkeletonView.front,
                      exerciseId: widget.exerciseId,
                      t: t,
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
                      exerciseId: widget.exerciseId,
                      t: t,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
