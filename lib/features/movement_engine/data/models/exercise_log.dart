import '../../domain/models/movement_params.dart';
import 'asymmetry_report.dart';

class ExerciseLog {
  final String id;
  final String templateId;
  final int completedReps;
  final int targetReps;
  final int totalDurationSeconds;
  final double performanceScore;
  final MovementParams params;
  final DateTime timestamp;
  final AsymmetryReport? asymmetryReport;

  const ExerciseLog({
    required this.id,
    required this.templateId,
    required this.completedReps,
    required this.targetReps,
    required this.totalDurationSeconds,
    required this.performanceScore,
    required this.params,
    required this.timestamp,
    this.asymmetryReport,
  });
}
