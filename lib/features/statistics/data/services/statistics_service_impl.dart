import '../../domain/models/workout_analytics.dart';
import '../../domain/repositories/statistics_repository.dart';
import '../../domain/services/statistics_service.dart';
import '../../domain/services/workout_analytics_engine.dart';
import '../../../workout/domain/models/workout_session.dart';

class StatisticsServiceImpl implements StatisticsService {
  final StatisticsRepository _repository;
  final DateTime Function() _clock;

  StatisticsServiceImpl({
    required StatisticsRepository repository,
    DateTime Function()? clock,
  })  : _repository = repository,
        _clock = clock ?? DateTime.now;

  @override
  Future<WorkoutAnalytics> getAnalytics() async {
    final sessions = await _repository.getAllSessions();
    final logs = await _repository.getAllSetLogs();
    return WorkoutAnalyticsEngine.fromSessionsAndLogs(
      sessions,
      logs,
      _clock(),
    );
  }

  @override
  Future<List<WorkoutSession>> getHistory({int limit = 20}) async {
    final sessions = await _repository.getAllCompletedSessions();
    sessions.sort((a, b) {
      final da = a.completedAt ?? a.startedAt;
      final db = b.completedAt ?? b.startedAt;
      return db.compareTo(da);
    });
    return sessions.take(limit).toList();
  }

  @override
  Future<int> getStreak() async {
    final sessions = await _repository.getAllCompletedSessions();
    return WorkoutAnalyticsEngine.currentStreakFromCompletedSessions(
      sessions,
      _clock(),
    );
  }
}
