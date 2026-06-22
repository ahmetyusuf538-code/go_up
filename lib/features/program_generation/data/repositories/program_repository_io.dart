import '../../../../core/data/json_store.dart';
import '../../../../core/domain/enums.dart';
import '../../../adaptation/data/repositories/adaptation_repository_io.dart';
import '../../../exercise_library/data/repositories/exercise_repository_io.dart';
import '../../../exercise_library/domain/models/exercise.dart';
import '../../../exercise_library/domain/repositories/exercise_repository.dart';
import '../../domain/models/program.dart';
import '../../domain/models/program_day.dart';
import '../../domain/models/program_exercise.dart';
import '../../domain/repositories/program_repository.dart';
import 'program_memory_repository_io.dart';

class ProgramRepositoryImpl implements ProgramRepository {
  static const _collection = 'programs';

  final ExerciseRepository _exerciseRepository;

  ProgramRepositoryImpl({ExerciseRepository? exerciseRepository})
      : _exerciseRepository = exerciseRepository ?? ExerciseRepositoryImpl();

  @override
  Future<Program?> getActiveProgram() async {
    final items = await JsonStore.getAll(_collection);
    for (final json in items) {
      final statusStr = json['status'] as String?;
      final isActive =
          statusStr == 'active' || json['isActive'] == true;
      if (isActive) {
        return await _fromJson(json);
      }
    }
    return null;
  }

  @override
  Future<Program?> getProgramById(int id) async {
    final json = await JsonStore.get(_collection, id);
    if (json == null) return null;
    return await _fromJson(json);
  }

  @override
  Future<List<Program>> getAllPrograms() async {
    final items = await JsonStore.getAll(_collection);
    final programs = <Program>[];
    for (final json in items) {
      programs.add(await _fromJson(json));
    }
    return programs;
  }

  @override
  Future<void> saveProgram(Program program) async {
    final items = await JsonStore.getAll(_collection);
    for (final item in items) {
      final statusStr = item['status'] as String?;
      final isActive =
          statusStr == 'active' || item['isActive'] == true;
      if (isActive) {
        final m = Map<String, dynamic>.from(item);
        m['status'] = 'archived';
        m['completedAt'] = DateTime.now().toIso8601String();
        await JsonStore.put(_collection, m['id'], m);
      }
    }

    final json = _toJson(program);
    json['id'] = DateTime.now().millisecondsSinceEpoch;
    json['status'] = 'active';
    await JsonStore.put(_collection, json['id'], json);

    final newProgramId = json['id'] as int;
    final adaptRepo = AdaptationRepositoryImpl();
    for (final day in program.days.where((d) => !d.isRestDay)) {
      for (final pe in day.exercises.where((e) => e.phase == 'main')) {
        await adaptRepo.recordUsage(pe.exercise.id, newProgramId);
      }
    }

    final memoryRepo = ProgramMemoryRepository();
    await memoryRepo.recordCompletion();
  }

  @override
  Future<void> archiveProgram(int id) async {
    final json = await JsonStore.get(_collection, id);
    if (json == null) return;
    final updated = Map<String, dynamic>.from(json);
    updated['status'] = 'archived';
    await JsonStore.put(_collection, id, updated);
  }

  @override
  Future<void> deleteProgram(int id) async {
    await JsonStore.delete(_collection, id.toString());
  }

  Map<String, dynamic> _toJson(Program p) => {
        'id': p.id,
        'name': p.name,
        'weeksDuration': p.weeksDuration,
        'daysPerWeek': p.daysPerWeek,
        'createdAt': p.createdAt.toIso8601String(),
        'status': p.status.name,
        'completedAt': p.completedAt?.toIso8601String(),
        'days': p.days.map((d) => _dayToJson(d)).toList(),
      };

  Map<String, dynamic> _dayToJson(ProgramDay d) => {
        'id': d.id,
        'programId': d.programId,
        'dayNumber': d.dayNumber,
        'focus': d.focus,
        'isRestDay': d.isRestDay,
        'exercises': d.exercises.map((e) => _exToJson(e)).toList(),
      };

  Map<String, dynamic> _exToJson(ProgramExercise e) => {
        'id': e.id,
        'dayId': e.dayId,
        'exerciseId': e.exercise.id,
        'exerciseName': e.exercise.name,
        'order': e.order,
        'sets': e.sets,
        'reps': e.reps,
        'restSeconds': e.restSeconds,
        'notes': e.notes,
        'phase': e.phase,
      };

  Future<Program> _fromJson(Map<String, dynamic> j) async {
    final allExercises = await _exerciseRepository.getAllExercises();
    final exerciseMap = <String, Exercise>{
      for (final e in allExercises) e.id: e,
    };

    final days = <ProgramDay>[];
    for (final d in (j['days'] as List<dynamic>? ?? [])) {
      final dm = d as Map<String, dynamic>;
      final exs = <ProgramExercise>[];
      for (final e in (dm['exercises'] as List<dynamic>? ?? [])) {
        final em = e as Map<String, dynamic>;
        final exercise = exerciseMap[em['exerciseId'] as String];
        exs.add(ProgramExercise(
          id: em['id'] as int,
          dayId: em['dayId'] as int,
          exercise: exercise ??
              ExerciseStub(
                id: em['exerciseId'] as String,
                name: em['exerciseName'] as String?,
              ),
          order: em['order'] as int,
          sets: em['sets'] as int,
          reps: em['reps'] as String,
          restSeconds: em['restSeconds'] as int,
          notes: em['notes'] as String?,
          phase: em['phase'] as String? ?? 'main',
        ));
      }
      days.add(ProgramDay(
        id: dm['id'] as int,
        programId: dm['programId'] as int,
        dayNumber: dm['dayNumber'] as int,
        focus: dm['focus'] as String,
        isRestDay: dm['isRestDay'] as bool,
        exercises: exs,
      ));
    }

    final statusStr = j['status'] as String?;
    final status = statusStr != null
        ? ProgramStatus.values.byName(statusStr)
        : (j['isActive'] == true
            ? ProgramStatus.active
            : ProgramStatus.completed);

    return Program(
      id: j['id'] as int,
      name: j['name'] as String,
      weeksDuration: j['weeksDuration'] as int,
      daysPerWeek: j['daysPerWeek'] as int,
      createdAt: DateTime.parse(j['createdAt'] as String),
      status: status,
      completedAt: j['completedAt'] != null
          ? DateTime.parse(j['completedAt'] as String)
          : null,
      days: days,
    );
  }
}

class ExerciseStub implements Exercise {
  @override final String id;
  final String _name;
  ExerciseStub({required this.id, String? name}) : _name = name ?? id;

  @override String get name => _name;
  @override String get description => '';
  @override List<String> get instructions => [];
  @override ExerciseCategory get category => ExerciseCategory.core;
  @override MovementPattern get movementPattern => MovementPattern.core;
  @override bool get isCompound => false;
  @override int get priority => 3;
  @override List<MuscleGroup> get primaryMuscles => [];
  @override List<MuscleGroup> get secondaryMuscles => [];
  @override EquipmentType get equipment => EquipmentType.bodyweight;
  @override DifficultyLevel get difficulty => DifficultyLevel.beginner;
  @override List<BodyPart> get contraindications => [];
  @override List<String> get replacementExercises => [];
  @override ExerciseImages get images => const ExerciseImages(startPositionUrl: '', midPositionUrl: '', endPositionUrl: '');
  @override double get caloriePerMinute => 0;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
