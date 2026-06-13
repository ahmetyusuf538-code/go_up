import 'package:isar/isar.dart';
import '../../../../core/data/isar_database.dart';
import '../../../exercise_library/domain/models/exercise.dart';
import '../../../exercise_library/domain/repositories/exercise_repository.dart';
import '../models/program_day_entity.dart';
import '../models/program_entity.dart';
import '../models/program_exercise_entity.dart';
import '../../domain/models/program.dart';
import '../../domain/models/program_day.dart';
import '../../domain/models/program_exercise.dart';
import '../../domain/repositories/program_repository.dart';

class ProgramRepositoryImpl implements ProgramRepository {
  final ExerciseRepository _exerciseRepository;

  ProgramRepositoryImpl({required ExerciseRepository exerciseRepository})
      : _exerciseRepository = exerciseRepository;

  @override
  Future<Program?> getActiveProgram() async {
    try {
      final isar = await IsarDatabase.instance;
    final programEntity = await isar.programEntitys
        .filter()
        .isActiveEqualTo(true)
        .findFirst();
    if (programEntity == null) return null;

    final dayEntities = await isar.programDayEntitys
        .filter()
        .programIdEqualTo(programEntity.id)
        .sortByDayNumber()
        .findAll();

    final days = await Future.wait(dayEntities.map((dayEntity) async {
      final exerciseEntities = await isar.programExerciseEntitys
          .filter()
          .dayIdEqualTo(dayEntity.id)
          .sortByOrder()
          .findAll();

      final exercises = await Future.wait(
        exerciseEntities.map((e) async {
          final exercise = await _exerciseRepository.getExerciseById(e.exerciseId);
          if (exercise == null) {
            throw Exception('Exercise not found: ${e.exerciseId}');
          }
          return _mapExerciseToDomain(e, exercise);
        }).toList(),
      );

      return _mapDayToDomain(dayEntity, exercises);
    }).toList());

    return _mapProgramToDomain(programEntity, days);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> saveProgram(Program program) async {
    try {
    final isar = await IsarDatabase.instance;
    await isar.writeTxn(() async {
      // Deactivate old program
      final oldProgram = await isar.programEntitys
          .filter()
          .isActiveEqualTo(true)
          .findFirst();
      if (oldProgram != null) {
        oldProgram.isActive = false;
        await isar.programEntitys.put(oldProgram);
      }

      // Save program
      final programEntity = _mapProgramToEntity(program);
      final programId = await isar.programEntitys.put(programEntity);

      // Save days and exercises
      for (final day in program.days) {
        final dayEntity = _mapDayToEntity(day, programId);
        final dayId = await isar.programDayEntitys.put(dayEntity);

        for (final exercise in day.exercises) {
          final exerciseEntity = _mapExerciseToEntity(exercise, dayId);
          await isar.programExerciseEntitys.put(exerciseEntity);
        }
      }
    });
    } catch (_) {}
  }

  @override
  Future<void> deleteProgram(int id) async {
    final isar = await IsarDatabase.instance;
    await isar.writeTxn(() async {
      final days = await isar.programDayEntitys
          .filter()
          .programIdEqualTo(id)
          .findAll();

      for (final day in days) {
        await isar.programExerciseEntitys
            .filter()
            .dayIdEqualTo(day.id)
            .deleteAll();
      }

      await isar.programDayEntitys
          .filter()
          .programIdEqualTo(id)
          .deleteAll();

      await isar.programEntitys.delete(id);
    });
  }

  Program _mapProgramToDomain(ProgramEntity e, List<ProgramDay> days) {
    return Program(
      id: e.id,
      name: e.name,
      weeksDuration: e.weeksDuration,
      daysPerWeek: e.daysPerWeek,
      days: days,
      createdAt: e.createdAt,
      isActive: e.isActive,
    );
  }

  ProgramEntity _mapProgramToEntity(Program p) {
    return ProgramEntity()
      ..id = p.id
      ..name = p.name
      ..weeksDuration = p.weeksDuration
      ..daysPerWeek = p.daysPerWeek
      ..createdAt = p.createdAt
      ..isActive = p.isActive;
  }

  ProgramDay _mapDayToDomain(ProgramDayEntity e, List<ProgramExercise> exercises) {
    return ProgramDay(
      id: e.id,
      programId: e.programId,
      dayNumber: e.dayNumber,
      focus: e.focus,
      isRestDay: e.isRestDay,
      exercises: exercises,
    );
  }

  ProgramDayEntity _mapDayToEntity(ProgramDay d, int programId) {
    return ProgramDayEntity()
      ..id = d.id
      ..programId = programId
      ..dayNumber = d.dayNumber
      ..focus = d.focus
      ..isRestDay = d.isRestDay;
  }

  ProgramExercise _mapExerciseToDomain(
    ProgramExerciseEntity e,
    Exercise exercise,
  ) {
    return ProgramExercise(
      id: e.id,
      dayId: e.dayId,
      exercise: exercise,
      order: e.order,
      sets: e.sets,
      reps: e.reps,
      restSeconds: e.restSeconds,
      notes: e.notes,
    );
  }

  ProgramExerciseEntity _mapExerciseToEntity(
    ProgramExercise e,
    int dayId,
  ) {
    return ProgramExerciseEntity()
      ..id = e.id
      ..dayId = dayId
      ..exerciseId = e.exercise.id
      ..order = e.order
      ..sets = e.sets
      ..reps = e.reps
      ..restSeconds = e.restSeconds
      ..notes = e.notes;
  }
}
