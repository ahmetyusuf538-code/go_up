import '../models/exercise_log.dart';

abstract class MovementHistoryRepository {
  Future<void> saveLog(ExerciseLog log);
  Future<List<ExerciseLog>> getLogsByTemplate(String templateId);
  Future<List<ExerciseLog>> getAllLogs();
  Future<double> getTotalVolumeByTemplate(String templateId);
}
