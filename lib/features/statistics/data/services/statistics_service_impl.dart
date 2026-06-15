import '../../domain/models/workout_stats.dart';
import '../../domain/repositories/statistics_repository.dart';
import '../../domain/services/statistics_service.dart';
import '../../../workout/domain/models/workout_session.dart';

class StatisticsServiceImpl implements StatisticsService {
  final StatisticsRepository _repository;

  StatisticsServiceImpl({required StatisticsRepository repository})
      : _repository = repository;

  @override
  Future<WorkoutStats> getStats() async {
    final sessions = await _repository.getAllCompletedSessions();

    if (sessions.isEmpty) return const WorkoutStats();

    final now = DateTime.now();
    final weekStart = now.subtract(Duration(days: now.weekday - 1));
    final today = DateTime(now.year, now.month, now.day);

    int totalWorkouts = sessions.length;
    int thisWeekWorkouts = 0;
    int totalExercises = 0;
    int totalDurationSeconds = 0;
    final difficultyCounts = {'easy': 0, 'normal': 0, 'hard': 0};
    final exerciseCounts = <String, int>{};

    final last30Map = <DateTime, DailySummary>{};

    for (final s in sessions) {
      final sessionDate = _dateOnly(s.completedAt ?? s.startedAt);
      totalExercises += s.setLogs.length;
      totalDurationSeconds += s.durationSeconds;

      if (s.completedAt != null &&
          !s.completedAt!.isBefore(weekStart)) {
        thisWeekWorkouts++;
      }

      for (final log in s.setLogs) {
        final diff = log.difficulty;
        if (diff != null) {
          difficultyCounts[diff] =
              (difficultyCounts[diff] ?? 0) + 1;
        }
        final name = log.exerciseId;
        exerciseCounts[name] = (exerciseCounts[name] ?? 0) + 1;
      }

      final daysAgo = today.difference(sessionDate).inDays;
      if (daysAgo < 30) {
        final key = sessionDate;
        final existing = last30Map[key] ?? DailySummary(date: key);
        last30Map[key] = existing.copyWith(
          workoutCount: existing.workoutCount + 1,
          exerciseCount: existing.exerciseCount + s.setLogs.length,
          durationSeconds: existing.durationSeconds + s.durationSeconds,
        );
      }
    }

    final sortedExercises = exerciseCounts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final topExercises = sortedExercises
        .take(5)
        .map((e) => ExerciseUsage(exerciseId: e.key, count: e.value))
        .toList();

    final currentStreak = _computeStreak(sessions, today);

    final last30Days = _fillDailySummaries(last30Map, today, 30);
    final last7Map = <DateTime, DailySummary>{};
    for (final entry in last30Map.entries) {
      if (today.difference(entry.key).inDays < 7) {
        last7Map[entry.key] = entry.value;
      }
    }
    final last7Days = _fillDailySummaries(last7Map, today, 7);

    return WorkoutStats(
      totalWorkouts: totalWorkouts,
      thisWeekWorkouts: thisWeekWorkouts,
      currentStreak: currentStreak,
      totalExercises: totalExercises,
      totalDurationSeconds: totalDurationSeconds,
      difficultyCounts: difficultyCounts,
      topExercises: topExercises,
      last7Days: last7Days,
      last30Days: last30Days,
    );
  }

  @override
  Future<List<WorkoutSession>> getHistory({int limit = 20}) async {
    final sessions = await _repository.getAllCompletedSessions();
    sessions.sort((a, b) {
      final da = a.completedAt ?? a.startedAt;
      final db = b.completedAt ?? b.startedAt;
      return db.compareTo(da);
    });
    return sessions.take(limit).toList();
  }

  @override
  Future<int> getStreak() async {
    final sessions = await _repository.getAllCompletedSessions();
    final today = DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day);
    return _computeStreak(sessions, today);
  }

  int _computeStreak(List<WorkoutSession> sessions, DateTime today) {
    final workoutDays = <DateTime>{};
    for (final s in sessions) {
      workoutDays.add(_dateOnly(s.completedAt ?? s.startedAt));
    }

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

  List<DailySummary> _fillDailySummaries(
      Map<DateTime, DailySummary> data, DateTime today, int days) {
    final result = <DailySummary>[];
    for (var i = days - 1; i >= 0; i--) {
      final date = today.subtract(Duration(days: i));
      result.add(data[date] ?? DailySummary(date: date));
    }
    return result;
  }

  DateTime _dateOnly(DateTime dt) =>
      DateTime(dt.year, dt.month, dt.day);
}
