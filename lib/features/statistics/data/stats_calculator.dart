import '../domain/progress_stats.dart';
import '../../workout/domain/models/workout_session.dart';
import '../../workout/domain/models/set_log.dart';

class StatsCalculator {
  static ProgressStats calculate(
    List<WorkoutSession> sessions,
    List<SetLog> allLogs,
  ) {
    if (sessions.isEmpty) return ProgressStats.empty;

    final completed = sessions.where((s) => s.isCompleted).toList();
    if (completed.isEmpty) return ProgressStats.empty;

    final totalSessions = completed.length;

    final completedSessionIds = completed.map((s) => s.id).toSet();
    final relevantLogs =
        allLogs.where((l) => completedSessionIds.contains(l.sessionId)).toList();
    final totalExercises = relevantLogs.length;

    final totalMinutes =
        completed.fold<int>(0, (sum, s) => sum + (s.durationSeconds ~/ 60));

    final difficulties = relevantLogs
        .where((l) => l.difficulty != null)
        .map((l) => switch (l.difficulty) {
              'easy' => 1,
              'hard' => 3,
              _ => 2,
            });
    final avgDifficulty = difficulties.isNotEmpty
        ? difficulties.fold(0, (a, b) => a + b) / difficulties.length
        : 0.0;

    final dayNames = ['Pzt', 'Sal', 'Çar', 'Per', 'Cum', 'Cmt', 'Paz'];
    final dayCount = <int, int>{};
    for (final s in completed) {
      final dow = s.startedAt.weekday;
      dayCount[dow] = (dayCount[dow] ?? 0) + 1;
    }
    final bestDow = dayCount.isNotEmpty
        ? dayCount.entries.reduce((a, b) => a.value > b.value ? a : b).key
        : 1;
    final bestDay = dayNames[bestDow - 1];

    final freq = <String, int>{};
    for (final l in relevantLogs) {
      freq[l.exerciseId] = (freq[l.exerciseId] ?? 0) + 1;
    }

    final now = DateTime.now();
    final weekly = <DailyProgress>[];
    for (int i = 6; i >= 0; i--) {
      final date =
          DateTime(now.year, now.month, now.day).subtract(Duration(days: i));
      final nextDay = date.add(const Duration(days: 1));
      final daySessions = completed.where((s) =>
          !s.startedAt.isBefore(date) && s.startedAt.isBefore(nextDay));
      final dayExercises = relevantLogs.where((l) {
        final session = completed.firstWhere(
          (s) => s.id == l.sessionId,
          orElse: () => completed.first,
        );
        return !session.startedAt.isBefore(date) &&
            session.startedAt.isBefore(nextDay);
      }).length;
      weekly.add(DailyProgress(
        dayLabel: dayNames[date.weekday - 1],
        exercisesCompleted: dayExercises,
      ));
    }

    final completionRate = totalSessions > 0 ? 1.0 : 0.0;

    return ProgressStats(
      totalSessions: totalSessions,
      totalExercises: totalExercises,
      totalMinutes: totalMinutes,
      averageDifficulty: avgDifficulty,
      bestDay: bestDay,
      completionRate: completionRate,
      exerciseFrequency: freq,
      weeklyProgress: weekly,
    );
  }
}
