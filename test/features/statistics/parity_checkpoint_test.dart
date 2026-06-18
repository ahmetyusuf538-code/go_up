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
        startedAt: _date(2026, 6, 18, 9),
        completedAt: _date(2026, 6, 18, 10),
        durationSeconds: 1800,
      ),
      _session(
        id: 2,
        isCompleted: true,
        startedAt: _date(2026, 6, 17, 9),
        completedAt: _date(2026, 6, 17, 10),
        durationSeconds: 1200,
      ),
      _session(
        id: 3,
        isCompleted: false,
        startedAt: _date(2026, 6, 16, 9),
        completedAt: null,
        durationSeconds: 300,
      ),
    ];

    final logs = [
      _log(id: 1, sessionId: 1, exerciseId: 'ex_pushup', setNumber: 1, difficulty: 'normal', completedAt: _date(2026, 6, 18)),
      _log(id: 2, sessionId: 1, exerciseId: 'ex_pushup', setNumber: 2, difficulty: 'normal', completedAt: _date(2026, 6, 18)),
      _log(id: 3, sessionId: 1, exerciseId: 'ex_squat', setNumber: 1, difficulty: 'hard', completedAt: _date(2026, 6, 18)),
      _log(id: 4, sessionId: 2, exerciseId: 'ex_pushup', setNumber: 1, difficulty: 'easy', completedAt: _date(2026, 6, 17)),
      _log(id: 5, sessionId: 1, exerciseId: 'ex_pushup', setNumber: 3, difficulty: 'easy', completedAt: _date(2026, 6, 18), completed: false),
    ];

    test('completion rate matches across both engines', () {
      final oldStats = StatsCalculator.calculate(sessions, logs, now: _date(2026, 6, 18));
      final newStats = WorkoutAnalyticsEngine.fromSessionsAndLogs(
        sessions,
        logs,
        _date(2026, 6, 18),
      );

      // Both engines compute completion rate as completed / total started
      // sessions. The intentional difference is in totalSessions semantics:
      // old ProgressStats.totalSessions counts only completed sessions, while
      // new WorkoutAnalytics.totalWorkouts counts all started sessions.
      expect(oldStats.completionRate, 2 / 3);
      expect(newStats.completionRate, 2 / 3);
      expect(oldStats.totalSessions, newStats.completedWorkouts);
      expect(newStats.totalWorkouts, 3);

      // Shared semantics
      expect(oldStats.totalExercises, newStats.totalSets);
      expect(oldStats.currentStreak, newStats.currentStreak);
      expect(oldStats.longestStreak, newStats.longestStreak);
    });

    test('total sets and completed workouts are consistent', () {
      final newStats = WorkoutAnalyticsEngine.fromSessionsAndLogs(
        sessions,
        logs,
        _date(2026, 6, 18),
      );

      expect(newStats.totalSets, 4);
      expect(newStats.completedWorkouts, 2);
      expect(newStats.totalWorkouts, 3);
    });

    test('uncompleted set logs are excluded from set counts', () {
      final oldStats = StatsCalculator.calculate(sessions, logs, now: _date(2026, 6, 18));
      final newStats = WorkoutAnalyticsEngine.fromSessionsAndLogs(
        sessions,
        logs,
        _date(2026, 6, 18),
      );
      expect(oldStats.totalExercises, 4);
      expect(newStats.totalSets, 4);
    });
  });
}

DateTime _date(int y, int m, int d, [int h = 0]) => DateTime(y, m, d, h);

WorkoutSession _session({
  required int id,
  required bool isCompleted,
  DateTime? startedAt,
  DateTime? completedAt,
  int durationSeconds = 600,
}) {
  return WorkoutSession(
    id: id,
    programId: 1,
    dayId: 1,
    startedAt: startedAt ?? completedAt ?? DateTime(2026, 6, 18),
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
  DateTime? completedAt,
  bool completed = true,
}) {
  return SetLog(
    id: id,
    sessionId: sessionId,
    exerciseId: exerciseId,
    setNumber: setNumber,
    reps: 10,
    difficulty: difficulty,
    completed: completed,
    completedAt: completedAt ?? DateTime(2026, 6, 18),
  );
}
