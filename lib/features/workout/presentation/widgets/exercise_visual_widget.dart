import 'package:flutter/material.dart';
import 'exercise_pose_database.dart';
import 'pose_frame.dart';
import 'silhouette_painter.dart';

class ExerciseVisualWidget extends StatefulWidget {
  final String exerciseName;
  final String exerciseId;
  final double height;

  const ExerciseVisualWidget({
    super.key,
    required this.exerciseName,
    required this.exerciseId,
    this.height = 220,
  });

  @override
  State<ExerciseVisualWidget> createState() => _ExerciseVisualWidgetState();
}

class _ExerciseVisualWidgetState extends State<ExerciseVisualWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  bool _showImage1 = true;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..addStatusListener((status) {
        if (status == AnimationStatus.completed) {
          setState(() => _showImage1 = !_showImage1);
          _controller.reset();
          _controller.forward();
        }
      });
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  bool get _hasGif {
    final mapped = _exerciseImageName(widget.exerciseId);
    final fallback = _fallbackName(widget.exerciseId);
    return mapped != fallback;
  }

  String get _imageUrl {
    final name = _exerciseImageName(widget.exerciseId);
    final suffix = _showImage1 ? '0' : '1';
    return 'https://raw.githubusercontent.com/yuhonas/free-exercise-db/main/exercises/${name}_$suffix.gif';
  }

  String _exerciseImageName(String id) {
    const map = {
      'ex_legs_001': 'squat',
      'ex_legs_002': 'lunge',
      'ex_legs_003': 'leg_press',
      'ex_legs_004': 'romanian_deadlift',
      'ex_legs_005': 'calf_raise',
      'ex_legs_006': 'glute_bridge',
      'ex_legs_007': 'step_up',
      'ex_chest_001': 'push_up',
      'ex_chest_002': 'bench_press',
      'ex_chest_003': 'bench_press',
      'ex_back_001': 'pull_up',
      'ex_back_002': 'barbell_row',
      'ex_back_005': 'deadlift',
      'ex_shoulder_001': 'overhead_press',
      'ex_shoulder_002': 'lateral_raise',
      'ex_arms_001': 'bicep_curl',
      'ex_arms_004': 'tricep_dip',
      'ex_core_001': 'plank',
      'ex_core_002': 'crunch',
      'ex_core_005': 'mountain_climber',
      'ex_fullbody_001': 'burpee',
      'ex_core_010': 'side_plank',
    };
    return map[id] ?? _fallbackName(id);
  }

  String _fallbackName(String id) {
    final parts = id.replaceFirst('ex_', '').split('_');
    if (parts.length >= 2) return '${parts[1]}_${parts[0]}';
    return id;
  }

  Widget _buildNameCard() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.fitness_center,
            size: 48,
            color: Colors.white.withAlpha(50),
          ),
          const SizedBox(height: 12),
          Text(
            widget.exerciseName,
            style: TextStyle(
              color: Colors.white.withAlpha(150),
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSilhouette(List<PoseFrame> poses) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (_, child) {
        final lerped = poses[0].lerp(poses[1], _controller.value);
        return CustomPaint(
          painter: SilhouettePainter(pose: lerped, color: Colors.white70),
          size: Size.infinite,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final poses = ExercisePoseDatabase.getPoses(widget.exerciseId);
    final hasPoses = poses != null && poses.length == 2;

    Widget visualContent;

    if (_hasGif) {
      visualContent = AnimatedBuilder(
        animation: _controller,
        builder: (_, child) {
          return ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Image.network(
              _imageUrl,
              fit: BoxFit.contain,
              errorBuilder: (context, error, stack) {
                if (hasPoses) {
                  return _buildSilhouette(poses);
                }
                return _buildNameCard();
              },
              loadingBuilder: (_, child, progress) {
                if (progress == null) return child;
                return Center(
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white.withAlpha(80),
                  ),
                );
              },
            ),
          );
        },
      );
    } else if (hasPoses) {
      visualContent = ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: _buildSilhouette(poses),
      );
    } else {
      visualContent = _buildNameCard();
    }

    return SizedBox(
      height: widget.height,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 24),
            decoration: BoxDecoration(
              color: const Color(0xFF1A1A2E),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.white10),
            ),
          ),
          visualContent,
          Positioned(
            bottom: 8,
            left: 0,
            right: 0,
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.black54,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: AnimatedBuilder(
                  animation: _controller,
                  builder: (_, child) => Icon(
                    _showImage1 ? Icons.looks_one : Icons.looks_two,
                    size: 12,
                    color: Colors.white38,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
