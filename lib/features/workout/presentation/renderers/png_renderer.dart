import 'package:flutter/material.dart';
import 'exercise_renderer.dart';

class PngRenderer implements ExerciseRenderer {
  final String assetPath;
  final String exerciseId;
  final String exerciseName;

  const PngRenderer({
    required this.assetPath,
    required this.exerciseId,
    required this.exerciseName,
  });

  @override
  Widget build(BuildContext context, {double height = 220, ColorScheme? overrideColors}) {
    return Container(
      height: height,
      alignment: Alignment.center,
      child: Image.asset(
        assetPath,
        height: height,
        fit: BoxFit.contain,
        errorBuilder: (context, error, stackTrace) {
          return const Icon(Icons.image_not_supported, size: 48, color: Colors.white38);
        },
      ),
    );
  }
}
