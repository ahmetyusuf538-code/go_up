import '../../domain/models/movement_params.dart';

class PerformanceCalculator {
  static double calculate({
    required int completedReps,
    required int targetReps,
    required MovementParams params,
    required bool isCyclic,
  }) {
    if (targetReps == 0) return 0.0;

    final completionRatio = (completedReps / targetReps).clamp(0.0, 1.0);
    final intensityMultiplier = 1.0 + (params.depth * 0.1);

    return (completionRatio * 100.0 * intensityMultiplier).clamp(0.0, 110.0);
  }
}
