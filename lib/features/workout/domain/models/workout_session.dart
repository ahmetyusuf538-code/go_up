import 'package:freezed_annotation/freezed_annotation.dart';
import 'set_log.dart';

part 'workout_session.freezed.dart';

@freezed
class WorkoutSession with _$WorkoutSession {
  const factory WorkoutSession({
    required int id,
    required int programId,
    required int dayId,
    required DateTime startedAt,
    DateTime? completedAt,
    required bool isCompleted,
    required int durationSeconds,
    required int totalSetsCompleted,
    required List<SetLog> setLogs,
    @Default(0) int currentExerciseIndex,
  }) = _WorkoutSession;
}
