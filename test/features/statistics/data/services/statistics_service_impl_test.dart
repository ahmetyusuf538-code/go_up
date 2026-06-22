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
  DateTime fixedClock() => DateTime(2026, 6, 18);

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
      clock: fixedClock,
    );

    final analytics = await service.getAnalytics();
    expect(analytics, isA<WorkoutAnalytics>());
    expect(analytics.totalWorkouts, 1);
  });

  group('getHistory', () {
    test('returns completed sessions sorted by completion time descending', () async {
      final service = StatisticsServiceImpl(
        repository: FakeStatisticsRepository(
          sessions: [
            WorkoutSession(
              id: 1,
              programId: 1,
              dayId: 1,
              startedAt: DateTime(2026, 6, 17),
              completedAt: DateTime(2026, 6, 17),
              isCompleted: true,
              durationSeconds: 600,
              totalSetsCompleted: 3,
              setLogs: [],
            ),
            WorkoutSession(
              id: 2,
              programId: 1,
              dayId: 1,
              startedAt: DateTime(2026, 6, 18),
              completedAt: DateTime(2026, 6, 18),
              isCompleted: true,
              durationSeconds: 600,
              totalSetsCompleted: 3,
              setLogs: [],
            ),
            WorkoutSession(
              id: 3,
              programId: 1,
              dayId: 1,
              startedAt: DateTime(2026, 6, 16),
              completedAt: null,
              isCompleted: false,
              durationSeconds: 600,
              totalSetsCompleted: 3,
              setLogs: [],
            ),
          ],
        ),
        clock: fixedClock,
      );

      final history = await service.getHistory();
      expect(history.map((s) => s.id).toList(), [2, 1]);
    });

    test('respects limit', () async {
      final service = StatisticsServiceImpl(
        repository: FakeStatisticsRepository(
          sessions: List.generate(
            25,
            (i) => WorkoutSession(
              id: i + 1,
              programId: 1,
              dayId: 1,
              startedAt: DateTime(2026, 6, 1).add(Duration(days: i)),
              completedAt: DateTime(2026, 6, 1).add(Duration(days: i)),
              isCompleted: true,
              durationSeconds: 600,
              totalSetsCompleted: 3,
              setLogs: [],
            ),
          ),
        ),
        clock: fixedClock,
      );

      final history = await service.getHistory(limit: 5);
      expect(history.length, 5);
    });
  });

  group('getStreak', () {
    test('returns current streak from completed sessions', () async {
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
            WorkoutSession(
              id: 2,
              programId: 1,
              dayId: 1,
              startedAt: DateTime(2026, 6, 17),
              completedAt: DateTime(2026, 6, 17),
              isCompleted: true,
              durationSeconds: 600,
              totalSetsCompleted: 3,
              setLogs: [],
            ),
          ],
        ),
        clock: fixedClock,
      );

      final streak = await service.getStreak();
      expect(streak, 2);
    });
  });
}
