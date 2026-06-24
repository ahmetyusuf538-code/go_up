import '../../../../core/data/json_store.dart';
import '../../../adaptation/data/repositories/adaptation_repository_io.dart';
import '../../../program_generation/data/repositories/recency_repository.dart';
import '../../domain/models/set_log.dart';
import '../../domain/models/workout_session.dart';
import '../../domain/repositories/workout_repository.dart';
import '../../presentation/models/workout_phase.dart';

class WorkoutRepositoryImpl implements WorkoutRepository {
  static const _sessions = 'workout_sessions';
  static const _setLogs = 'workout_set_logs';

  WorkoutRepositoryImpl({dynamic isar});

  @override
  Future<WorkoutSession> startWorkout(int programId, int dayId) async {
    final id = DateTime.now().millisecondsSinceEpoch;
    final session = WorkoutSession(
      id: id, programId: programId, dayId: dayId,
      startedAt: DateTime.now(), isCompleted: false,
      durationSeconds: 0, totalSetsCompleted: 0, setLogs: [],
      currentExerciseIndex: 0,
    );
    await JsonStore.put(_sessions, id, _sessionToJson(session));
    return session;
  }

  @override
  Future<void> completeSet(SetLog setLog) async {
    var id = DateTime.now().millisecondsSinceEpoch;
    while (await JsonStore.get(_setLogs, id) != null) {
      id++;
    }
    await JsonStore.put(_setLogs, id, _setLogToJson(setLog.copyWith(id: id)));
  }

  @override
  Future<void> completeExerciseSets({
    required int sessionId,
    required String exerciseId,
    required int reps,
    required String difficulty,
    required int setsCompleted,
  }) async {
    final now = DateTime.now();
    for (var i = 1; i <= setsCompleted; i++) {
      // `id` is recalculated by `completeSet`; 0 is just a placeholder.
      final setLog = SetLog(
        id: 0,
        sessionId: sessionId,
        exerciseId: exerciseId,
        setNumber: i,
        reps: reps,
        weight: null,
        difficulty: difficulty,
        completed: true,
        completedAt: now,
      );
      await completeSet(setLog);
    }
  }

  @override
  Future<void> completeWorkout(int sessionId) async {
    final json = await JsonStore.get(_sessions, sessionId);
    if (json == null) return;

    final logs = await JsonStore.getAll(_setLogs);
    final sessionLogs = logs.where((l) => l['sessionId'] == sessionId).toList();
    final completedSets = sessionLogs.where((l) => l['completed'] == true).length;
    final startedAt = DateTime.parse(json['startedAt'] as String);
    final duration = DateTime.now().difference(startedAt).inSeconds;

    final updated = Map<String, dynamic>.from(json);
    updated['isCompleted'] = true;
    updated['completedAt'] = DateTime.now().toIso8601String();
    updated['durationSeconds'] = duration;
    updated['totalSetsCompleted'] = completedSets;
    await JsonStore.put(_sessions, sessionId, updated);

    final adaptRepo = AdaptationRepositoryImpl();
    final exerciseIds = <String>{};
    for (final log in sessionLogs) {
      final diff = log['difficulty'] as String?;
      if (diff != null) {
        await adaptRepo.recordFeedback(log['exerciseId'] as String, diff);
      }
      if (log['completed'] == true) {
        exerciseIds.add(log['exerciseId'] as String);
      }
    }

    if (exerciseIds.isNotEmpty) {
      final tracker = await RecencyRepository.load();
      tracker.recordSession(exerciseIds.toList());
      await RecencyRepository.save(tracker);
    }
  }

  @override
  Future<void> saveWorkoutProgress(int sessionId, int exerciseIndex) async {
    final json = await JsonStore.get(_sessions, sessionId);
    if (json == null) return;
    final updated = Map<String, dynamic>.from(json);
    updated['currentExerciseIndex'] = exerciseIndex;
    await JsonStore.put(_sessions, sessionId, updated);
  }

  @override
  Future<void> saveWorkoutSnapshot(int sessionId, Map<String, dynamic> snapshot) async {
    final json = await JsonStore.get(_sessions, sessionId);
    if (json == null) return;

    final cleanedSnapshot = Map<String, dynamic>.from(snapshot)
      ..remove('lastSavedAt');
    final updated = Map<String, dynamic>.from(json)
      ..addAll(cleanedSnapshot)
      ..['lastSavedAt'] = DateTime.now().toIso8601String();

    await JsonStore.put(_sessions, sessionId, updated);
  }

  @override
  Future<WorkoutSession?> getWorkoutSession(int sessionId) async {
    final json = await JsonStore.get(_sessions, sessionId);
    if (json == null) return null;
    if (_parseDateTime(json['startedAt']) == null) return null;

    final logs = await JsonStore.getAll(_setLogs);
    final sessionLogs = logs.where((l) => l['sessionId'] == sessionId).toList();

    return _sessionFromJson(json, sessionLogs);
  }

  @override
  Future<List<WorkoutSession>> getSessionsByProgramId(int programId) async {
    final all = await JsonStore.getAll(_sessions);
    final matching =
        all.where((j) => j['programId'] == programId).toList();

    final allLogs = await JsonStore.getAll(_setLogs);
    final logMap = <int, List<Map<String, dynamic>>>{};
    for (final log in allLogs) {
      final sid = log['sessionId'] as int;
      logMap.putIfAbsent(sid, () => []).add(log);
    }

    return matching.map((j) {
      final id = j['id'] as int;
      final logs = logMap[id] ?? [];
      return _sessionFromJson(j, logs);
    }).toList();
  }

  DateTime? _parseDateTime(dynamic value) {
    if (value == null) return null;
    if (value is! String) return null;
    try {
      return DateTime.parse(value);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<WorkoutSession?> getResumableSession(
    int programId,
    int dayId, {
    DateTime? now,
  }) async {
    final reference = now ?? DateTime.now();
    final all = await JsonStore.getAll(_sessions);
    final candidates = all
        .where((j) =>
            j['programId'] == programId &&
            j['dayId'] == dayId &&
            j['isCompleted'] != true)
        .toList();
    if (candidates.isEmpty) return null;

    candidates.sort((a, b) {
      final da = _parseDateTime(a['lastSavedAt']) ?? _parseDateTime(a['startedAt']);
      final db = _parseDateTime(b['lastSavedAt']) ?? _parseDateTime(b['startedAt']);
      if (da == null || db == null) return 0;
      return db.compareTo(da);
    });

    final latest = candidates.first;
    final session = await getWorkoutSession(latest['id'] as int);
    if (session == null) return null;
    if (session.isAbandoned(reference)) return null;
    return session;
  }

  Map<String, dynamic> _sessionToJson(WorkoutSession s) => {
    'id': s.id, 'programId': s.programId, 'dayId': s.dayId,
    'startedAt': s.startedAt.toIso8601String(),
    'completedAt': s.completedAt?.toIso8601String(),
    'isCompleted': s.isCompleted, 'durationSeconds': s.durationSeconds,
    'totalSetsCompleted': s.totalSetsCompleted,
    'currentExerciseIndex': s.currentExerciseIndex,
    'currentPhase': s.currentPhase.name,
    'currentSet': s.currentSet,
    'preparationCountdown': s.preparationCountdown,
    'exerciseCountdown': s.exerciseCountdown,
    'restCountdown': s.restCountdown,
    'isPaused': s.isPaused,
    'phaseStartedAt': s.phaseStartedAt?.toIso8601String(),
    'activePhaseDurationSeconds': s.activePhaseDurationSeconds,
    'lastSavedAt': s.lastSavedAt?.toIso8601String(),
  };

  Map<String, dynamic> _setLogToJson(SetLog s) => {
    'id': s.id, 'sessionId': s.sessionId, 'exerciseId': s.exerciseId,
    'setNumber': s.setNumber, 'reps': s.reps, 'weight': s.weight,
    'difficulty': s.difficulty,
    'completed': s.completed, 'completedAt': s.completedAt.toIso8601String(),
  };

  WorkoutSession _sessionFromJson(Map<String, dynamic> j, List<Map<String, dynamic>> logs) => WorkoutSession(
    id: j['id'] as int, programId: j['programId'] as int, dayId: j['dayId'] as int,
    startedAt: DateTime.parse(j['startedAt'] as String),
    completedAt: j['completedAt'] != null ? DateTime.parse(j['completedAt'] as String) : null,
    isCompleted: j['isCompleted'] as bool,
    durationSeconds: j['durationSeconds'] as int,
    totalSetsCompleted: j['totalSetsCompleted'] as int,
    currentExerciseIndex: j['currentExerciseIndex'] as int? ?? 0,
    currentPhase: _phaseFromString(j['currentPhase'] as String?),
    currentSet: j['currentSet'] as int? ?? 1,
    preparationCountdown: j['preparationCountdown'] as int? ?? 5,
    exerciseCountdown: j['exerciseCountdown'] as int? ?? 0,
    restCountdown: j['restCountdown'] as int? ?? 30,
    isPaused: j['isPaused'] as bool? ?? false,
    phaseStartedAt: j['phaseStartedAt'] != null
        ? DateTime.parse(j['phaseStartedAt'] as String)
        : null,
    activePhaseDurationSeconds: j['activePhaseDurationSeconds'] as int? ?? 0,
    lastSavedAt: j['lastSavedAt'] != null ? DateTime.parse(j['lastSavedAt'] as String) : null,
    setLogs: logs.map((l) => _setLogFromJson(l)).toList(),
  );

  WorkoutPhase _phaseFromString(String? value) => WorkoutPhase.values.firstWhere(
    (p) => p.name == value,
    orElse: () => WorkoutPhase.preparation,
  );

  SetLog _setLogFromJson(Map<String, dynamic> j) => SetLog(
    id: j['id'] as int, sessionId: j['sessionId'] as int,
    exerciseId: j['exerciseId'] as String,
    setNumber: j['setNumber'] as int, reps: j['reps'] as int,
    weight: j['weight'] as double?,
    difficulty: j['difficulty'] as String?,
    completed: j['completed'] as bool,
    completedAt: DateTime.parse(j['completedAt'] as String),
  );
}
