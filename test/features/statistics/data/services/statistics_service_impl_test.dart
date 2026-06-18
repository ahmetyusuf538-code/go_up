import 'package:flutter_test/flutter_test.dart';
import 'package:go_up/features/statistics/data/services/statistics_service_impl.dart';
import 'package:go_up/features/statistics/domain/models/workout_analytics.dart';
import 'package:go_up/features/statistics/domain/repositories/statistics_repository.dart';
import 'package:go_up/features/workout/domain/models/set_log.dart';
import 'package:go_up/features/workout/domain/models/workout_session.dart';

class FakeStatisticsRepository implements StatisticsRepository {
  final List<WorkoutSession> sessions;
  final List<SetLog> logs;

  FakeStatisticsRepository({this.sessions = const [], this.logs = const []});

  @override
  Future<List<WorkoutSession>> getAllSessions() async => sessions;

  @override
  Future<List<WorkoutSession>> getAllCompletedSessions() async =>
      sessions.where((s) => s.isCompleted).toList();

  @override
  Future<List<SetLog>> getAllSetLogs() async => logs;
}

void main() {
  test('getAnalytics delegates to engine', () async {
    final service = StatisticsServiceImpl(
      repository: FakeStatisticsRepository(
        sessions: [
          WorkoutSession(
            id: 1,
            programId: 1,
            dayId: 1,
            startedAt: DateTime(2026, 6, 18),
            completedAt: DateTime(2026, 6, 18),
            isCompleted: true,
            durationSeconds: 600,
            totalSetsCompleted: 3,
            setLogs: [],
          ),
        ],
      ),
    );

    final analytics = await service.getAnalytics();
    expect(analytics, isA<WorkoutAnalytics>());
    expect(analytics.totalWorkouts, 1);
  });
}
