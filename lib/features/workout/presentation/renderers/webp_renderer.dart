import 'package:flutter/material.dart';
import 'exercise_renderer.dart';

class WebpRenderer implements ExerciseRenderer {
  final String assetPath;
  final String exerciseId;
  final String exerciseName;

  const WebpRenderer({
    required this.assetPath,
    required this.exerciseId,
    required this.exerciseName,
  });

  @override
  Widget build(BuildContext context, {double height = 220, ColorScheme? overrideColors}) {
    return Container(
      height: height,
      alignment: Alignment.center,
      child: const Text('WEBP renderer not yet available'),
    );
  }
}
