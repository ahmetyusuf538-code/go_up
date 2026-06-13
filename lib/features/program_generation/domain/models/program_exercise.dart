import 'package:freezed_annotation/freezed_annotation.dart';
import '../../../exercise_library/domain/models/exercise.dart';

part 'program_exercise.freezed.dart';

@freezed
class ProgramExercise with _$ProgramExercise {
  const factory ProgramExercise({
    required int id,
    required int dayId,
    required Exercise exercise,
    required int order,
    required int sets,
    required String reps,
    required int restSeconds,
    String? notes,
    @Default('main') String phase,
  }) = _ProgramExercise;
}
