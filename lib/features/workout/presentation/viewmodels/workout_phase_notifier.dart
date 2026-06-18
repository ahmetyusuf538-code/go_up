import 'dart:async';
import 'package:flutter/material.dart';
import '../models/workout_phase.dart';

class WorkoutExerciseData {
  final String id;
  final String name;
  final int defaultSets;
  final int defaultReps;
  final int? durationSeconds;
  final String equipment;

  const WorkoutExerciseData({
    required this.id,
    required this.name,
    this.defaultSets = 3,
    this.defaultReps = 12,
    this.durationSeconds,
    this.equipment = '',
  });

  bool get isTimed => durationSeconds != null;
}

class WorkoutPhaseNotifier extends ChangeNotifier {
  late WorkoutState _state;
  Timer? _timer;
  final List<WorkoutExerciseData> _exercises;
  final VoidCallback? onWorkoutComplete;

  WorkoutPhaseNotifier({
    required List<WorkoutExerciseData> exercises,
    this.onWorkoutComplete,
    int startIndex = 0,
  }) : _exercises = exercises {
    _state = WorkoutState(
      phase: WorkoutPhase.preparation,
      preparationCountdown: 5,
      exerciseCountdown: _getInitialCountdown(startIndex),
      setState: _getSetState(startIndex),
      currentExerciseIndex: startIndex,
      totalExercises: exercises.length,
      currentExerciseName: exercises[startIndex].name,
      currentExerciseId: exercises[startIndex].id,
      nextExerciseName:
          startIndex + 1 < exercises.length ? exercises[startIndex + 1].name : null,
      nextExerciseId:
          startIndex + 1 < exercises.length ? exercises[startIndex + 1].id : null,
    );
    _startPreparation();
  }

  WorkoutState get state => _state;

  int _getInitialCountdown(int index) {
    final ex = _exercises[index];
    if (ex.isTimed) return ex.durationSeconds ?? 30;
    return ex.defaultReps;
  }

  SetState _getSetState(int index) {
    final ex = _exercises[index];
    return SetState(
      currentSet: 1,
      totalSets: ex.defaultSets,
      isTimed: ex.isTimed,
      targetSeconds: ex.durationSeconds ?? 30,
      targetReps: ex.defaultReps,
    );
  }

  void _startPreparation() {
    _state = _state.copyWith(
        phase: WorkoutPhase.preparation, preparationCountdown: 5);
    notifyListeners();
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_state.preparationCountdown <= 1) {
        timer.cancel();
        _startExercise();
      } else {
        _state = _state.copyWith(
            preparationCountdown: _state.preparationCountdown - 1);
        notifyListeners();
      }
    });
  }

  void _startExercise() {
    _state = _state.copyWith(
        phase: WorkoutPhase.exercise,
        exerciseCountdown:
            _getInitialCountdown(_state.currentExerciseIndex));
    notifyListeners();
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_state.exerciseCountdown <= 1) {
        timer.cancel();
        _onSetComplete();
      } else {
        _state = _state.copyWith(
            exerciseCountdown: _state.exerciseCountdown - 1);
        notifyListeners();
      }
    });
  }

  void _onSetComplete() {
    final s = _state.setState;
    if (s.isLastSet) {
      _onExerciseComplete();
    } else {
      _state = _state.copyWith(
          setState: s.copyWith(currentSet: s.currentSet + 1),
          phase: WorkoutPhase.rest,
          restCountdown: 30);
      notifyListeners();
      _startRest();
    }
  }

  void forceCompleteSet() {
    _timer?.cancel();
    final s = _state.setState;
    if (s.isLastSet) {
      _onExerciseComplete();
    } else {
      _state = _state.copyWith(
          setState: s.copyWith(currentSet: s.currentSet + 1),
          phase: WorkoutPhase.rest,
          restCountdown: 30);
      notifyListeners();
      _startRest();
    }
  }

  void _startRest() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_state.restCountdown <= 1) {
        timer.cancel();
        _startExercise();
      } else {
        _state = _state.copyWith(
            restCountdown: _state.restCountdown - 1);
        notifyListeners();
      }
    });
  }

  void _onExerciseComplete() {
    _timer?.cancel();
    if (_state.isLastExercise) {
      _state = _state.copyWith(phase: WorkoutPhase.finished);
      notifyListeners();
      onWorkoutComplete?.call();
    } else {
      _state = _state.copyWith(phase: WorkoutPhase.completed);
      notifyListeners();
    }
  }

  void goToNextExercise() {
    final next = _state.currentExerciseIndex + 1;
    if (next >= _exercises.length) {
      _state = _state.copyWith(phase: WorkoutPhase.finished);
      notifyListeners();
      onWorkoutComplete?.call();
      return;
    }
    _state = WorkoutState(
      currentExerciseIndex: next,
      totalExercises: _exercises.length,
      currentExerciseName: _exercises[next].name,
      currentExerciseId: _exercises[next].id,
      nextExerciseName:
          next + 1 < _exercises.length ? _exercises[next + 1].name : null,
      nextExerciseId:
          next + 1 < _exercises.length ? _exercises[next + 1].id : null,
      setState: _getSetState(next),
      exerciseCountdown: _getInitialCountdown(next),
    );
    notifyListeners();
    _startPreparation();
  }

  void skipRest() {
    if (_state.phase == WorkoutPhase.rest) {
      _timer?.cancel();
      _startExercise();
    }
  }

  void skipPreparation() {
    if (_state.phase == WorkoutPhase.preparation) {
      _timer?.cancel();
      _startExercise();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
