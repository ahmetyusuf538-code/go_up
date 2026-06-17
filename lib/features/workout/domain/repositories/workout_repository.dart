import '../models/workout_session.dart';
import '../models/set_log.dart';

abstract class WorkoutRepository {
  Future<WorkoutSession> startWorkout(int programId, int dayId);
  Future<void> completeSet(SetLog setLog);
  Future<void> completeExercise({
    required int sessionId,
    required String exerciseId,
    required int reps,
    required String difficulty,
  });
  Future<void> completeWorkout(int sessionId);
  Future<void> saveWorkoutProgress(int sessionId, int exerciseIndex);
  Future<WorkoutSession?> getWorkoutSession(int sessionId);
  Future<List<WorkoutSession>> getSessionsByProgramId(int programId);
}
