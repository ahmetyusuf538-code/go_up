import 'package:flutter/material.dart';

enum RendererType { webp, skeleton, png }

class ExerciseVisualizationConfig {
  final RendererType type;
  final String? assetPath;
  final String? exerciseId;
  final String? exerciseName;
  final Duration? transitionDuration;
  final ColorScheme? overrideColors;
  final bool supportsDualPanel;

  const ExerciseVisualizationConfig({
    required this.type,
    this.assetPath,
    this.exerciseId,
    this.exerciseName,
    this.transitionDuration,
    this.overrideColors,
    this.supportsDualPanel = true,
  });
}
