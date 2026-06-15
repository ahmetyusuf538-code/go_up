import '../../../workout/domain/models/workout_session.dart';
import '../../../workout/domain/models/set_log.dart';

abstract class StatisticsRepository {
  Future<List<WorkoutSession>> getAllCompletedSessions();
  Future<List<SetLog>> getAllSetLogs();
}
