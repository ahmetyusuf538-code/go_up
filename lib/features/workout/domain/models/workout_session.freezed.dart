// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'workout_session.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

/// @nodoc
mixin _$WorkoutSession {
  int get id => throw _privateConstructorUsedError;
  int get programId => throw _privateConstructorUsedError;
  int get dayId => throw _privateConstructorUsedError;
  DateTime get startedAt => throw _privateConstructorUsedError;
  DateTime? get completedAt => throw _privateConstructorUsedError;
  bool get isCompleted => throw _privateConstructorUsedError;
  int get durationSeconds => throw _privateConstructorUsedError;
  int get totalSetsCompleted => throw _privateConstructorUsedError;
  List<SetLog> get setLogs => throw _privateConstructorUsedError;
  int get currentExerciseIndex => throw _privateConstructorUsedError;
  WorkoutPhase get currentPhase => throw _privateConstructorUsedError;
  int get currentSet => throw _privateConstructorUsedError;
  int get preparationCountdown => throw _privateConstructorUsedError;
  int get exerciseCountdown => throw _privateConstructorUsedError;
  int get restCountdown => throw _privateConstructorUsedError;
  bool get isPaused => throw _privateConstructorUsedError;
  DateTime? get phaseStartedAt => throw _privateConstructorUsedError;
  int get activePhaseDurationSeconds => throw _privateConstructorUsedError;
  DateTime? get lastSavedAt => throw _privateConstructorUsedError;

  @JsonKey(ignore: true)
  $WorkoutSessionCopyWith<WorkoutSession> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $WorkoutSessionCopyWith<$Res> {
  factory $WorkoutSessionCopyWith(
          WorkoutSession value, $Res Function(WorkoutSession) then) =
      _$WorkoutSessionCopyWithImpl<$Res, WorkoutSession>;
  @useResult
  $Res call(
      {int id,
      int programId,
      int dayId,
      DateTime startedAt,
      DateTime? completedAt,
      bool isCompleted,
      int durationSeconds,
      int totalSetsCompleted,
      List<SetLog> setLogs,
      int currentExerciseIndex,
      WorkoutPhase currentPhase,
      int currentSet,
      int preparationCountdown,
      int exerciseCountdown,
      int restCountdown,
      bool isPaused,
      DateTime? phaseStartedAt,
      int activePhaseDurationSeconds,
      DateTime? lastSavedAt});
}

/// @nodoc
class _$WorkoutSessionCopyWithImpl<$Res, $Val extends WorkoutSession>
    implements $WorkoutSessionCopyWith<$Res> {
  _$WorkoutSessionCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? programId = null,
    Object? dayId = null,
    Object? startedAt = null,
    Object? completedAt = freezed,
    Object? isCompleted = null,
    Object? durationSeconds = null,
    Object? totalSetsCompleted = null,
    Object? setLogs = null,
    Object? currentExerciseIndex = null,
    Object? currentPhase = null,
    Object? currentSet = null,
    Object? preparationCountdown = null,
    Object? exerciseCountdown = null,
    Object? restCountdown = null,
    Object? isPaused = null,
    Object? phaseStartedAt = freezed,
    Object? activePhaseDurationSeconds = null,
    Object? lastSavedAt = freezed,
  }) {
    return _then(_value.copyWith(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as int,
      programId: null == programId
          ? _value.programId
          : programId // ignore: cast_nullable_to_non_nullable
              as int,
      dayId: null == dayId
          ? _value.dayId
          : dayId // ignore: cast_nullable_to_non_nullable
              as int,
      startedAt: null == startedAt
          ? _value.startedAt
          : startedAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      completedAt: freezed == completedAt
          ? _value.completedAt
          : completedAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      isCompleted: null == isCompleted
          ? _value.isCompleted
          : isCompleted // ignore: cast_nullable_to_non_nullable
              as bool,
      durationSeconds: null == durationSeconds
          ? _value.durationSeconds
          : durationSeconds // ignore: cast_nullable_to_non_nullable
              as int,
      totalSetsCompleted: null == totalSetsCompleted
          ? _value.totalSetsCompleted
          : totalSetsCompleted // ignore: cast_nullable_to_non_nullable
              as int,
      setLogs: null == setLogs
          ? _value.setLogs
          : setLogs // ignore: cast_nullable_to_non_nullable
              as List<SetLog>,
      currentExerciseIndex: null == currentExerciseIndex
          ? _value.currentExerciseIndex
          : currentExerciseIndex // ignore: cast_nullable_to_non_nullable
              as int,
      currentPhase: null == currentPhase
          ? _value.currentPhase
          : currentPhase // ignore: cast_nullable_to_non_nullable
              as WorkoutPhase,
      currentSet: null == currentSet
          ? _value.currentSet
          : currentSet // ignore: cast_nullable_to_non_nullable
              as int,
      preparationCountdown: null == preparationCountdown
          ? _value.preparationCountdown
          : preparationCountdown // ignore: cast_nullable_to_non_nullable
              as int,
      exerciseCountdown: null == exerciseCountdown
          ? _value.exerciseCountdown
          : exerciseCountdown // ignore: cast_nullable_to_non_nullable
              as int,
      restCountdown: null == restCountdown
          ? _value.restCountdown
          : restCountdown // ignore: cast_nullable_to_non_nullable
              as int,
      isPaused: null == isPaused
          ? _value.isPaused
          : isPaused // ignore: cast_nullable_to_non_nullable
              as bool,
      phaseStartedAt: freezed == phaseStartedAt
          ? _value.phaseStartedAt
          : phaseStartedAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      activePhaseDurationSeconds: null == activePhaseDurationSeconds
          ? _value.activePhaseDurationSeconds
          : activePhaseDurationSeconds // ignore: cast_nullable_to_non_nullable
              as int,
      lastSavedAt: freezed == lastSavedAt
          ? _value.lastSavedAt
          : lastSavedAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$WorkoutSessionImplCopyWith<$Res>
    implements $WorkoutSessionCopyWith<$Res> {
  factory _$$WorkoutSessionImplCopyWith(_$WorkoutSessionImpl value,
          $Res Function(_$WorkoutSessionImpl) then) =
      __$$WorkoutSessionImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {int id,
      int programId,
      int dayId,
      DateTime startedAt,
      DateTime? completedAt,
      bool isCompleted,
      int durationSeconds,
      int totalSetsCompleted,
      List<SetLog> setLogs,
      int currentExerciseIndex,
      WorkoutPhase currentPhase,
      int currentSet,
      int preparationCountdown,
      int exerciseCountdown,
      int restCountdown,
      bool isPaused,
      DateTime? phaseStartedAt,
      int activePhaseDurationSeconds,
      DateTime? lastSavedAt});
}

/// @nodoc
class __$$WorkoutSessionImplCopyWithImpl<$Res>
    extends _$WorkoutSessionCopyWithImpl<$Res, _$WorkoutSessionImpl>
    implements _$$WorkoutSessionImplCopyWith<$Res> {
  __$$WorkoutSessionImplCopyWithImpl(
      _$WorkoutSessionImpl _value, $Res Function(_$WorkoutSessionImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? programId = null,
    Object? dayId = null,
    Object? startedAt = null,
    Object? completedAt = freezed,
    Object? isCompleted = null,
    Object? durationSeconds = null,
    Object? totalSetsCompleted = null,
    Object? setLogs = null,
    Object? currentExerciseIndex = null,
    Object? currentPhase = null,
    Object? currentSet = null,
    Object? preparationCountdown = null,
    Object? exerciseCountdown = null,
    Object? restCountdown = null,
    Object? isPaused = null,
    Object? phaseStartedAt = freezed,
    Object? activePhaseDurationSeconds = null,
    Object? lastSavedAt = freezed,
  }) {
    return _then(_$WorkoutSessionImpl(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as int,
      programId: null == programId
          ? _value.programId
          : programId // ignore: cast_nullable_to_non_nullable
              as int,
      dayId: null == dayId
          ? _value.dayId
          : dayId // ignore: cast_nullable_to_non_nullable
              as int,
      startedAt: null == startedAt
          ? _value.startedAt
          : startedAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      completedAt: freezed == completedAt
          ? _value.completedAt
          : completedAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      isCompleted: null == isCompleted
          ? _value.isCompleted
          : isCompleted // ignore: cast_nullable_to_non_nullable
              as bool,
      durationSeconds: null == durationSeconds
          ? _value.durationSeconds
          : durationSeconds // ignore: cast_nullable_to_non_nullable
              as int,
      totalSetsCompleted: null == totalSetsCompleted
          ? _value.totalSetsCompleted
          : totalSetsCompleted // ignore: cast_nullable_to_non_nullable
              as int,
      setLogs: null == setLogs
          ? _value._setLogs
          : setLogs // ignore: cast_nullable_to_non_nullable
              as List<SetLog>,
      currentExerciseIndex: null == currentExerciseIndex
          ? _value.currentExerciseIndex
          : currentExerciseIndex // ignore: cast_nullable_to_non_nullable
              as int,
      currentPhase: null == currentPhase
          ? _value.currentPhase
          : currentPhase // ignore: cast_nullable_to_non_nullable
              as WorkoutPhase,
      currentSet: null == currentSet
          ? _value.currentSet
          : currentSet // ignore: cast_nullable_to_non_nullable
              as int,
      preparationCountdown: null == preparationCountdown
          ? _value.preparationCountdown
          : preparationCountdown // ignore: cast_nullable_to_non_nullable
              as int,
      exerciseCountdown: null == exerciseCountdown
          ? _value.exerciseCountdown
          : exerciseCountdown // ignore: cast_nullable_to_non_nullable
              as int,
      restCountdown: null == restCountdown
          ? _value.restCountdown
          : restCountdown // ignore: cast_nullable_to_non_nullable
              as int,
      isPaused: null == isPaused
          ? _value.isPaused
          : isPaused // ignore: cast_nullable_to_non_nullable
              as bool,
      phaseStartedAt: freezed == phaseStartedAt
          ? _value.phaseStartedAt
          : phaseStartedAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      activePhaseDurationSeconds: null == activePhaseDurationSeconds
          ? _value.activePhaseDurationSeconds
          : activePhaseDurationSeconds // ignore: cast_nullable_to_non_nullable
              as int,
      lastSavedAt: freezed == lastSavedAt
          ? _value.lastSavedAt
          : lastSavedAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
    ));
  }
}

/// @nodoc

class _$WorkoutSessionImpl extends _WorkoutSession {
  const _$WorkoutSessionImpl(
      {required this.id,
      required this.programId,
      required this.dayId,
      required this.startedAt,
      this.completedAt,
      required this.isCompleted,
      required this.durationSeconds,
      required this.totalSetsCompleted,
      required final List<SetLog> setLogs,
      this.currentExerciseIndex = 0,
      this.currentPhase = WorkoutPhase.preparation,
      this.currentSet = 1,
      this.preparationCountdown = 5,
      this.exerciseCountdown = 0,
      this.restCountdown = 30,
      this.isPaused = false,
      this.phaseStartedAt,
      this.activePhaseDurationSeconds = 0,
      this.lastSavedAt})
      : _setLogs = setLogs,
        super._();

  @override
  final int id;
  @override
  final int programId;
  @override
  final int dayId;
  @override
  final DateTime startedAt;
  @override
  final DateTime? completedAt;
  @override
  final bool isCompleted;
  @override
  final int durationSeconds;
  @override
  final int totalSetsCompleted;
  final List<SetLog> _setLogs;
  @override
  List<SetLog> get setLogs {
    if (_setLogs is EqualUnmodifiableListView) return _setLogs;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_setLogs);
  }

  @override
  @JsonKey()
  final int currentExerciseIndex;
  @override
  @JsonKey()
  final WorkoutPhase currentPhase;
  @override
  @JsonKey()
  final int currentSet;
  @override
  @JsonKey()
  final int preparationCountdown;
  @override
  @JsonKey()
  final int exerciseCountdown;
  @override
  @JsonKey()
  final int restCountdown;
  @override
  @JsonKey()
  final bool isPaused;
  @override
  final DateTime? phaseStartedAt;
  @override
  @JsonKey()
  final int activePhaseDurationSeconds;
  @override
  final DateTime? lastSavedAt;

  @override
  String toString() {
    return 'WorkoutSession(id: $id, programId: $programId, dayId: $dayId, startedAt: $startedAt, completedAt: $completedAt, isCompleted: $isCompleted, durationSeconds: $durationSeconds, totalSetsCompleted: $totalSetsCompleted, setLogs: $setLogs, currentExerciseIndex: $currentExerciseIndex, currentPhase: $currentPhase, currentSet: $currentSet, preparationCountdown: $preparationCountdown, exerciseCountdown: $exerciseCountdown, restCountdown: $restCountdown, isPaused: $isPaused, phaseStartedAt: $phaseStartedAt, activePhaseDurationSeconds: $activePhaseDurationSeconds, lastSavedAt: $lastSavedAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$WorkoutSessionImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.programId, programId) ||
                other.programId == programId) &&
            (identical(other.dayId, dayId) || other.dayId == dayId) &&
            (identical(other.startedAt, startedAt) ||
                other.startedAt == startedAt) &&
            (identical(other.completedAt, completedAt) ||
                other.completedAt == completedAt) &&
            (identical(other.isCompleted, isCompleted) ||
                other.isCompleted == isCompleted) &&
            (identical(other.durationSeconds, durationSeconds) ||
                other.durationSeconds == durationSeconds) &&
            (identical(other.totalSetsCompleted, totalSetsCompleted) ||
                other.totalSetsCompleted == totalSetsCompleted) &&
            const DeepCollectionEquality().equals(other._setLogs, _setLogs) &&
            (identical(other.currentExerciseIndex, currentExerciseIndex) ||
                other.currentExerciseIndex == currentExerciseIndex) &&
            (identical(other.currentPhase, currentPhase) ||
                other.currentPhase == currentPhase) &&
            (identical(other.currentSet, currentSet) ||
                other.currentSet == currentSet) &&
            (identical(other.preparationCountdown, preparationCountdown) ||
                other.preparationCountdown == preparationCountdown) &&
            (identical(other.exerciseCountdown, exerciseCountdown) ||
                other.exerciseCountdown == exerciseCountdown) &&
            (identical(other.restCountdown, restCountdown) ||
                other.restCountdown == restCountdown) &&
            (identical(other.isPaused, isPaused) ||
                other.isPaused == isPaused) &&
            (identical(other.phaseStartedAt, phaseStartedAt) ||
                other.phaseStartedAt == phaseStartedAt) &&
            (identical(other.activePhaseDurationSeconds,
                    activePhaseDurationSeconds) ||
                other.activePhaseDurationSeconds ==
                    activePhaseDurationSeconds) &&
            (identical(other.lastSavedAt, lastSavedAt) ||
                other.lastSavedAt == lastSavedAt));
  }

  @override
  int get hashCode => Object.hashAll([
        runtimeType,
        id,
        programId,
        dayId,
        startedAt,
        completedAt,
        isCompleted,
        durationSeconds,
        totalSetsCompleted,
        const DeepCollectionEquality().hash(_setLogs),
        currentExerciseIndex,
        currentPhase,
        currentSet,
        preparationCountdown,
        exerciseCountdown,
        restCountdown,
        isPaused,
        phaseStartedAt,
        activePhaseDurationSeconds,
        lastSavedAt
      ]);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$WorkoutSessionImplCopyWith<_$WorkoutSessionImpl> get copyWith =>
      __$$WorkoutSessionImplCopyWithImpl<_$WorkoutSessionImpl>(
          this, _$identity);
}

abstract class _WorkoutSession extends WorkoutSession {
  const factory _WorkoutSession(
      {required final int id,
      required final int programId,
      required final int dayId,
      required final DateTime startedAt,
      final DateTime? completedAt,
      required final bool isCompleted,
      required final int durationSeconds,
      required final int totalSetsCompleted,
      required final List<SetLog> setLogs,
      final int currentExerciseIndex,
      final WorkoutPhase currentPhase,
      final int currentSet,
      final int preparationCountdown,
      final int exerciseCountdown,
      final int restCountdown,
      final bool isPaused,
      final DateTime? phaseStartedAt,
      final int activePhaseDurationSeconds,
      final DateTime? lastSavedAt}) = _$WorkoutSessionImpl;
  const _WorkoutSession._() : super._();

  @override
  int get id;
  @override
  int get programId;
  @override
  int get dayId;
  @override
  DateTime get startedAt;
  @override
  DateTime? get completedAt;
  @override
  bool get isCompleted;
  @override
  int get durationSeconds;
  @override
  int get totalSetsCompleted;
  @override
  List<SetLog> get setLogs;
  @override
  int get currentExerciseIndex;
  @override
  WorkoutPhase get currentPhase;
  @override
  int get currentSet;
  @override
  int get preparationCountdown;
  @override
  int get exerciseCountdown;
  @override
  int get restCountdown;
  @override
  bool get isPaused;
  @override
  DateTime? get phaseStartedAt;
  @override
  int get activePhaseDurationSeconds;
  @override
  DateTime? get lastSavedAt;
  @override
  @JsonKey(ignore: true)
  _$$WorkoutSessionImplCopyWith<_$WorkoutSessionImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
