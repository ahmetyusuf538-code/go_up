import 'package:flutter/material.dart';

class SkeletonAnimationData {
  final String exerciseId;
  final String exerciseName;

  const SkeletonAnimationData({
    required this.exerciseId,
    required this.exerciseName,
  });
}

abstract interface class ExerciseRenderer {
  Widget build(BuildContext context, {double height = 220, ColorScheme? overrideColors});
}
