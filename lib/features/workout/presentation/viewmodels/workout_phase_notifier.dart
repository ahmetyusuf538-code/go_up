import 'dart:async';
import 'package:flutter/material.dart';
import '../../domain/models/workout_session.dart';
import '../models/workout_phase.dart';
import '../services/session_clock.dart';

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
  final List<WorkoutExerciseData> _exercises;
  final VoidCallback? onWorkoutComplete;
  final VoidCallback? onTimedExerciseCompleted;
  final DateTime Function() _clock;
  final int? _restSecondsOverride;
  bool _isPaused = false;
  bool _pausedByBackground = false;

  SessionClock? _sessionClock;
  StreamSubscription<Duration>? _clockSub;
  Duration? _phaseEndElapsed;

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

  int? get remainingSeconds {
    if (_phaseEndElapsed == null || _sessionClock == null) return null;
    final remaining = _phaseEndElapsed! - _sessionClock!.elapsed;
    return remaining.inSeconds.clamp(0, 999);
  }

  void attachClock(SessionClock clock) {
    _sessionClock = clock;
    _startListeningToClock();
  }

  void _startListeningToClock() {
    _clockSub?.cancel();
    _clockSub = _sessionClock?.tick.listen((elapsed) {
      final remaining = remainingSeconds ?? 0;
      if (remaining <= 0) {
        _clockSub?.cancel();
        _clockSub = null;
        _onPhaseExpired();
        return;
      }
      _applyTickToCurrentPhase(remaining);
      notifyListeners();
    });
  }

  void _stopListeningToClock() {
    _clockSub?.cancel();
    _clockSub = null;
  }

  void _onPhaseExpired() {
    switch (_state.phase) {
      case WorkoutPhase.preparation:
        _startExercise();
        break;
      case WorkoutPhase.exercise:
        onTimedExerciseCompleted?.call();
        break;
      case WorkoutPhase.rest:
        _startExercise();
        break;
      default:
        break;
    }
  }

  void _applyTickToCurrentPhase(int remaining) {
    switch (_state.phase) {
      case WorkoutPhase.preparation:
        _state = _state.copyWith(preparationCountdown: remaining);
        break;
      case WorkoutPhase.exercise:
        if (_state.setState.isTimed) {
          _state = _state.copyWith(exerciseCountdown: remaining);
        }
        break;
      case WorkoutPhase.rest:
        _state = _state.copyWith(restCountdown: remaining);
        break;
      default:
        break;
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
    _stopListeningToClock();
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
    _phaseEndElapsed = (_sessionClock?.elapsed ?? Duration.zero) + const Duration(seconds: 5);
    _startListeningToClock();
  }

  void _startExercise() {
    _isPaused = false;
    _pausedByBackground = false;
    _state = _state.copyWith(
        phase: WorkoutPhase.exercise,
        exerciseCountdown:
            _getInitialCountdown(_state.currentExerciseIndex));
    notifyListeners();
    _stopListeningToClock();
    if (_state.setState.isTimed) {
      _startExerciseTimer();
    }
  }

  void _startExerciseTimer() {
    _phaseEndElapsed = (_sessionClock?.elapsed ?? Duration.zero) + Duration(seconds: _state.exerciseCountdown);
    _startListeningToClock();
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
    _stopListeningToClock();
    _onSetComplete();
  }

  void _startRest() {
    _phaseEndElapsed = (_sessionClock?.elapsed ?? Duration.zero) + Duration(seconds: _state.restCountdown);
    _startListeningToClock();
  }

  void _onExerciseComplete() {
    _stopListeningToClock();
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
      _stopListeningToClock();
      _startExercise();
    }
  }

  void skipPreparation() {
    if (_state.phase == WorkoutPhase.preparation) {
      _stopListeningToClock();
      _startExercise();
    }
  }

  void pauseExercise({bool background = false}) {
    if (_state.phase == WorkoutPhase.exercise &&
        _state.setState.isTimed &&
        !_isPaused) {
      _isPaused = true;
      _pausedByBackground = background;
      _stopListeningToClock();
      _sessionClock?.pause();
      notifyListeners();
    }
  }

  void resumeExercise() {
    if (_isPaused) {
      _isPaused = false;
      _pausedByBackground = false;
      notifyListeners();
      if (_state.phase == WorkoutPhase.exercise && _state.setState.isTimed) {
        _sessionClock?.start();
        _startListeningToClock();
      }
    }
  }

  void handleAppForegrounded() {
    if (_pausedByBackground && _isPaused) {
      _isPaused = false;
      _pausedByBackground = false;
      notifyListeners();
      if (_state.phase == WorkoutPhase.exercise && _state.setState.isTimed) {
        _sessionClock?.start();
        _startListeningToClock();
      }
    }
    _pausedByBackground = false;
  }

  @override
  void dispose() {
    _clockSub?.cancel();
    _sessionClock?.dispose();
    super.dispose();
  }
}
