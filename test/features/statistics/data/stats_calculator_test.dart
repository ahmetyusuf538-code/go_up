import 'package:flutter_test/flutter_test.dart';
import 'package:go_up/features/statistics/data/stats_calculator.dart';
import 'package:go_up/features/workout/domain/models/set_log.dart';
import 'package:go_up/features/workout/domain/models/workout_session.dart';

void main() {
  group('StatsCalculator', () {
    test('completionRate returns completed divided by total sessions', () {
      final sessions = [
        _session(id: 1, isCompleted: true),
        _session(id: 2, isCompleted: true),
        _session(id: 3, isCompleted: false),
      ];

      final stats = StatsCalculator.calculate(sessions, []);

      expect(stats.completionRate, 2 / 3);
    });

    test('completionRate is zero when no sessions', () {
      final stats = StatsCalculator.calculate([], []);
      expect(stats.completionRate, 0.0);
    });

    test('completionRate is zero when no completed sessions', () {
      final sessions = [
        _session(id: 1, isCompleted: false),
        _session(id: 2, isCompleted: false),
      ];

      final stats = StatsCalculator.calculate(sessions, []);

      expect(stats.completionRate, 0.0);
    });

    test('weekly progress does not assign logs to wrong session', () {
      final today = DateTime.now();
      final session1 = _session(
        id: 1,
        isCompleted: true,
        startedAt: today,
      );
      final session2 = _session(
        id: 2,
        isCompleted: true,
        startedAt: today.subtract(const Duration(days: 2)),
      );
      final logFromOtherSession = SetLog(
        id: 99,
        sessionId: 999,
        exerciseId: 'ex_unknown',
        setNumber: 1,
        reps: 10,
        completed: true,
        completedAt: today,
      );

      final stats = StatsCalculator.calculate(
        [session1, session2],
        [logFromOtherSession],
      );

      final todayProgress = stats.weeklyProgress.last;
      expect(todayProgress.exercisesCompleted, 0);
    });
  });
}

WorkoutSession _session({
  required int id,
  required bool isCompleted,
  DateTime? startedAt,
}) {
  return WorkoutSession(
    id: id,
    programId: 1,
    dayId: 1,
    startedAt: startedAt ?? DateTime.now(),
    isCompleted: isCompleted,
    durationSeconds: 600,
    totalSetsCompleted: 3,
    setLogs: [],
  );
}
