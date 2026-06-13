import 'package:isar/isar.dart';
import '../../../../core/data/isar_database.dart';
import '../../domain/models/set_log.dart';
import '../../domain/models/workout_session.dart';
import '../../domain/repositories/workout_repository.dart';
import '../models/set_log_entity.dart';
import '../models/workout_session_entity.dart';

class WorkoutRepositoryImpl implements WorkoutRepository {
  final Future<Isar> _isar;

  WorkoutRepositoryImpl({Future<Isar>? isar})
      : _isar = isar ?? IsarDatabase.instance;

  @override
  Future<WorkoutSession> startWorkout(int programId, int dayId) async {
    final isar = await _isar;
    final entity = WorkoutSessionEntity()
      ..programId = programId
      ..dayId = dayId
      ..startedAt = DateTime.now()
      ..isCompleted = false
      ..durationSeconds = 0
      ..totalSetsCompleted = 0;

    final id = await isar.writeTxn(() async {
      return isar.workoutSessionEntitys.put(entity);
    });

    return WorkoutSession(
      id: id,
      programId: programId,
      dayId: dayId,
      startedAt: entity.startedAt,
      isCompleted: false,
      durationSeconds: 0,
      totalSetsCompleted: 0,
      setLogs: [],
    );
  }

  @override
  Future<void> completeSet(SetLog setLog) async {
    final isar = await _isar;
    final entity = SetLogEntity()
      ..id = setLog.id
      ..sessionId = setLog.sessionId
      ..exerciseId = setLog.exerciseId
      ..setNumber = setLog.setNumber
      ..reps = setLog.reps
      ..weight = setLog.weight
      ..completed = setLog.completed
      ..completedAt = setLog.completedAt;

    await isar.writeTxn(() async {
      await isar.setLogEntitys.put(entity);
    });
  }

  @override
  Future<void> completeWorkout(int sessionId) async {
    final isar = await _isar;
    final now = DateTime.now();

    await isar.writeTxn(() async {
      final session = await isar.workoutSessionEntitys.get(sessionId);
      if (session == null) return;

      final setLogs = await isar.setLogEntitys
          .filter()
          .sessionIdEqualTo(sessionId)
          .findAll();

      final completedSets = setLogs.where((s) => s.completed).length;
      final duration = now.difference(session.startedAt).inSeconds;

      session.completedAt = now;
      session.isCompleted = true;
      session.durationSeconds = duration;
      session.totalSetsCompleted = completedSets;

      await isar.workoutSessionEntitys.put(session);
    });
  }

  @override
  Future<WorkoutSession?> getWorkoutSession(int sessionId) async {
    final isar = await _isar;
    final entity = await isar.workoutSessionEntitys.get(sessionId);
    if (entity == null) return null;

    final setLogEntities = await isar.setLogEntitys
        .filter()
        .sessionIdEqualTo(sessionId)
        .findAll();

    return _mapToDomain(entity, setLogEntities);
  }

  WorkoutSession _mapToDomain(
    WorkoutSessionEntity entity,
    List<SetLogEntity> setLogEntities,
  ) {
    return WorkoutSession(
      id: entity.id,
      programId: entity.programId,
      dayId: entity.dayId,
      startedAt: entity.startedAt,
      completedAt: entity.completedAt,
      isCompleted: entity.isCompleted,
      durationSeconds: entity.durationSeconds,
      totalSetsCompleted: entity.totalSetsCompleted,
      setLogs: setLogEntities.map(_mapSetLogToDomain).toList(),
    );
  }

  SetLog _mapSetLogToDomain(SetLogEntity entity) {
    return SetLog(
      id: entity.id,
      sessionId: entity.sessionId,
      exerciseId: entity.exerciseId,
      setNumber: entity.setNumber,
      reps: entity.reps,
      weight: entity.weight,
      completed: entity.completed,
      completedAt: entity.completedAt,
    );
  }
}
