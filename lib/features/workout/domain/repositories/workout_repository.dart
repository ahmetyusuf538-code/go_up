import '../models/workout_session.dart';
import '../models/set_log.dart';

abstract class WorkoutRepository {
  Future<WorkoutSession> startWorkout(int programId, int dayId);
  Future<void> completeSet(SetLog setLog);
  Future<void> completeWorkout(int sessionId);
  Future<WorkoutSession?> getWorkoutSession(int sessionId);
}
