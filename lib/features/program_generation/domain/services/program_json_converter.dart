import '../../../../core/domain/enums.dart';
import '../../../exercise_library/domain/models/exercise.dart';
import '../models/program.dart';
import '../models/program_day.dart';
import '../models/program_exercise.dart';

class ProgramJsonConverter {
  ProgramJsonConverter._();

  static Map<String, dynamic> toJson(Program program) => {
        'id': program.id,
        'name': program.name,
        'weeksDuration': program.weeksDuration,
        'daysPerWeek': program.daysPerWeek,
        'createdAt': program.createdAt.toIso8601String(),
        'status': program.status.name,
        'days': program.days.map(_dayToJson).toList(),
      };

  static Map<String, dynamic> _dayToJson(ProgramDay day) => {
        'id': day.id,
        'programId': day.programId,
        'dayNumber': day.dayNumber,
        'focus': day.focus,
        'isRestDay': day.isRestDay,
        'exercises': day.exercises.map(_exerciseToJson).toList(),
      };

  static Map<String, dynamic> _exerciseToJson(ProgramExercise pe) => {
        'id': pe.id,
        'dayId': pe.dayId,
        'exerciseId': pe.exercise.id,
        'exerciseName': pe.exercise.name,
        'order': pe.order,
        'sets': pe.sets,
        'reps': pe.reps,
        'restSeconds': pe.restSeconds,
        'notes': pe.notes,
        'phase': pe.phase,
      };

  static Program fromJson(Map<String, dynamic> json,
      Map<String, Exercise> exerciseLookup) {
    return Program(
      id: json['id'] as int,
      name: json['name'] as String,
      weeksDuration: json['weeksDuration'] as int,
      daysPerWeek: json['daysPerWeek'] as int,
      createdAt: DateTime.parse(json['createdAt'] as String),
      status: ProgramStatus.values.byName(json['status'] as String),
      days: (json['days'] as List<dynamic>)
          .map((d) => _dayFromJson(d as Map<String, dynamic>, exerciseLookup))
          .toList(),
    );
  }

  static ProgramDay _dayFromJson(Map<String, dynamic> json,
      Map<String, Exercise> exerciseLookup) {
    return ProgramDay(
      id: json['id'] as int,
      programId: json['programId'] as int,
      dayNumber: json['dayNumber'] as int,
      focus: json['focus'] as String,
      isRestDay: json['isRestDay'] as bool,
      exercises: (json['exercises'] as List<dynamic>)
          .map((e) =>
              _exerciseFromJson(e as Map<String, dynamic>, exerciseLookup))
          .toList(),
    );
  }

  static ProgramExercise _exerciseFromJson(Map<String, dynamic> json,
      Map<String, Exercise> exerciseLookup) {
    final exerciseId = json['exerciseId'] as String;
    final exercise = exerciseLookup[exerciseId] ??
        Exercise(
          id: exerciseId,
          name: json['exerciseName'] as String? ?? '',
          description: '',
          instructions: [],
          replacementExercises: [],
          category: ExerciseCategory.core,
          movementPattern: MovementPattern.core,
          isCompound: false,
          priority: 5,
          primaryMuscles: [],
          secondaryMuscles: [],
          equipment: EquipmentType.bodyweight,
          difficulty: DifficultyLevel.beginner,
          contraindications: [],
          images: const ExerciseImages(
          startPositionUrl: '',
          midPositionUrl: '',
          endPositionUrl: '',
        ),
        );

    return ProgramExercise(
      id: json['id'] as int,
      dayId: json['dayId'] as int,
      exercise: exercise,
      order: json['order'] as int,
      sets: json['sets'] as int,
      reps: json['reps'] as String,
      restSeconds: json['restSeconds'] as int,
      notes: json['notes'] as String?,
      phase: json['phase'] as String? ?? 'main',
    );
  }
}
