// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'program_exercise.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

/// @nodoc
mixin _$ProgramExercise {
  int get id => throw _privateConstructorUsedError;
  int get dayId => throw _privateConstructorUsedError;
  Exercise get exercise => throw _privateConstructorUsedError;
  int get order => throw _privateConstructorUsedError;
  int get sets => throw _privateConstructorUsedError;
  String get reps => throw _privateConstructorUsedError;
  int get restSeconds => throw _privateConstructorUsedError;
  String? get notes => throw _privateConstructorUsedError;
  String get phase => throw _privateConstructorUsedError;

  @JsonKey(ignore: true)
  $ProgramExerciseCopyWith<ProgramExercise> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $ProgramExerciseCopyWith<$Res> {
  factory $ProgramExerciseCopyWith(
          ProgramExercise value, $Res Function(ProgramExercise) then) =
      _$ProgramExerciseCopyWithImpl<$Res, ProgramExercise>;
  @useResult
  $Res call(
      {int id,
      int dayId,
      Exercise exercise,
      int order,
      int sets,
      String reps,
      int restSeconds,
      String? notes,
      String phase});

  $ExerciseCopyWith<$Res> get exercise;
}

/// @nodoc
class _$ProgramExerciseCopyWithImpl<$Res, $Val extends ProgramExercise>
    implements $ProgramExerciseCopyWith<$Res> {
  _$ProgramExerciseCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? dayId = null,
    Object? exercise = null,
    Object? order = null,
    Object? sets = null,
    Object? reps = null,
    Object? restSeconds = null,
    Object? notes = freezed,
    Object? phase = null,
  }) {
    return _then(_value.copyWith(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as int,
      dayId: null == dayId
          ? _value.dayId
          : dayId // ignore: cast_nullable_to_non_nullable
              as int,
      exercise: null == exercise
          ? _value.exercise
          : exercise // ignore: cast_nullable_to_non_nullable
              as Exercise,
      order: null == order
          ? _value.order
          : order // ignore: cast_nullable_to_non_nullable
              as int,
      sets: null == sets
          ? _value.sets
          : sets // ignore: cast_nullable_to_non_nullable
              as int,
      reps: null == reps
          ? _value.reps
          : reps // ignore: cast_nullable_to_non_nullable
              as String,
      restSeconds: null == restSeconds
          ? _value.restSeconds
          : restSeconds // ignore: cast_nullable_to_non_nullable
              as int,
      notes: freezed == notes
          ? _value.notes
          : notes // ignore: cast_nullable_to_non_nullable
              as String?,
      phase: null == phase
          ? _value.phase
          : phase // ignore: cast_nullable_to_non_nullable
              as String,
    ) as $Val);
  }

  @override
  @pragma('vm:prefer-inline')
  $ExerciseCopyWith<$Res> get exercise {
    return $ExerciseCopyWith<$Res>(_value.exercise, (value) {
      return _then(_value.copyWith(exercise: value) as $Val);
    });
  }
}

/// @nodoc
abstract class _$$ProgramExerciseImplCopyWith<$Res>
    implements $ProgramExerciseCopyWith<$Res> {
  factory _$$ProgramExerciseImplCopyWith(_$ProgramExerciseImpl value,
          $Res Function(_$ProgramExerciseImpl) then) =
      __$$ProgramExerciseImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {int id,
      int dayId,
      Exercise exercise,
      int order,
      int sets,
      String reps,
      int restSeconds,
      String? notes,
      String phase});

  @override
  $ExerciseCopyWith<$Res> get exercise;
}

/// @nodoc
class __$$ProgramExerciseImplCopyWithImpl<$Res>
    extends _$ProgramExerciseCopyWithImpl<$Res, _$ProgramExerciseImpl>
    implements _$$ProgramExerciseImplCopyWith<$Res> {
  __$$ProgramExerciseImplCopyWithImpl(
      _$ProgramExerciseImpl _value, $Res Function(_$ProgramExerciseImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? dayId = null,
    Object? exercise = null,
    Object? order = null,
    Object? sets = null,
    Object? reps = null,
    Object? restSeconds = null,
    Object? notes = freezed,
    Object? phase = null,
  }) {
    return _then(_$ProgramExerciseImpl(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as int,
      dayId: null == dayId
          ? _value.dayId
          : dayId // ignore: cast_nullable_to_non_nullable
              as int,
      exercise: null == exercise
          ? _value.exercise
          : exercise // ignore: cast_nullable_to_non_nullable
              as Exercise,
      order: null == order
          ? _value.order
          : order // ignore: cast_nullable_to_non_nullable
              as int,
      sets: null == sets
          ? _value.sets
          : sets // ignore: cast_nullable_to_non_nullable
              as int,
      reps: null == reps
          ? _value.reps
          : reps // ignore: cast_nullable_to_non_nullable
              as String,
      restSeconds: null == restSeconds
          ? _value.restSeconds
          : restSeconds // ignore: cast_nullable_to_non_nullable
              as int,
      notes: freezed == notes
          ? _value.notes
          : notes // ignore: cast_nullable_to_non_nullable
              as String?,
      phase: null == phase
          ? _value.phase
          : phase // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// @nodoc

class _$ProgramExerciseImpl implements _ProgramExercise {
  const _$ProgramExerciseImpl(
      {required this.id,
      required this.dayId,
      required this.exercise,
      required this.order,
      required this.sets,
      required this.reps,
      required this.restSeconds,
      this.notes,
      this.phase = 'main'});

  @override
  final int id;
  @override
  final int dayId;
  @override
  final Exercise exercise;
  @override
  final int order;
  @override
  final int sets;
  @override
  final String reps;
  @override
  final int restSeconds;
  @override
  final String? notes;
  @override
  @JsonKey()
  final String phase;

  @override
  String toString() {
    return 'ProgramExercise(id: $id, dayId: $dayId, exercise: $exercise, order: $order, sets: $sets, reps: $reps, restSeconds: $restSeconds, notes: $notes, phase: $phase)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ProgramExerciseImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.dayId, dayId) || other.dayId == dayId) &&
            (identical(other.exercise, exercise) ||
                other.exercise == exercise) &&
            (identical(other.order, order) || other.order == order) &&
            (identical(other.sets, sets) || other.sets == sets) &&
            (identical(other.reps, reps) || other.reps == reps) &&
            (identical(other.restSeconds, restSeconds) ||
                other.restSeconds == restSeconds) &&
            (identical(other.notes, notes) || other.notes == notes) &&
            (identical(other.phase, phase) || other.phase == phase));
  }

  @override
  int get hashCode => Object.hash(runtimeType, id, dayId, exercise, order, sets,
      reps, restSeconds, notes, phase);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$ProgramExerciseImplCopyWith<_$ProgramExerciseImpl> get copyWith =>
      __$$ProgramExerciseImplCopyWithImpl<_$ProgramExerciseImpl>(
          this, _$identity);
}

abstract class _ProgramExercise implements ProgramExercise {
  const factory _ProgramExercise(
      {required final int id,
      required final int dayId,
      required final Exercise exercise,
      required final int order,
      required final int sets,
      required final String reps,
      required final int restSeconds,
      final String? notes,
      final String phase}) = _$ProgramExerciseImpl;

  @override
  int get id;
  @override
  int get dayId;
  @override
  Exercise get exercise;
  @override
  int get order;
  @override
  int get sets;
  @override
  String get reps;
  @override
  int get restSeconds;
  @override
  String? get notes;
  @override
  String get phase;
  @override
  @JsonKey(ignore: true)
  _$$ProgramExerciseImplCopyWith<_$ProgramExerciseImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
