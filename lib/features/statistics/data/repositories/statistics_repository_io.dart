import '../../../../../core/data/json_store.dart';
import '../../../workout/domain/models/set_log.dart';
import '../../../workout/domain/models/workout_session.dart';
import '../../domain/repositories/statistics_repository.dart';

class StatisticsRepositoryImpl implements StatisticsRepository {
  static const _sessions = 'workout_sessions';
  static const _setLogs = 'workout_set_logs';

  @override
  Future<List<WorkoutSession>> getAllSessions() async {
    final all = await JsonStore.getAll(_sessions);
    final allLogs = await JsonStore.getAll(_setLogs);
    final logMap = <int, List<Map<String, dynamic>>>{};
    for (final log in allLogs) {
      final sid = log['sessionId'] as int;
      logMap.putIfAbsent(sid, () => []).add(log);
    }
    return all.map((j) {
      final id = j['id'] as int;
      return _sessionFromJson(j, logMap[id] ?? []);
    }).toList();
  }

  @override
  Future<List<WorkoutSession>> getAllCompletedSessions() async {
    final all = await JsonStore.getAll(_sessions);
    final completed = all.where((j) => j['isCompleted'] == true).toList();

    final allLogs = await JsonStore.getAll(_setLogs);
    final logMap = <int, List<Map<String, dynamic>>>{};
    for (final log in allLogs) {
      final sid = log['sessionId'] as int;
      logMap.putIfAbsent(sid, () => []).add(log);
    }

    return completed.map((j) {
      final id = j['id'] as int;
      final logs = logMap[id] ?? [];
      return _sessionFromJson(j, logs);
    }).toList();
  }

  @override
  Future<List<SetLog>> getAllSetLogs() async {
    final all = await JsonStore.getAll(_setLogs);
    return all.map(_setLogFromJson).toList();
  }

  WorkoutSession _sessionFromJson(
      Map<String, dynamic> j, List<Map<String, dynamic>> logs) {
    return WorkoutSession(
      id: j['id'] as int,
      programId: j['programId'] as int,
      dayId: j['dayId'] as int,
      startedAt: DateTime.parse(j['startedAt'] as String),
      completedAt: j['completedAt'] != null
          ? DateTime.parse(j['completedAt'] as String)
          : null,
      isCompleted: j['isCompleted'] as bool,
      durationSeconds: j['durationSeconds'] as int,
      totalSetsCompleted: j['totalSetsCompleted'] as int,
      setLogs: logs.map(_setLogFromJson).toList(),
    );
  }

  SetLog _setLogFromJson(Map<String, dynamic> j) => SetLog(
        id: j['id'] as int,
        sessionId: j['sessionId'] as int,
        exerciseId: j['exerciseId'] as String,
        setNumber: j['setNumber'] as int,
        reps: j['reps'] as int,
        weight: j['weight'] as double?,
        difficulty: j['difficulty'] as String?,
        completed: j['completed'] as bool,
        completedAt: DateTime.parse(j['completedAt'] as String),
      );
}
