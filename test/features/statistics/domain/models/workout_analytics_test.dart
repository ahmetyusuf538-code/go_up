import 'package:flutter_test/flutter_test.dart';
import 'package:go_up/features/statistics/domain/models/daily_summary.dart';
import 'package:go_up/features/statistics/domain/models/exercise_usage.dart';
import 'package:go_up/features/statistics/domain/models/monthly_summary.dart';
import 'package:go_up/features/statistics/domain/models/workout_analytics.dart';

void main() {
  test('WorkoutAnalytics supports copyWith', () {
    final analytics = WorkoutAnalytics(
      totalWorkouts: 2,
      completedWorkouts: 1,
      completionRate: 0.5,
      currentStreak: 1,
      longestStreak: 2,
      totalSets: 5,
      totalDurationSeconds: 600,
      difficultyCounts: const {'easy': 2, 'normal': 2, 'hard': 1},
      topExercises: const [ExerciseUsage(exerciseId: 'ex_1', count: 3)],
      weeklyProgress: [
        DailySummary(
          date: _date(2026, 6, 18),
          workoutCount: 1,
          exerciseCount: 3,
          durationSeconds: 300,
        ),
      ],
      monthlyHeatmap: [],
      thisMonth: const MonthlySummary(year: 2026, month: 6, sessions: 2, minutes: 10),
      lastMonth: const MonthlySummary(year: 2026, month: 5, sessions: 0, minutes: 0),
    );

    final updated = analytics.copyWith(currentStreak: 3);
    expect(updated.currentStreak, 3);
    expect(updated.totalWorkouts, 2);
  });
}

DateTime _date(int y, int m, int d) => DateTime(y, m, d);
