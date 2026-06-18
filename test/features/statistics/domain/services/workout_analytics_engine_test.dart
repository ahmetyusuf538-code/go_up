import 'package:flutter_test/flutter_test.dart';
import 'package:go_up/features/statistics/domain/services/workout_analytics_engine.dart';
import 'package:go_up/features/workout/domain/models/set_log.dart';
import 'package:go_up/features/workout/domain/models/workout_session.dart';

void main() {
  group('WorkoutAnalyticsEngine', () {
    test('completion rate is completed over total started', () {
      final sessions = [
        _session(id: 1, isCompleted: true),
        _session(id: 2, isCompleted: true),
        _session(id: 3, isCompleted: false),
      ];

      final analytics = WorkoutAnalyticsEngine.fromSessionsAndLogs(
        sessions,
        [],
        _date(2026, 6, 18),
      );

      expect(analytics.completedWorkouts, 2);
      expect(analytics.totalWorkouts, 3);
      expect(analytics.completionRate, 2 / 3);
    });

    test('streak counts consecutive days ending today', () {
      final sessions = [
        _session(
          id: 1,
          isCompleted: true,
          completedAt: _date(2026, 6, 18, 10),
        ),
        _session(
          id: 2,
          isCompleted: true,
          completedAt: _date(2026, 6, 17, 10),
        ),
      ];

      final analytics = WorkoutAnalyticsEngine.fromSessionsAndLogs(
        sessions,
        [],
        _date(2026, 6, 18),
      );

      expect(analytics.currentStreak, 2);
    });

    test('multiple workouts same day count as one streak day', () {
      final sessions = [
        _session(
          id: 1,
          isCompleted: true,
          completedAt: _date(2026, 6, 18, 9),
        ),
        _session(
          id: 2,
          isCompleted: true,
          completedAt: _date(2026, 6, 18, 18),
        ),
      ];

      final analytics = WorkoutAnalyticsEngine.fromSessionsAndLogs(
        sessions,
        [],
        _date(2026, 6, 18),
      );

      expect(analytics.currentStreak, 1);
    });

    test('orphan set logs are ignored', () {
      final sessions = [
        _session(id: 1, isCompleted: true),
      ];
      final logs = [
        SetLog(
          id: 99,
          sessionId: 999,
          exerciseId: 'ex_unknown',
          setNumber: 1,
          reps: 10,
          completed: true,
          completedAt: _date(2026, 6, 18),
        ),
      ];

      final analytics = WorkoutAnalyticsEngine.fromSessionsAndLogs(
        sessions,
        logs,
        _date(2026, 6, 18),
      );

      expect(analytics.totalSets, 0);
    });

    test('total duration sums completed session durations', () {
      final sessions = [
        _session(
          id: 1,
          isCompleted: true,
          completedAt: _date(2026, 6, 18),
          durationSeconds: 600,
        ),
        _session(
          id: 2,
          isCompleted: true,
          completedAt: _date(2026, 6, 17),
          durationSeconds: 300,
        ),
      ];

      final analytics = WorkoutAnalyticsEngine.fromSessionsAndLogs(
        sessions,
        [],
        _date(2026, 6, 18),
      );

      expect(analytics.totalDurationSeconds, 900);
    });

    test('total duration excludes incomplete sessions', () {
      final sessions = [
        _session(
          id: 1,
          isCompleted: true,
          completedAt: _date(2026, 6, 18),
          durationSeconds: 600,
        ),
        _session(
          id: 2,
          isCompleted: false,
          completedAt: null,
          durationSeconds: 300,
        ),
      ];

      final analytics = WorkoutAnalyticsEngine.fromSessionsAndLogs(
        sessions,
        [],
        _date(2026, 6, 18),
      );

      expect(analytics.totalDurationSeconds, 600);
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
    startedAt: completedAt ?? DateTime.now(),
    completedAt: completedAt,
    isCompleted: isCompleted,
    durationSeconds: durationSeconds,
    totalSetsCompleted: 3,
    setLogs: [],
  );
}

DateTime _date(int y, int m, int d, [int h = 0]) => DateTime(y, m, d, h);
