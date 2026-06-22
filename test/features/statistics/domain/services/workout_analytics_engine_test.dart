import 'package:flutter_test/flutter_test.dart';
import 'package:go_up/features/statistics/domain/models/exercise_usage.dart';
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

    test('longestStreak reports longest consecutive run', () {
      final sessions = [
        _session(id: 1, isCompleted: true, completedAt: _date(2026, 6, 18)),
        _session(id: 2, isCompleted: true, completedAt: _date(2026, 6, 17)),
        _session(id: 3, isCompleted: true, completedAt: _date(2026, 6, 15)),
      ];

      final analytics = WorkoutAnalyticsEngine.fromSessionsAndLogs(
        sessions,
        [],
        _date(2026, 6, 18),
      );

      expect(analytics.longestStreak, 2);
    });

    test('difficultyCounts and topExercises aggregate correctly', () {
      final sessions = [
        _session(id: 1, isCompleted: true, completedAt: _date(2026, 6, 18)),
      ];
      final logs = [
        SetLog(
          id: 1,
          sessionId: 1,
          exerciseId: 'ex_pushup',
          setNumber: 1,
          reps: 10,
          difficulty: 'normal',
          completed: true,
          completedAt: _date(2026, 6, 18),
        ),
        SetLog(
          id: 2,
          sessionId: 1,
          exerciseId: 'ex_pushup',
          setNumber: 2,
          reps: 10,
          difficulty: 'hard',
          completed: true,
          completedAt: _date(2026, 6, 18),
        ),
        SetLog(
          id: 3,
          sessionId: 1,
          exerciseId: 'ex_squat',
          setNumber: 1,
          reps: 10,
          difficulty: 'easy',
          completed: true,
          completedAt: _date(2026, 6, 18),
        ),
      ];

      final analytics = WorkoutAnalyticsEngine.fromSessionsAndLogs(
        sessions,
        logs,
        _date(2026, 6, 18),
      );

      expect(analytics.totalSets, 3);
      expect(analytics.difficultyCounts, {'easy': 1, 'normal': 1, 'hard': 1});
      expect(analytics.topExercises, const [
        ExerciseUsage(exerciseId: 'ex_pushup', count: 2),
        ExerciseUsage(exerciseId: 'ex_squat', count: 1),
      ]);
    });

    test('fromEvents produces same result as fromSessionsAndLogs', () {
      final now = _date(2026, 6, 18);
      final sessions = [
        _session(id: 1, isCompleted: true, completedAt: now, durationSeconds: 600),
      ];
      final logs = [
        SetLog(
          id: 1,
          sessionId: 1,
          exerciseId: 'ex_pushup',
          setNumber: 1,
          reps: 10,
          completed: true,
          completedAt: now,
        ),
      ];

      final fromSessions = WorkoutAnalyticsEngine.fromSessionsAndLogs(
        sessions,
        logs,
        now,
      );
      final events = <WorkoutEvent>[
        SetCompletedEvent(
          sessionId: 1,
          occurredAt: now,
          exerciseId: 'ex_pushup',
        ),
        SessionCompletedEvent(
          sessionId: 1,
          occurredAt: now,
          durationSeconds: 600,
        ),
      ];
      final fromEvents = WorkoutAnalyticsEngine.fromEvents(events, now);

      expect(fromEvents.totalWorkouts, fromSessions.totalWorkouts);
      expect(fromEvents.completedWorkouts, fromSessions.completedWorkouts);
      expect(fromEvents.totalSets, fromSessions.totalSets);
    });

    test('empty input returns default-empty analytics', () {
      final analytics = WorkoutAnalyticsEngine.fromSessionsAndLogs(
        [],
        [],
        _date(2026, 6, 18),
      );

      expect(analytics.totalWorkouts, 0);
      expect(analytics.completedWorkouts, 0);
      expect(analytics.completionRate, 0.0);
      expect(analytics.currentStreak, 0);
      expect(analytics.totalSets, 0);
      expect(analytics.totalDurationSeconds, 0);
    });

    test('current streak is 1 when yesterday had a workout but today does not', () {
      final sessions = [
        _session(id: 1, isCompleted: true, completedAt: _date(2026, 6, 17)),
      ];

      final analytics = WorkoutAnalyticsEngine.fromSessionsAndLogs(
        sessions,
        [],
        _date(2026, 6, 18),
      );

      expect(analytics.currentStreak, 1);
    });

    test('uncompleted set logs are not counted', () {
      final sessions = [
        _session(id: 1, isCompleted: true, completedAt: _date(2026, 6, 18)),
      ];
      final logs = [
        SetLog(
          id: 1,
          sessionId: 1,
          exerciseId: 'ex_pushup',
          setNumber: 1,
          reps: 10,
          difficulty: 'normal',
          completed: false,
          completedAt: _date(2026, 6, 18),
        ),
      ];

      final analytics = WorkoutAnalyticsEngine.fromSessionsAndLogs(
        sessions,
        logs,
        _date(2026, 6, 18),
      );

      expect(analytics.totalSets, 0);
      expect(analytics.difficultyCounts, {'easy': 0, 'normal': 0, 'hard': 0});
      expect(analytics.topExercises, isEmpty);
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
    startedAt: completedAt ?? _date(2026, 6, 18),
    completedAt: completedAt,
    isCompleted: isCompleted,
    durationSeconds: durationSeconds,
    totalSetsCompleted: 3,
    setLogs: [],
  );
}

DateTime _date(int y, int m, int d, [int h = 0]) => DateTime(y, m, d, h);
