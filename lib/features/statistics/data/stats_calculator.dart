import 'dart:math';

import '../domain/progress_stats.dart';
import '../../workout/domain/models/workout_session.dart';
import '../../workout/domain/models/set_log.dart';

class StatsCalculator {
  static ProgressStats calculate(
    List<WorkoutSession> sessions,
    List<SetLog> allLogs, {
    DateTime? now,
  }) {
    if (sessions.isEmpty) return ProgressStats.empty;

    final completed = sessions.where((s) => s.isCompleted).toList();
    if (completed.isEmpty) return ProgressStats.empty;

    final referenceDate = now ?? DateTime.now();

    final totalSessions = completed.length;

    final completedSessionIds = completed.map((s) => s.id).toSet();
    final relevantLogs = allLogs
        .where((l) => l.completed && completedSessionIds.contains(l.sessionId))
        .toList();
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

    final weekly = <DailyProgress>[];
    for (int i = 6; i >= 0; i--) {
      final date =
          DateTime(referenceDate.year, referenceDate.month, referenceDate.day)
              .subtract(Duration(days: i));
      final nextDay = date.add(const Duration(days: 1));
      final dayExercises = relevantLogs.where((l) {
        final session = completed.cast<WorkoutSession?>().firstWhere(
          (s) => s!.id == l.sessionId,
          orElse: () => null,
        );
        if (session == null) return false;
        return !session.startedAt.isBefore(date) &&
            session.startedAt.isBefore(nextDay);
      }).length;
      weekly.add(DailyProgress(
        dayLabel: dayNames[date.weekday - 1],
        exercisesCompleted: dayExercises,
      ));
    }

    final completionRate =
        sessions.isEmpty ? 0.0 : completed.length / sessions.length;

    final currentStreak = _calculateCurrentStreak(completed, referenceDate);
    final longestStreak = _calculateLongestStreak(completed);
    final heatmap = _buildMonthlyHeatmap(completed, relevantLogs, referenceDate);
    final thisMonthSessions =
        _countMonthSessions(completed, referenceDate.year, referenceDate.month);
    final lastMonthDate =
        DateTime(referenceDate.year, referenceDate.month - 1, 1);
    final lastMonthSessions =
        _countMonthSessions(completed, lastMonthDate.year, lastMonthDate.month);
    final thisMonthMinutes =
        _countMonthMinutes(completed, referenceDate.year, referenceDate.month);
    final lastMonthMinutes =
        _countMonthMinutes(completed, lastMonthDate.year, lastMonthDate.month);

    return ProgressStats(
      totalSessions: totalSessions,
      totalExercises: totalExercises,
      totalMinutes: totalMinutes,
      averageDifficulty: avgDifficulty,
      bestDay: bestDay,
      completionRate: completionRate,
      exerciseFrequency: freq,
      weeklyProgress: weekly,
      currentStreak: currentStreak,
      longestStreak: longestStreak,
      monthlyHeatmap: heatmap,
      thisMonthSessions: thisMonthSessions,
      lastMonthSessions: lastMonthSessions,
      thisMonthMinutes: thisMonthMinutes,
      lastMonthMinutes: lastMonthMinutes,
    );
  }

  static int _calculateCurrentStreak(
      List<WorkoutSession> sessions, DateTime referenceDate) {
    if (sessions.isEmpty) return 0;

    final workoutDates = sessions
        .map((s) => DateTime(s.startedAt.year, s.startedAt.month, s.startedAt.day))
        .toSet()
        .toList()
      ..sort((a, b) => b.compareTo(a));

    final today = DateTime(referenceDate.year, referenceDate.month, referenceDate.day);
    var streak = 0;
    var checkDate = today;

    for (final date in workoutDates) {
      if (date == checkDate) {
        streak++;
        checkDate = checkDate.subtract(const Duration(days: 1));
      } else if (date.isBefore(checkDate)) {
        break;
      }
    }
    return streak;
  }

  static int _calculateLongestStreak(List<WorkoutSession> sessions) {
    if (sessions.isEmpty) return 0;

    final dates = sessions
        .map((s) => DateTime(s.startedAt.year, s.startedAt.month, s.startedAt.day))
        .toSet()
        .toList()
      ..sort();

    var longest = 0;
    var current = 1;
    for (int i = 1; i < dates.length; i++) {
      if (dates[i].difference(dates[i - 1]).inDays == 1) {
        current++;
      } else {
        longest = max(longest, current);
        current = 1;
      }
    }
    return max(longest, current);
  }

  static List<MonthlyHeatPoint> _buildMonthlyHeatmap(
      List<WorkoutSession> completed, List<SetLog> relevantLogs, DateTime referenceDate) {
    final days = List.generate(
        30,
        (i) => DateTime(referenceDate.year, referenceDate.month, referenceDate.day)
            .subtract(Duration(days: 29 - i)));

    final sessionMap = <int, WorkoutSession>{};
    for (final s in completed) {
      sessionMap[s.id] = s;
    }

    return days.map((day) {
      final logsOnDay = relevantLogs.where((l) {
        final session = sessionMap[l.sessionId];
        if (session == null) return false;
        final sessionDate = DateTime(
            session.startedAt.year, session.startedAt.month, session.startedAt.day);
        return sessionDate == day;
      }).length;
      return MonthlyHeatPoint(date: day, exercisesCompleted: logsOnDay);
    }).toList();
  }

  static int _countMonthSessions(
      List<WorkoutSession> sessions, int year, int month) {
    return sessions.where((s) {
      final d = s.startedAt;
      return d.year == year && d.month == month;
    }).length;
  }

  static int _countMonthMinutes(
      List<WorkoutSession> sessions, int year, int month) {
    return sessions
        .where((s) {
          final d = s.startedAt;
          return d.year == year && d.month == month;
        })
        .fold<int>(0, (sum, s) => sum + (s.durationSeconds ~/ 60));
  }
}
