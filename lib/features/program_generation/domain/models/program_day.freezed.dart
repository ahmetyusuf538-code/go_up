// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'program_day.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

/// @nodoc
mixin _$ProgramDay {
  int get id => throw _privateConstructorUsedError;
  int get programId => throw _privateConstructorUsedError;
  int get dayNumber => throw _privateConstructorUsedError;
  String get focus => throw _privateConstructorUsedError;
  bool get isRestDay => throw _privateConstructorUsedError;
  List<ProgramExercise> get exercises => throw _privateConstructorUsedError;

  @JsonKey(ignore: true)
  $ProgramDayCopyWith<ProgramDay> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $ProgramDayCopyWith<$Res> {
  factory $ProgramDayCopyWith(
          ProgramDay value, $Res Function(ProgramDay) then) =
      _$ProgramDayCopyWithImpl<$Res, ProgramDay>;
  @useResult
  $Res call(
      {int id,
      int programId,
      int dayNumber,
      String focus,
      bool isRestDay,
      List<ProgramExercise> exercises});
}

/// @nodoc
class _$ProgramDayCopyWithImpl<$Res, $Val extends ProgramDay>
    implements $ProgramDayCopyWith<$Res> {
  _$ProgramDayCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? programId = null,
    Object? dayNumber = null,
    Object? focus = null,
    Object? isRestDay = null,
    Object? exercises = null,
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
      dayNumber: null == dayNumber
          ? _value.dayNumber
          : dayNumber // ignore: cast_nullable_to_non_nullable
              as int,
      focus: null == focus
          ? _value.focus
          : focus // ignore: cast_nullable_to_non_nullable
              as String,
      isRestDay: null == isRestDay
          ? _value.isRestDay
          : isRestDay // ignore: cast_nullable_to_non_nullable
              as bool,
      exercises: null == exercises
          ? _value.exercises
          : exercises // ignore: cast_nullable_to_non_nullable
              as List<ProgramExercise>,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$ProgramDayImplCopyWith<$Res>
    implements $ProgramDayCopyWith<$Res> {
  factory _$$ProgramDayImplCopyWith(
          _$ProgramDayImpl value, $Res Function(_$ProgramDayImpl) then) =
      __$$ProgramDayImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {int id,
      int programId,
      int dayNumber,
      String focus,
      bool isRestDay,
      List<ProgramExercise> exercises});
}

/// @nodoc
class __$$ProgramDayImplCopyWithImpl<$Res>
    extends _$ProgramDayCopyWithImpl<$Res, _$ProgramDayImpl>
    implements _$$ProgramDayImplCopyWith<$Res> {
  __$$ProgramDayImplCopyWithImpl(
      _$ProgramDayImpl _value, $Res Function(_$ProgramDayImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? programId = null,
    Object? dayNumber = null,
    Object? focus = null,
    Object? isRestDay = null,
    Object? exercises = null,
  }) {
    return _then(_$ProgramDayImpl(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as int,
      programId: null == programId
          ? _value.programId
          : programId // ignore: cast_nullable_to_non_nullable
              as int,
      dayNumber: null == dayNumber
          ? _value.dayNumber
          : dayNumber // ignore: cast_nullable_to_non_nullable
              as int,
      focus: null == focus
          ? _value.focus
          : focus // ignore: cast_nullable_to_non_nullable
              as String,
      isRestDay: null == isRestDay
          ? _value.isRestDay
          : isRestDay // ignore: cast_nullable_to_non_nullable
              as bool,
      exercises: null == exercises
          ? _value._exercises
          : exercises // ignore: cast_nullable_to_non_nullable
              as List<ProgramExercise>,
    ));
  }
}

/// @nodoc

class _$ProgramDayImpl implements _ProgramDay {
  const _$ProgramDayImpl(
      {required this.id,
      required this.programId,
      required this.dayNumber,
      required this.focus,
      required this.isRestDay,
      required final List<ProgramExercise> exercises})
      : _exercises = exercises;

  @override
  final int id;
  @override
  final int programId;
  @override
  final int dayNumber;
  @override
  final String focus;
  @override
  final bool isRestDay;
  final List<ProgramExercise> _exercises;
  @override
  List<ProgramExercise> get exercises {
    if (_exercises is EqualUnmodifiableListView) return _exercises;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_exercises);
  }

  @override
  String toString() {
    return 'ProgramDay(id: $id, programId: $programId, dayNumber: $dayNumber, focus: $focus, isRestDay: $isRestDay, exercises: $exercises)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ProgramDayImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.programId, programId) ||
                other.programId == programId) &&
            (identical(other.dayNumber, dayNumber) ||
                other.dayNumber == dayNumber) &&
            (identical(other.focus, focus) || other.focus == focus) &&
            (identical(other.isRestDay, isRestDay) ||
                other.isRestDay == isRestDay) &&
            const DeepCollectionEquality()
                .equals(other._exercises, _exercises));
  }

  @override
  int get hashCode => Object.hash(runtimeType, id, programId, dayNumber, focus,
      isRestDay, const DeepCollectionEquality().hash(_exercises));

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$ProgramDayImplCopyWith<_$ProgramDayImpl> get copyWith =>
      __$$ProgramDayImplCopyWithImpl<_$ProgramDayImpl>(this, _$identity);
}

abstract class _ProgramDay implements ProgramDay {
  const factory _ProgramDay(
      {required final int id,
      required final int programId,
      required final int dayNumber,
      required final String focus,
      required final bool isRestDay,
      required final List<ProgramExercise> exercises}) = _$ProgramDayImpl;

  @override
  int get id;
  @override
  int get programId;
  @override
  int get dayNumber;
  @override
  String get focus;
  @override
  bool get isRestDay;
  @override
  List<ProgramExercise> get exercises;
  @override
  @JsonKey(ignore: true)
  _$$ProgramDayImplCopyWith<_$ProgramDayImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
