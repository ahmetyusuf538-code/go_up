import '../models/workout_stats.dart';
import '../../../workout/domain/models/workout_session.dart';

abstract class StatisticsService {
  Future<WorkoutStats> getStats();
  Future<List<WorkoutSession>> getHistory({int limit = 20});
  Future<int> getStreak();
}
