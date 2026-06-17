class ProgressStats {
  final int totalSessions;
  final int totalExercises;
  final int totalMinutes;
  final double averageDifficulty;
  final String bestDay;
  final double completionRate;
  final Map<String, int> exerciseFrequency;
  final List<DailyProgress> weeklyProgress;

  final int currentStreak;
  final int longestStreak;
  final List<MonthlyHeatPoint> monthlyHeatmap;
  final int thisMonthSessions;
  final int lastMonthSessions;
  final int thisMonthMinutes;
  final int lastMonthMinutes;

  const ProgressStats({
    required this.totalSessions,
    required this.totalExercises,
    required this.totalMinutes,
    required this.averageDifficulty,
    required this.bestDay,
    required this.completionRate,
    required this.exerciseFrequency,
    required this.weeklyProgress,
    required this.currentStreak,
    required this.longestStreak,
    required this.monthlyHeatmap,
    required this.thisMonthSessions,
    required this.lastMonthSessions,
    required this.thisMonthMinutes,
    required this.lastMonthMinutes,
  });

  static const empty = ProgressStats(
    totalSessions: 0,
    totalExercises: 0,
    totalMinutes: 0,
    averageDifficulty: 0,
    bestDay: '-',
    completionRate: 0,
    exerciseFrequency: {},
    weeklyProgress: [],
    currentStreak: 0,
    longestStreak: 0,
    monthlyHeatmap: [],
    thisMonthSessions: 0,
    lastMonthSessions: 0,
    thisMonthMinutes: 0,
    lastMonthMinutes: 0,
  );
}

class MonthlyHeatPoint {
  final DateTime date;
  final int exercisesCompleted;

  const MonthlyHeatPoint({
    required this.date,
    required this.exercisesCompleted,
  });
}

class DailyProgress {
  final String dayLabel;
  final int exercisesCompleted;

  const DailyProgress({
    required this.dayLabel,
    required this.exercisesCompleted,
  });
}
