import 'package:flutter/material.dart';
import '../widgets/skeleton_preview.dart';
import 'exercise_renderer.dart';

class SkeletonRenderer implements ExerciseRenderer {
  final String exerciseId;
  final String exerciseName;

  const SkeletonRenderer({
    required this.exerciseId,
    required this.exerciseName,
  });

  @override
  Widget build(BuildContext context, {double height = 220, ColorScheme? overrideColors}) {
    return SkeletonPreview(
      exerciseId: exerciseId,
      height: height,
    );
  }
}
