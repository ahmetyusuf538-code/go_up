import 'package:freezed_annotation/freezed_annotation.dart';
import 'program_exercise.dart';

part 'program_day.freezed.dart';

@freezed
class ProgramDay with _$ProgramDay {
  const factory ProgramDay({
    required int id,
    required int programId,
    required int dayNumber,
    required String focus,
    required bool isRestDay,
    required List<ProgramExercise> exercises,
  }) = _ProgramDay;
}
