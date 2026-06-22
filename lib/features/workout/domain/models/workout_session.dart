import 'package:freezed_annotation/freezed_annotation.dart';
import '../../presentation/models/workout_phase.dart';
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
    @Default(WorkoutPhase.preparation) WorkoutPhase currentPhase,
    @Default(1) int currentSet,
    @Default(5) int preparationCountdown,
    @Default(0) int exerciseCountdown,
    @Default(30) int restCountdown,
    @Default(false) bool isPaused,
    DateTime? phaseStartedAt,
    @Default(0) int activePhaseDurationSeconds,
    DateTime? lastSavedAt,
  }) = _WorkoutSession;

  const WorkoutSession._();

  bool isAbandoned(DateTime now, {Duration ttl = const Duration(hours: 24)}) {
    final saved = lastSavedAt ?? startedAt;
    return now.difference(saved) > ttl;
  }
}
