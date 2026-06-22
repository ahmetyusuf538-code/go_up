import '../../domain/models/workout_analytics.dart';
import '../../../workout/domain/models/workout_session.dart';

abstract class StatisticsService {
  Future<WorkoutAnalytics> getAnalytics();
  Future<List<WorkoutSession>> getHistory({int limit = 20});
  Future<int> getStreak();
}
