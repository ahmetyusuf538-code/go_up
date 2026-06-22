import 'daily_summary.dart';
import 'exercise_usage.dart';
import 'monthly_summary.dart';

class WorkoutAnalytics {
  final int totalWorkouts;
  final int completedWorkouts;
  final double completionRate;
  final int currentStreak;
  final int longestStreak;
  final int totalSets;
  final int totalDurationSeconds;
  final Map<String, int> difficultyCounts;
  final List<ExerciseUsage> topExercises;
  final List<DailySummary> weeklyProgress;
  final List<DailySummary> monthlyHeatmap;
  final MonthlySummary thisMonth;
  final MonthlySummary lastMonth;

  const WorkoutAnalytics({
    required this.totalWorkouts,
    required this.completedWorkouts,
    required this.completionRate,
    required this.currentStreak,
    required this.longestStreak,
    required this.totalSets,
    required this.totalDurationSeconds,
    required this.difficultyCounts,
    required this.topExercises,
    required this.weeklyProgress,
    required this.monthlyHeatmap,
    required this.thisMonth,
    required this.lastMonth,
  });

  WorkoutAnalytics copyWith({
    int? totalWorkouts,
    int? completedWorkouts,
    double? completionRate,
    int? currentStreak,
    int? longestStreak,
    int? totalSets,
    int? totalDurationSeconds,
    Map<String, int>? difficultyCounts,
    List<ExerciseUsage>? topExercises,
    List<DailySummary>? weeklyProgress,
    List<DailySummary>? monthlyHeatmap,
    MonthlySummary? thisMonth,
    MonthlySummary? lastMonth,
  }) =>
      WorkoutAnalytics(
        totalWorkouts: totalWorkouts ?? this.totalWorkouts,
        completedWorkouts: completedWorkouts ?? this.completedWorkouts,
        completionRate: completionRate ?? this.completionRate,
        currentStreak: currentStreak ?? this.currentStreak,
        longestStreak: longestStreak ?? this.longestStreak,
        totalSets: totalSets ?? this.totalSets,
        totalDurationSeconds: totalDurationSeconds ?? this.totalDurationSeconds,
        difficultyCounts: difficultyCounts ?? this.difficultyCounts,
        topExercises: topExercises ?? this.topExercises,
        weeklyProgress: weeklyProgress ?? this.weeklyProgress,
        monthlyHeatmap: monthlyHeatmap ?? this.monthlyHeatmap,
        thisMonth: thisMonth ?? this.thisMonth,
        lastMonth: lastMonth ?? this.lastMonth,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is WorkoutAnalytics &&
          runtimeType == other.runtimeType &&
          totalWorkouts == other.totalWorkouts &&
          completedWorkouts == other.completedWorkouts &&
          completionRate == other.completionRate &&
          currentStreak == other.currentStreak &&
          longestStreak == other.longestStreak &&
          totalSets == other.totalSets &&
          totalDurationSeconds == other.totalDurationSeconds &&
          _mapEquals(difficultyCounts, other.difficultyCounts) &&
          _listEquals(topExercises, other.topExercises) &&
          _listEquals(weeklyProgress, other.weeklyProgress) &&
          _listEquals(monthlyHeatmap, other.monthlyHeatmap) &&
          thisMonth == other.thisMonth &&
          lastMonth == other.lastMonth;

  @override
  int get hashCode => Object.hash(
        totalWorkouts,
        completedWorkouts,
        completionRate,
        currentStreak,
        longestStreak,
        totalSets,
        totalDurationSeconds,
        Object.hashAllUnordered(
          difficultyCounts.entries.map((e) => (e.key, e.value)),
        ),
        Object.hashAll(topExercises),
        Object.hashAll(weeklyProgress),
        Object.hashAll(monthlyHeatmap),
        thisMonth,
        lastMonth,
      );
}

bool _mapEquals(Map<String, int> a, Map<String, int> b) {
  if (a.length != b.length) return false;
  for (final entry in a.entries) {
    if (b[entry.key] != entry.value) return false;
  }
  return true;
}

bool _listEquals<T>(List<T> a, List<T> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}
