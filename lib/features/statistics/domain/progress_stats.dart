class ProgressStats {
  final int totalSessions;
  final int totalExercises;
  final int totalMinutes;
  final double averageDifficulty;
  final String bestDay;
  final double completionRate;
  final Map<String, int> exerciseFrequency;
  final List<DailyProgress> weeklyProgress;

  const ProgressStats({
    required this.totalSessions,
    required this.totalExercises,
    required this.totalMinutes,
    required this.averageDifficulty,
    required this.bestDay,
    required this.completionRate,
    required this.exerciseFrequency,
    required this.weeklyProgress,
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
  );
}

class DailyProgress {
  final String dayLabel;
  final int exercisesCompleted;

  const DailyProgress({
    required this.dayLabel,
    required this.exercisesCompleted,
  });
}
