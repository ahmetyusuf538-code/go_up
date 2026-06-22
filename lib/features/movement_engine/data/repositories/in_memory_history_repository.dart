import '../models/exercise_log.dart';
import 'movement_history_repository.dart';

class InMemoryHistoryRepository implements MovementHistoryRepository {
  final List<ExerciseLog> _logs = [];

  @override
  Future<void> saveLog(ExerciseLog log) async => _logs.add(log);

  @override
  Future<List<ExerciseLog>> getLogsByTemplate(String templateId) async =>
      _logs.where((l) => l.templateId == templateId).toList();

  @override
  Future<List<ExerciseLog>> getAllLogs() async => List.unmodifiable(_logs);

  @override
  Future<double> getTotalVolumeByTemplate(String templateId) async {
    double volume = 0;
    for (final log in _logs) {
      if (log.templateId == templateId) {
        volume += log.completedReps;
      }
    }
    return volume;
  }
}
