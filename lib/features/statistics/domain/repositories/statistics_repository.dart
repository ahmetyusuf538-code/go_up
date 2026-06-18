import '../../../workout/domain/models/set_log.dart';
import '../../../workout/domain/models/workout_session.dart';

abstract class StatisticsRepository {
  Future<List<WorkoutSession>> getAllSessions();
  Future<List<WorkoutSession>> getAllCompletedSessions();
  Future<List<SetLog>> getAllSetLogs();
}
