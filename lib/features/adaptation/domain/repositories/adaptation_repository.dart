import '../models/exercise_adaptation.dart';

abstract class AdaptationRepository {
  Future<Map<String, ExerciseAdaptation>> getAllAdaptations();
  Future<void> recordFeedback(String exerciseId, String difficulty);
  Future<void> recordUsage(String exerciseId, int programId);
}
