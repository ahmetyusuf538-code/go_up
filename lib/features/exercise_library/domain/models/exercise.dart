import 'package:freezed_annotation/freezed_annotation.dart';
import '../../../../core/domain/enums.dart';

part 'exercise.freezed.dart';

@freezed
class Exercise with _$Exercise {
  const factory Exercise({
    required String id,
    required String name,
    required String description,
    required List<String> instructions,
    required ExerciseCategory category,
    required MovementPattern movementPattern,
    required bool isCompound,
    required int priority,
    required List<MuscleGroup> primaryMuscles,
    required List<MuscleGroup> secondaryMuscles,
    required EquipmentType equipment,
    required DifficultyLevel difficulty,
    required List<BodyPart> contraindications,
    required List<String> replacementExercises,
    required ExerciseImages images,
    @Default(4.0) double caloriePerMinute,
    @Default(ExerciseType.reps) ExerciseType exerciseType,
    int? durationSeconds,
  }) = _Exercise;

  const Exercise._();

  String get localAssetPath => 'assets/exercises/images/$id.png';
}

@freezed
class ExerciseImages with _$ExerciseImages {
  const factory ExerciseImages({
    required String startPositionUrl,
    required String midPositionUrl,
    required String endPositionUrl,
  }) = _ExerciseImages;
}
