enum WorkoutPhase { preparation, exercise, rest, completed, finished }

const int defaultRestSeconds = 30;

class SetState {
  final int currentSet;
  final int totalSets;
  final bool isTimed;
  final int targetSeconds;
  final int targetReps;

  const SetState({
    required this.currentSet,
    required this.totalSets,
    required this.isTimed,
    this.targetSeconds = 30,
    this.targetReps = 12,
  });

  bool get isLastSet => currentSet >= totalSets;

  SetState copyWith({int? currentSet}) => SetState(
        currentSet: currentSet ?? this.currentSet,
        totalSets: totalSets,
        isTimed: isTimed,
        targetSeconds: targetSeconds,
        targetReps: targetReps,
      );
}

class WorkoutState {
  final WorkoutPhase phase;
  final int preparationCountdown;
  final int exerciseCountdown;
  final int restCountdown;
  final SetState setState;
  final int currentExerciseIndex;
  final int totalExercises;
  final String currentExerciseName;
  final String currentExerciseId;
  final String? nextExerciseName;
  final String? nextExerciseId;

  const WorkoutState({
    this.phase = WorkoutPhase.preparation,
    this.preparationCountdown = 5,
    this.exerciseCountdown = 0,
    this.restCountdown = defaultRestSeconds,
    required this.setState,
    required this.currentExerciseIndex,
    required this.totalExercises,
    required this.currentExerciseName,
    required this.currentExerciseId,
    this.nextExerciseName,
    this.nextExerciseId,
  });

  bool get isLastExercise => currentExerciseIndex >= totalExercises - 1;

  WorkoutState copyWith({
    WorkoutPhase? phase,
    int? preparationCountdown,
    int? exerciseCountdown,
    int? restCountdown,
    SetState? setState,
    int? currentExerciseIndex,
    String? currentExerciseName,
    String? currentExerciseId,
    String? nextExerciseName,
    String? nextExerciseId,
  }) {
    return WorkoutState(
      phase: phase ?? this.phase,
      preparationCountdown: preparationCountdown ?? this.preparationCountdown,
      exerciseCountdown: exerciseCountdown ?? this.exerciseCountdown,
      restCountdown: restCountdown ?? this.restCountdown,
      setState: setState ?? this.setState,
      currentExerciseIndex: currentExerciseIndex ?? this.currentExerciseIndex,
      totalExercises: totalExercises,
      currentExerciseName: currentExerciseName ?? this.currentExerciseName,
      currentExerciseId: currentExerciseId ?? this.currentExerciseId,
      nextExerciseName: nextExerciseName ?? this.nextExerciseName,
      nextExerciseId: nextExerciseId ?? this.nextExerciseId,
    );
  }
}
