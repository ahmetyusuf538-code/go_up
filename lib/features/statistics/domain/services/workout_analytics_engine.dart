import 'dart:math';

import '../models/daily_summary.dart';
import '../models/exercise_usage.dart';
import '../models/monthly_summary.dart';
import '../models/workout_analytics.dart';
import '../../../workout/domain/models/set_log.dart';
import '../../../workout/domain/models/workout_session.dart';

abstract interface class WorkoutEvent {
  DateTime get occurredAt;
  int get sessionId;
}

class SetCompletedEvent implements WorkoutEvent {
  @override
  final int sessionId;
  @override
  final DateTime occurredAt;
  final String exerciseId;
  final String? difficulty;

  SetCompletedEvent({
    required this.sessionId,
    required this.occurredAt,
    required this.exerciseId,
    this.difficulty,
  });
}

class SessionStartedEvent implements WorkoutEvent {
  @override
  final int sessionId;
  @override
  final DateTime occurredAt;

  SessionStartedEvent({required this.sessionId, required this.occurredAt});
}

class SessionCompletedEvent implements WorkoutEvent {
  @override
  final int sessionId;
  @override
  final DateTime occurredAt;
  final int durationSeconds;

  SessionCompletedEvent({
    required this.sessionId,
    required this.occurredAt,
    required this.durationSeconds,
  });
}

class WorkoutAnalyticsEngine {
  static WorkoutAnalytics fromSessionsAndLogs(
    List<WorkoutSession> sessions,
    List<SetLog> logs,
    DateTime now,
  ) {
    final events = <WorkoutEvent>[];
    final sessionMap = {for (final s in sessions) s.id: s};

    for (final log in logs) {
      if (!log.completed) continue;
      if (!sessionMap.containsKey(log.sessionId)) continue;
      events.add(SetCompletedEvent(
        sessionId: log.sessionId,
        occurredAt: log.completedAt,
        exerciseId: log.exerciseId,
        difficulty: log.difficulty,
      ));
    }

    for (final s in sessions) {
      events.add(SessionStartedEvent(
        sessionId: s.id,
        occurredAt: s.startedAt,
      ));
    }

    for (final s in sessions.where((s) => s.isCompleted)) {
      events.add(SessionCompletedEvent(
        sessionId: s.id,
        occurredAt: s.completedAt ?? s.startedAt,
        durationSeconds: s.durationSeconds,
      ));
    }

    return fromEvents(events, now);
  }

  static int currentStreakFromCompletedSessions(
    List<WorkoutSession> sessions,
    DateTime now,
  ) {
    final today = DateTime(now.year, now.month, now.day);
    final workoutDays = <DateTime>{};
    for (final s in sessions.where((s) => s.isCompleted && s.completedAt != null)) {
      final d = s.completedAt!;
      workoutDays.add(DateTime(d.year, d.month, d.day));
    }
    return _computeCurrentStreak(workoutDays, today);
  }

  static WorkoutAnalytics fromEvents(
    List<WorkoutEvent> events,
    DateTime now,
  ) {
    final today = DateTime(now.year, now.month, now.day);
    final sessionMap = <int, _SessionAggregate>{};

    for (final event in events) {
      final agg = sessionMap.putIfAbsent(event.sessionId, () => _SessionAggregate());
      if (event is SetCompletedEvent) {
        agg.sets++;
        if (event.difficulty != null) {
          agg.difficultyCounts[event.difficulty!] =
              (agg.difficultyCounts[event.difficulty!] ?? 0) + 1;
        }
        agg.exerciseCounts[event.exerciseId] =
            (agg.exerciseCounts[event.exerciseId] ?? 0) + 1;
      } else if (event is SessionStartedEvent) {
        // Ensure an aggregate exists for every started session so that
        // completion rate is computed over total started workouts.
      } else if (event is SessionCompletedEvent) {
        agg.completed = true;
        agg.completedAt = event.occurredAt;
        agg.durationSeconds = event.durationSeconds;
      }
    }

    final totalWorkouts = sessionMap.length;
    final completedWorkouts = sessionMap.values.where((a) => a.completed).length;
    final completionRate = totalWorkouts == 0 ? 0.0 : completedWorkouts / totalWorkouts;

    int totalSets = 0;
    int totalDurationSeconds = 0;
    final difficultyCounts = {'easy': 0, 'normal': 0, 'hard': 0};
    final exerciseCounts = <String, int>{};
    final workoutDays = <DateTime>{};
    final dailyVolume = <DateTime, _DailyVolume>{};

    for (final entry in sessionMap.entries) {
      final agg = entry.value;
      totalSets += agg.sets;

      for (final diff in agg.difficultyCounts.entries) {
        difficultyCounts[diff.key] = (difficultyCounts[diff.key] ?? 0) + diff.value;
      }

      for (final ex in agg.exerciseCounts.entries) {
        exerciseCounts[ex.key] = (exerciseCounts[ex.key] ?? 0) + ex.value;
      }

      if (agg.completed) {
        final day = DateTime(agg.completedAt!.year, agg.completedAt!.month, agg.completedAt!.day);
        workoutDays.add(day);
        dailyVolume.putIfAbsent(day, () => _DailyVolume()).addSession(entry.key, agg.sets, agg.durationSeconds);
        totalDurationSeconds += agg.durationSeconds;
      }
    }

    final currentStreak = _computeCurrentStreak(workoutDays, today);
    final longestStreak = _computeLongestStreak(workoutDays);

    final sortedExercises = exerciseCounts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final topExercises = sortedExercises
        .take(5)
        .map((e) => ExerciseUsage(exerciseId: e.key, count: e.value))
        .toList();

    final weeklyProgress = _buildWeeklyProgress(dailyVolume, today);
    final monthlyHeatmap = _buildMonthlyHeatmap(dailyVolume, today);

    final thisMonth = _buildMonthlySummary(sessionMap, today.year, today.month);
    final lastMonthDate = DateTime(today.year, today.month - 1, 1);
    final lastMonth = _buildMonthlySummary(
      sessionMap,
      lastMonthDate.year,
      lastMonthDate.month,
    );

    return WorkoutAnalytics(
      totalWorkouts: totalWorkouts,
      completedWorkouts: completedWorkouts,
      completionRate: completionRate,
      currentStreak: currentStreak,
      longestStreak: longestStreak,
      totalSets: totalSets,
      totalDurationSeconds: totalDurationSeconds,
      difficultyCounts: difficultyCounts,
      topExercises: topExercises,
      weeklyProgress: weeklyProgress,
      monthlyHeatmap: monthlyHeatmap,
      thisMonth: thisMonth,
      lastMonth: lastMonth,
    );
  }

  static int _computeCurrentStreak(Set<DateTime> workoutDays, DateTime today) {
    var streak = 0;
    var check = today;
    while (workoutDays.contains(check)) {
      streak++;
      check = check.subtract(const Duration(days: 1));
    }
    if (streak == 0) {
      check = today.subtract(const Duration(days: 1));
      if (workoutDays.contains(check)) {
        streak = 1;
        check = check.subtract(const Duration(days: 1));
        while (workoutDays.contains(check)) {
          streak++;
          check = check.subtract(const Duration(days: 1));
        }
      }
    }
    return streak;
  }

  static int _computeLongestStreak(Set<DateTime> workoutDays) {
    if (workoutDays.isEmpty) return 0;
    final sorted = workoutDays.toList()..sort();
    var longest = 1;
    var current = 1;
    for (var i = 1; i < sorted.length; i++) {
      if (sorted[i].difference(sorted[i - 1]).inDays == 1) {
        current++;
      } else {
        longest = max(longest, current);
        current = 1;
      }
    }
    return max(longest, current);
  }

  static List<DailySummary> _buildWeeklyProgress(
    Map<DateTime, _DailyVolume> volume,
    DateTime today,
  ) {
    final result = <DailySummary>[];
    for (var i = 6; i >= 0; i--) {
      final date = today.subtract(Duration(days: i));
      final v = volume[date] ?? _DailyVolume();
      result.add(DailySummary(
        date: date,
        workoutCount: v.sessionIds.length,
        exerciseCount: v.sets,
        durationSeconds: v.durationSeconds,
      ));
    }
    return result;
  }

  static List<DailySummary> _buildMonthlyHeatmap(
    Map<DateTime, _DailyVolume> volume,
    DateTime today,
  ) {
    final result = <DailySummary>[];
    for (var i = 29; i >= 0; i--) {
      final date = today.subtract(Duration(days: i));
      final v = volume[date] ?? _DailyVolume();
      result.add(DailySummary(
        date: date,
        workoutCount: v.sessionIds.length,
        exerciseCount: v.sets,
        durationSeconds: v.durationSeconds,
      ));
    }
    return result;
  }

  static MonthlySummary _buildMonthlySummary(
    Map<int, _SessionAggregate> sessions,
    int year,
    int month,
  ) {
    var count = 0;
    var minutes = 0;
    for (final entry in sessions.entries.where((e) => e.value.completed)) {
      final d = entry.value.completedAt!;
      if (d.year == year && d.month == month) {
        count++;
        minutes += entry.value.durationSeconds ~/ 60;
      }
    }
    return MonthlySummary(year: year, month: month, sessions: count, minutes: minutes);
  }
}

class _SessionAggregate {
  bool completed = false;
  DateTime? completedAt;
  int sets = 0;
  int durationSeconds = 0;
  final Map<String, int> difficultyCounts = {};
  final Map<String, int> exerciseCounts = {};
}

class _DailyVolume {
  final Set<int> sessionIds = {};
  int sets = 0;
  int durationSeconds = 0;

  void addSession(int sessionId, int sets, int durationSeconds) {
    this.sets += sets;
    this.durationSeconds += durationSeconds;
    sessionIds.add(sessionId);
  }
}
