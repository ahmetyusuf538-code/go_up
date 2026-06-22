import 'dart:async';
import 'package:flutter/material.dart';
import '../../domain/models/workout_session.dart';
import '../models/workout_phase.dart';

class WorkoutExerciseData {
  final String id;
  final String name;
  final int defaultSets;
  final int defaultReps;
  final int? durationSeconds;
  final int restSeconds;
  final String equipment;

  const WorkoutExerciseData({
    required this.id,
    required this.name,
    this.defaultSets = 3,
    this.defaultReps = 12,
    this.durationSeconds,
    this.restSeconds = defaultRestSeconds,
    this.equipment = '',
  });

  bool get isTimed => durationSeconds != null;
}

class WorkoutPhaseNotifier extends ChangeNotifier {
  late WorkoutState _state;
  Timer? _timer;
  final List<WorkoutExerciseData> _exercises;
  final VoidCallback? onWorkoutComplete;
  final VoidCallback? onTimedExerciseCompleted;
  final DateTime Function() _clock;
  final int? _restSecondsOverride;
  bool _isPaused = false;
  bool _pausedByBackground = false;

  WorkoutPhaseNotifier({
    required List<WorkoutExerciseData> exercises,
    this.onWorkoutComplete,
    this.onTimedExerciseCompleted,
    int startIndex = 0,
    DateTime Function()? clock,
    int? restSecondsOverride,
  })  : _exercises = exercises,
        _clock = clock ?? DateTime.now,
        _restSecondsOverride = restSecondsOverride {
    _state = _buildInitialState(startIndex);
    _startPreparation();
  }

  WorkoutPhaseNotifier.resume({
    required WorkoutSession session,
    required List<WorkoutExerciseData> exercises,
    this.onWorkoutComplete,
    this.onTimedExerciseCompleted,
    DateTime Function()? clock,
    int? restSecondsOverride,
  })  : _exercises = exercises,
        _clock = clock ?? DateTime.now,
        _restSecondsOverride = restSecondsOverride {
    _restore(session);
  }

  WorkoutState get state => _state;
  bool get isPaused => _isPaused;

  // Remaining seconds in the current phase at snapshot time.
  int get _activePhaseDurationSeconds {
    switch (_state.phase) {
      case WorkoutPhase.preparation:
        return _state.preparationCountdown;
      case WorkoutPhase.exercise:
        return _state.setState.isTimed ? _state.exerciseCountdown : 0;
      case WorkoutPhase.rest:
        return _state.restCountdown;
      case WorkoutPhase.completed:
      case WorkoutPhase.finished:
        return 0;
    }
  }

  WorkoutState _buildInitialState(int index) {
    final ex = _exercises[index];
    return WorkoutState(
      phase: WorkoutPhase.preparation,
      preparationCountdown: 5,
      exerciseCountdown: _getInitialCountdown(index),
      setState: _getSetState(index),
      currentExerciseIndex: index,
      totalExercises: _exercises.length,
      currentExerciseName: ex.name,
      currentExerciseId: ex.id,
      nextExerciseName:
          index + 1 < _exercises.length ? _exercises[index + 1].name : null,
      nextExerciseId:
          index + 1 < _exercises.length ? _exercises[index + 1].id : null,
    );
  }

  Map<String, dynamic> toSnapshot() => {
        'currentExerciseIndex': _state.currentExerciseIndex,
        'currentPhase': _state.phase.name,
        'currentSet': _state.setState.currentSet,
        'preparationCountdown': _state.preparationCountdown,
        'exerciseCountdown': _state.exerciseCountdown,
        'restCountdown': _state.restCountdown,
        'isPaused': _isPaused,
        'phaseStartedAt': _clock().toIso8601String(),
        'activePhaseDurationSeconds': _activePhaseDurationSeconds,
      };

  int _getInitialCountdown(int index) {
    final ex = _exercises[index];
    if (ex.isTimed) return ex.durationSeconds ?? 30;
    return 0;
  }

  SetState _getSetState(int index, {int currentSet = 1}) {
    final ex = _exercises[index];
    return SetState(
      currentSet: currentSet,
      totalSets: ex.defaultSets,
      isTimed: ex.isTimed,
      targetSeconds: ex.durationSeconds ?? 30,
      targetReps: ex.defaultReps,
    );
  }

  void _restore(WorkoutSession session) {
    final index = session.currentExerciseIndex.clamp(0, _exercises.length - 1);
    final ex = _exercises[index];
    _isPaused = session.isPaused;
    _state = WorkoutState(
      phase: session.currentPhase,
      preparationCountdown: session.preparationCountdown,
      exerciseCountdown: session.exerciseCountdown,
      restCountdown: session.restCountdown,
      setState: _getSetState(index, currentSet: session.currentSet.clamp(1, ex.defaultSets)),
      currentExerciseIndex: index,
      totalExercises: _exercises.length,
      currentExerciseName: ex.name,
      currentExerciseId: ex.id,
      nextExerciseName:
          index + 1 < _exercises.length ? _exercises[index + 1].name : null,
      nextExerciseId:
          index + 1 < _exercises.length ? _exercises[index + 1].id : null,
    );

    if (session.phaseStartedAt != null && session.activePhaseDurationSeconds > 0) {
      final elapsed = session.isPaused
          ? 0
          : _clock().difference(session.phaseStartedAt!).inSeconds;
      final remaining = (session.activePhaseDurationSeconds - elapsed)
          .clamp(0, session.activePhaseDurationSeconds);
      _applyRemainingToCurrentPhase(remaining);
    } else {
      final elapsed = session.isPaused
          ? 0
          : _clock().difference(session.lastSavedAt ?? _clock()).inSeconds;
      _fastForward(elapsed);
    }

    _startPhaseTimer();
  }

  void _fastForward(int elapsed) {
    for (var i = 0; i < elapsed; i++) {
      switch (_state.phase) {
        case WorkoutPhase.preparation:
          if (_state.preparationCountdown <= 1) {
            _enterExerciseFromRestore();
          } else {
            _state = _state.copyWith(
                preparationCountdown: _state.preparationCountdown - 1);
          }
        case WorkoutPhase.exercise:
          if (!_state.setState.isTimed) return;
          if (_state.exerciseCountdown <= 1) {
            _completeTimedExerciseFromRestore();
          } else {
            _state = _state.copyWith(
                exerciseCountdown: _state.exerciseCountdown - 1);
          }
        case WorkoutPhase.rest:
          if (_state.restCountdown <= 1) {
            _enterNextSetFromRestore();
          } else {
            _state = _state.copyWith(
                restCountdown: _state.restCountdown - 1);
          }
        case WorkoutPhase.completed:
        case WorkoutPhase.finished:
          return;
      }
    }
  }

  void _applyRemainingToCurrentPhase(int remaining) {
    switch (_state.phase) {
      case WorkoutPhase.preparation:
        _state = _state.copyWith(preparationCountdown: remaining);
      case WorkoutPhase.exercise:
        if (_state.setState.isTimed) {
          _state = _state.copyWith(exerciseCountdown: remaining);
        }
      case WorkoutPhase.rest:
        _state = _state.copyWith(restCountdown: remaining);
      case WorkoutPhase.completed:
      case WorkoutPhase.finished:
        break;
    }
  }

  void _enterExerciseFromRestore() {
    _state = _state.copyWith(
      phase: WorkoutPhase.exercise,
      exerciseCountdown: _getInitialCountdown(_state.currentExerciseIndex),
      preparationCountdown: 0,
    );
  }

  void _completeTimedExerciseFromRestore() {
    final s = _state.setState;
    if (s.isLastSet) {
      _state = _state.copyWith(phase: WorkoutPhase.completed);
    } else {
      final nextRest = _restSecondsOverride ??
          _exercises[_state.currentExerciseIndex].restSeconds;
      _state = _state.copyWith(
        setState: s.copyWith(currentSet: s.currentSet + 1),
        phase: WorkoutPhase.rest,
        restCountdown: nextRest,
        exerciseCountdown: 0,
      );
    }
  }

  void _enterNextSetFromRestore() {
    _state = _state.copyWith(
      phase: WorkoutPhase.exercise,
      exerciseCountdown: _getInitialCountdown(_state.currentExerciseIndex),
      restCountdown: 0,
    );
  }

  void _startPhaseTimer() {
    _timer?.cancel();
    if (_state.phase == WorkoutPhase.preparation) {
      _startPreparation();
    } else if (_state.phase == WorkoutPhase.exercise &&
        _state.setState.isTimed &&
        !_isPaused) {
      _startExerciseTimer();
    } else if (_state.phase == WorkoutPhase.rest && !_isPaused) {
      _startRest();
    } else {
      notifyListeners();
    }
  }

  void _startPreparation() {
    _state = _state.copyWith(phase: WorkoutPhase.preparation);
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
    _isPaused = false;
    _pausedByBackground = false;
    _state = _state.copyWith(
        phase: WorkoutPhase.exercise,
        exerciseCountdown:
            _getInitialCountdown(_state.currentExerciseIndex));
    notifyListeners();
    _timer?.cancel();
    if (_state.setState.isTimed) {
      _startExerciseTimer();
    }
  }

  void _startExerciseTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_state.exerciseCountdown <= 1) {
        timer.cancel();
        onTimedExerciseCompleted?.call();
      } else {
        _state = _state.copyWith(
            exerciseCountdown: _state.exerciseCountdown - 1);
        notifyListeners();
      }
    });
  }

  void _onSetComplete() {
    _isPaused = false;
    _pausedByBackground = false;
    final s = _state.setState;
    if (s.isLastSet) {
      _onExerciseComplete();
    } else {
      final nextRest = _restSecondsOverride ??
          _exercises[_state.currentExerciseIndex].restSeconds;
      _state = _state.copyWith(
          setState: s.copyWith(currentSet: s.currentSet + 1),
          phase: WorkoutPhase.rest,
          restCountdown: nextRest);
      notifyListeners();
      _startRest();
    }
  }

  void forceCompleteSet() {
    _isPaused = false;
    _timer?.cancel();
    _onSetComplete();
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
    _isPaused = false;
    _pausedByBackground = false;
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

  void pauseExercise({bool background = false}) {
    if (_state.phase == WorkoutPhase.exercise &&
        _state.setState.isTimed &&
        !_isPaused) {
      _isPaused = true;
      _pausedByBackground = background;
      _timer?.cancel();
      notifyListeners();
    }
  }

  void resumeExercise() {
    if (_isPaused) {
      _isPaused = false;
      _pausedByBackground = false;
      notifyListeners();
      if (_state.phase == WorkoutPhase.exercise && _state.setState.isTimed) {
        _startExerciseTimer();
      }
    }
  }

  void handleAppForegrounded() {
    if (_pausedByBackground && _isPaused) {
      _isPaused = false;
      _pausedByBackground = false;
      notifyListeners();
      if (_state.phase == WorkoutPhase.exercise && _state.setState.isTimed) {
        _startExerciseTimer();
      }
    }
    _pausedByBackground = false;
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
