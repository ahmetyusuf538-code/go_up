import 'package:flutter_test/flutter_test.dart';
import 'package:go_up/features/statistics/data/stats_calculator.dart';
import 'package:go_up/features/statistics/domain/services/workout_analytics_engine.dart';
import 'package:go_up/features/workout/domain/models/set_log.dart';
import 'package:go_up/features/workout/domain/models/workout_session.dart';

void main() {
  group('Analytics parity checkpoint', () {
    final sessions = [
      _session(
        id: 1,
        isCompleted: true,
        completedAt: DateTime(2026, 6, 18, 10),
        durationSeconds: 1800,
      ),
      _session(
        id: 2,
        isCompleted: true,
        completedAt: DateTime(2026, 6, 17, 10),
        durationSeconds: 1200,
      ),
      _session(
        id: 3,
        isCompleted: false,
        completedAt: null,
        durationSeconds: 300,
      ),
    ];

    final logs = [
      _log(id: 1, sessionId: 1, exerciseId: 'ex_pushup', setNumber: 1, difficulty: 'normal'),
      _log(id: 2, sessionId: 1, exerciseId: 'ex_pushup', setNumber: 2, difficulty: 'normal'),
      _log(id: 3, sessionId: 1, exerciseId: 'ex_squat', setNumber: 1, difficulty: 'hard'),
      _log(id: 4, sessionId: 2, exerciseId: 'ex_pushup', setNumber: 1, difficulty: 'easy'),
    ];

    test('completion rate matches across both engines', () {
      final oldStats = StatsCalculator.calculate(sessions, logs);
      final newStats = WorkoutAnalyticsEngine.fromSessionsAndLogs(
        sessions,
        logs,
        DateTime(2026, 6, 18),
      );

      // Both engines compute completion rate as completed / total started
      // sessions. The intentional difference is in totalSessions semantics:
      // old ProgressStats.totalSessions counts only completed sessions, while
      // new WorkoutAnalytics.totalWorkouts counts all started sessions.
      expect(oldStats.completionRate, 2 / 3);
      expect(newStats.completionRate, 2 / 3);
    });

    test('total sets and completed workouts are consistent', () {
      final newStats = WorkoutAnalyticsEngine.fromSessionsAndLogs(
        sessions,
        logs,
        DateTime(2026, 6, 18),
      );

      expect(newStats.totalSets, 4);
      expect(newStats.completedWorkouts, 2);
      expect(newStats.totalWorkouts, 3);
    });

    test('streak matches across both engines for consecutive days', () {
      final oldStats = StatsCalculator.calculate(sessions, logs);
      final newStats = WorkoutAnalyticsEngine.fromSessionsAndLogs(
        sessions,
        logs,
        DateTime(2026, 6, 18),
      );

      expect(newStats.currentStreak, 2);
      expect(oldStats.currentStreak, 2);
    });
  });
}

WorkoutSession _session({
  required int id,
  required bool isCompleted,
  DateTime? completedAt,
  int durationSeconds = 600,
}) {
  return WorkoutSession(
    id: id,
    programId: 1,
    dayId: 1,
    startedAt: completedAt ?? DateTime(2026, 6, 18),
    completedAt: completedAt,
    isCompleted: isCompleted,
    durationSeconds: durationSeconds,
    totalSetsCompleted: 3,
    setLogs: [],
  );
}

SetLog _log({
  required int id,
  required int sessionId,
  required String exerciseId,
  required int setNumber,
  required String difficulty,
}) {
  return SetLog(
    id: id,
    sessionId: sessionId,
    exerciseId: exerciseId,
    setNumber: setNumber,
    reps: 10,
    difficulty: difficulty,
    completed: true,
    completedAt: DateTime(2026, 6, 18),
  );
}
