import '../../../../core/domain/enums.dart';
import '../models/exercise.dart';

abstract class ExerciseRepository {
  Future<List<Exercise>> getAllExercises();
  Future<Exercise?> getExerciseById(String id);
  Future<List<Exercise>> getExercisesByCategory(ExerciseCategory category);
  Future<void> seedExercisesIfNeeded();
}
