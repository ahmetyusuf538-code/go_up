// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'exercise.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

/// @nodoc
mixin _$Exercise {
  String get id => throw _privateConstructorUsedError;
  String get name => throw _privateConstructorUsedError;
  String get description => throw _privateConstructorUsedError;
  List<String> get instructions => throw _privateConstructorUsedError;
  ExerciseCategory get category => throw _privateConstructorUsedError;
  MovementPattern get movementPattern => throw _privateConstructorUsedError;
  bool get isCompound => throw _privateConstructorUsedError;
  int get priority => throw _privateConstructorUsedError;
  List<MuscleGroup> get primaryMuscles => throw _privateConstructorUsedError;
  List<MuscleGroup> get secondaryMuscles => throw _privateConstructorUsedError;
  EquipmentType get equipment => throw _privateConstructorUsedError;
  DifficultyLevel get difficulty => throw _privateConstructorUsedError;
  List<BodyPart> get contraindications => throw _privateConstructorUsedError;
  List<String> get replacementExercises => throw _privateConstructorUsedError;
  ExerciseImages get images => throw _privateConstructorUsedError;
  double get caloriePerMinute => throw _privateConstructorUsedError;
  ExerciseType get exerciseType => throw _privateConstructorUsedError;
  int? get durationSeconds => throw _privateConstructorUsedError;

  @JsonKey(ignore: true)
  $ExerciseCopyWith<Exercise> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $ExerciseCopyWith<$Res> {
  factory $ExerciseCopyWith(Exercise value, $Res Function(Exercise) then) =
      _$ExerciseCopyWithImpl<$Res, Exercise>;
  @useResult
  $Res call(
      {String id,
      String name,
      String description,
      List<String> instructions,
      ExerciseCategory category,
      MovementPattern movementPattern,
      bool isCompound,
      int priority,
      List<MuscleGroup> primaryMuscles,
      List<MuscleGroup> secondaryMuscles,
      EquipmentType equipment,
      DifficultyLevel difficulty,
      List<BodyPart> contraindications,
      List<String> replacementExercises,
      ExerciseImages images,
      double caloriePerMinute,
      ExerciseType exerciseType,
      int? durationSeconds});

  $ExerciseImagesCopyWith<$Res> get images;
}

/// @nodoc
class _$ExerciseCopyWithImpl<$Res, $Val extends Exercise>
    implements $ExerciseCopyWith<$Res> {
  _$ExerciseCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? name = null,
    Object? description = null,
    Object? instructions = null,
    Object? category = null,
    Object? movementPattern = null,
    Object? isCompound = null,
    Object? priority = null,
    Object? primaryMuscles = null,
    Object? secondaryMuscles = null,
    Object? equipment = null,
    Object? difficulty = null,
    Object? contraindications = null,
    Object? replacementExercises = null,
    Object? images = null,
    Object? caloriePerMinute = null,
    Object? exerciseType = null,
    Object? durationSeconds = freezed,
  }) {
    return _then(_value.copyWith(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      name: null == name
          ? _value.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      description: null == description
          ? _value.description
          : description // ignore: cast_nullable_to_non_nullable
              as String,
      instructions: null == instructions
          ? _value.instructions
          : instructions // ignore: cast_nullable_to_non_nullable
              as List<String>,
      category: null == category
          ? _value.category
          : category // ignore: cast_nullable_to_non_nullable
              as ExerciseCategory,
      movementPattern: null == movementPattern
          ? _value.movementPattern
          : movementPattern // ignore: cast_nullable_to_non_nullable
              as MovementPattern,
      isCompound: null == isCompound
          ? _value.isCompound
          : isCompound // ignore: cast_nullable_to_non_nullable
              as bool,
      priority: null == priority
          ? _value.priority
          : priority // ignore: cast_nullable_to_non_nullable
              as int,
      primaryMuscles: null == primaryMuscles
          ? _value.primaryMuscles
          : primaryMuscles // ignore: cast_nullable_to_non_nullable
              as List<MuscleGroup>,
      secondaryMuscles: null == secondaryMuscles
          ? _value.secondaryMuscles
          : secondaryMuscles // ignore: cast_nullable_to_non_nullable
              as List<MuscleGroup>,
      equipment: null == equipment
          ? _value.equipment
          : equipment // ignore: cast_nullable_to_non_nullable
              as EquipmentType,
      difficulty: null == difficulty
          ? _value.difficulty
          : difficulty // ignore: cast_nullable_to_non_nullable
              as DifficultyLevel,
      contraindications: null == contraindications
          ? _value.contraindications
          : contraindications // ignore: cast_nullable_to_non_nullable
              as List<BodyPart>,
      replacementExercises: null == replacementExercises
          ? _value.replacementExercises
          : replacementExercises // ignore: cast_nullable_to_non_nullable
              as List<String>,
      images: null == images
          ? _value.images
          : images // ignore: cast_nullable_to_non_nullable
              as ExerciseImages,
      caloriePerMinute: null == caloriePerMinute
          ? _value.caloriePerMinute
          : caloriePerMinute // ignore: cast_nullable_to_non_nullable
              as double,
      exerciseType: null == exerciseType
          ? _value.exerciseType
          : exerciseType // ignore: cast_nullable_to_non_nullable
              as ExerciseType,
      durationSeconds: freezed == durationSeconds
          ? _value.durationSeconds
          : durationSeconds // ignore: cast_nullable_to_non_nullable
              as int?,
    ) as $Val);
  }

  @override
  @pragma('vm:prefer-inline')
  $ExerciseImagesCopyWith<$Res> get images {
    return $ExerciseImagesCopyWith<$Res>(_value.images, (value) {
      return _then(_value.copyWith(images: value) as $Val);
    });
  }
}

/// @nodoc
abstract class _$$ExerciseImplCopyWith<$Res>
    implements $ExerciseCopyWith<$Res> {
  factory _$$ExerciseImplCopyWith(
          _$ExerciseImpl value, $Res Function(_$ExerciseImpl) then) =
      __$$ExerciseImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String id,
      String name,
      String description,
      List<String> instructions,
      ExerciseCategory category,
      MovementPattern movementPattern,
      bool isCompound,
      int priority,
      List<MuscleGroup> primaryMuscles,
      List<MuscleGroup> secondaryMuscles,
      EquipmentType equipment,
      DifficultyLevel difficulty,
      List<BodyPart> contraindications,
      List<String> replacementExercises,
      ExerciseImages images,
      double caloriePerMinute,
      ExerciseType exerciseType,
      int? durationSeconds});

  @override
  $ExerciseImagesCopyWith<$Res> get images;
}

/// @nodoc
class __$$ExerciseImplCopyWithImpl<$Res>
    extends _$ExerciseCopyWithImpl<$Res, _$ExerciseImpl>
    implements _$$ExerciseImplCopyWith<$Res> {
  __$$ExerciseImplCopyWithImpl(
      _$ExerciseImpl _value, $Res Function(_$ExerciseImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? name = null,
    Object? description = null,
    Object? instructions = null,
    Object? category = null,
    Object? movementPattern = null,
    Object? isCompound = null,
    Object? priority = null,
    Object? primaryMuscles = null,
    Object? secondaryMuscles = null,
    Object? equipment = null,
    Object? difficulty = null,
    Object? contraindications = null,
    Object? replacementExercises = null,
    Object? images = null,
    Object? caloriePerMinute = null,
    Object? exerciseType = null,
    Object? durationSeconds = freezed,
  }) {
    return _then(_$ExerciseImpl(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      name: null == name
          ? _value.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      description: null == description
          ? _value.description
          : description // ignore: cast_nullable_to_non_nullable
              as String,
      instructions: null == instructions
          ? _value._instructions
          : instructions // ignore: cast_nullable_to_non_nullable
              as List<String>,
      category: null == category
          ? _value.category
          : category // ignore: cast_nullable_to_non_nullable
              as ExerciseCategory,
      movementPattern: null == movementPattern
          ? _value.movementPattern
          : movementPattern // ignore: cast_nullable_to_non_nullable
              as MovementPattern,
      isCompound: null == isCompound
          ? _value.isCompound
          : isCompound // ignore: cast_nullable_to_non_nullable
              as bool,
      priority: null == priority
          ? _value.priority
          : priority // ignore: cast_nullable_to_non_nullable
              as int,
      primaryMuscles: null == primaryMuscles
          ? _value._primaryMuscles
          : primaryMuscles // ignore: cast_nullable_to_non_nullable
              as List<MuscleGroup>,
      secondaryMuscles: null == secondaryMuscles
          ? _value._secondaryMuscles
          : secondaryMuscles // ignore: cast_nullable_to_non_nullable
              as List<MuscleGroup>,
      equipment: null == equipment
          ? _value.equipment
          : equipment // ignore: cast_nullable_to_non_nullable
              as EquipmentType,
      difficulty: null == difficulty
          ? _value.difficulty
          : difficulty // ignore: cast_nullable_to_non_nullable
              as DifficultyLevel,
      contraindications: null == contraindications
          ? _value._contraindications
          : contraindications // ignore: cast_nullable_to_non_nullable
              as List<BodyPart>,
      replacementExercises: null == replacementExercises
          ? _value._replacementExercises
          : replacementExercises // ignore: cast_nullable_to_non_nullable
              as List<String>,
      images: null == images
          ? _value.images
          : images // ignore: cast_nullable_to_non_nullable
              as ExerciseImages,
      caloriePerMinute: null == caloriePerMinute
          ? _value.caloriePerMinute
          : caloriePerMinute // ignore: cast_nullable_to_non_nullable
              as double,
      exerciseType: null == exerciseType
          ? _value.exerciseType
          : exerciseType // ignore: cast_nullable_to_non_nullable
              as ExerciseType,
      durationSeconds: freezed == durationSeconds
          ? _value.durationSeconds
          : durationSeconds // ignore: cast_nullable_to_non_nullable
              as int?,
    ));
  }
}

/// @nodoc

class _$ExerciseImpl extends _Exercise {
  const _$ExerciseImpl(
      {required this.id,
      required this.name,
      required this.description,
      required final List<String> instructions,
      required this.category,
      required this.movementPattern,
      required this.isCompound,
      required this.priority,
      required final List<MuscleGroup> primaryMuscles,
      required final List<MuscleGroup> secondaryMuscles,
      required this.equipment,
      required this.difficulty,
      required final List<BodyPart> contraindications,
      required final List<String> replacementExercises,
      required this.images,
      this.caloriePerMinute = 4.0,
      this.exerciseType = ExerciseType.reps,
      this.durationSeconds})
      : _instructions = instructions,
        _primaryMuscles = primaryMuscles,
        _secondaryMuscles = secondaryMuscles,
        _contraindications = contraindications,
        _replacementExercises = replacementExercises,
        super._();

  @override
  final String id;
  @override
  final String name;
  @override
  final String description;
  final List<String> _instructions;
  @override
  List<String> get instructions {
    if (_instructions is EqualUnmodifiableListView) return _instructions;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_instructions);
  }

  @override
  final ExerciseCategory category;
  @override
  final MovementPattern movementPattern;
  @override
  final bool isCompound;
  @override
  final int priority;
  final List<MuscleGroup> _primaryMuscles;
  @override
  List<MuscleGroup> get primaryMuscles {
    if (_primaryMuscles is EqualUnmodifiableListView) return _primaryMuscles;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_primaryMuscles);
  }

  final List<MuscleGroup> _secondaryMuscles;
  @override
  List<MuscleGroup> get secondaryMuscles {
    if (_secondaryMuscles is EqualUnmodifiableListView)
      return _secondaryMuscles;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_secondaryMuscles);
  }

  @override
  final EquipmentType equipment;
  @override
  final DifficultyLevel difficulty;
  final List<BodyPart> _contraindications;
  @override
  List<BodyPart> get contraindications {
    if (_contraindications is EqualUnmodifiableListView)
      return _contraindications;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_contraindications);
  }

  final List<String> _replacementExercises;
  @override
  List<String> get replacementExercises {
    if (_replacementExercises is EqualUnmodifiableListView)
      return _replacementExercises;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_replacementExercises);
  }

  @override
  final ExerciseImages images;
  @override
  @JsonKey()
  final double caloriePerMinute;
  @override
  @JsonKey()
  final ExerciseType exerciseType;
  @override
  final int? durationSeconds;

  @override
  String toString() {
    return 'Exercise(id: $id, name: $name, description: $description, instructions: $instructions, category: $category, movementPattern: $movementPattern, isCompound: $isCompound, priority: $priority, primaryMuscles: $primaryMuscles, secondaryMuscles: $secondaryMuscles, equipment: $equipment, difficulty: $difficulty, contraindications: $contraindications, replacementExercises: $replacementExercises, images: $images, caloriePerMinute: $caloriePerMinute, exerciseType: $exerciseType, durationSeconds: $durationSeconds)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ExerciseImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.description, description) ||
                other.description == description) &&
            const DeepCollectionEquality()
                .equals(other._instructions, _instructions) &&
            (identical(other.category, category) ||
                other.category == category) &&
            (identical(other.movementPattern, movementPattern) ||
                other.movementPattern == movementPattern) &&
            (identical(other.isCompound, isCompound) ||
                other.isCompound == isCompound) &&
            (identical(other.priority, priority) ||
                other.priority == priority) &&
            const DeepCollectionEquality()
                .equals(other._primaryMuscles, _primaryMuscles) &&
            const DeepCollectionEquality()
                .equals(other._secondaryMuscles, _secondaryMuscles) &&
            (identical(other.equipment, equipment) ||
                other.equipment == equipment) &&
            (identical(other.difficulty, difficulty) ||
                other.difficulty == difficulty) &&
            const DeepCollectionEquality()
                .equals(other._contraindications, _contraindications) &&
            const DeepCollectionEquality()
                .equals(other._replacementExercises, _replacementExercises) &&
            (identical(other.images, images) || other.images == images) &&
            (identical(other.caloriePerMinute, caloriePerMinute) ||
                other.caloriePerMinute == caloriePerMinute) &&
            (identical(other.exerciseType, exerciseType) ||
                other.exerciseType == exerciseType) &&
            (identical(other.durationSeconds, durationSeconds) ||
                other.durationSeconds == durationSeconds));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType,
      id,
      name,
      description,
      const DeepCollectionEquality().hash(_instructions),
      category,
      movementPattern,
      isCompound,
      priority,
      const DeepCollectionEquality().hash(_primaryMuscles),
      const DeepCollectionEquality().hash(_secondaryMuscles),
      equipment,
      difficulty,
      const DeepCollectionEquality().hash(_contraindications),
      const DeepCollectionEquality().hash(_replacementExercises),
      images,
      caloriePerMinute,
      exerciseType,
      durationSeconds);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$ExerciseImplCopyWith<_$ExerciseImpl> get copyWith =>
      __$$ExerciseImplCopyWithImpl<_$ExerciseImpl>(this, _$identity);
}

abstract class _Exercise extends Exercise {
  const factory _Exercise(
      {required final String id,
      required final String name,
      required final String description,
      required final List<String> instructions,
      required final ExerciseCategory category,
      required final MovementPattern movementPattern,
      required final bool isCompound,
      required final int priority,
      required final List<MuscleGroup> primaryMuscles,
      required final List<MuscleGroup> secondaryMuscles,
      required final EquipmentType equipment,
      required final DifficultyLevel difficulty,
      required final List<BodyPart> contraindications,
      required final List<String> replacementExercises,
      required final ExerciseImages images,
      final double caloriePerMinute,
      final ExerciseType exerciseType,
      final int? durationSeconds}) = _$ExerciseImpl;
  const _Exercise._() : super._();

  @override
  String get id;
  @override
  String get name;
  @override
  String get description;
  @override
  List<String> get instructions;
  @override
  ExerciseCategory get category;
  @override
  MovementPattern get movementPattern;
  @override
  bool get isCompound;
  @override
  int get priority;
  @override
  List<MuscleGroup> get primaryMuscles;
  @override
  List<MuscleGroup> get secondaryMuscles;
  @override
  EquipmentType get equipment;
  @override
  DifficultyLevel get difficulty;
  @override
  List<BodyPart> get contraindications;
  @override
  List<String> get replacementExercises;
  @override
  ExerciseImages get images;
  @override
  double get caloriePerMinute;
  @override
  ExerciseType get exerciseType;
  @override
  int? get durationSeconds;
  @override
  @JsonKey(ignore: true)
  _$$ExerciseImplCopyWith<_$ExerciseImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
mixin _$ExerciseImages {
  String get startPositionUrl => throw _privateConstructorUsedError;
  String get midPositionUrl => throw _privateConstructorUsedError;
  String get endPositionUrl => throw _privateConstructorUsedError;

  @JsonKey(ignore: true)
  $ExerciseImagesCopyWith<ExerciseImages> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $ExerciseImagesCopyWith<$Res> {
  factory $ExerciseImagesCopyWith(
          ExerciseImages value, $Res Function(ExerciseImages) then) =
      _$ExerciseImagesCopyWithImpl<$Res, ExerciseImages>;
  @useResult
  $Res call(
      {String startPositionUrl, String midPositionUrl, String endPositionUrl});
}

/// @nodoc
class _$ExerciseImagesCopyWithImpl<$Res, $Val extends ExerciseImages>
    implements $ExerciseImagesCopyWith<$Res> {
  _$ExerciseImagesCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? startPositionUrl = null,
    Object? midPositionUrl = null,
    Object? endPositionUrl = null,
  }) {
    return _then(_value.copyWith(
      startPositionUrl: null == startPositionUrl
          ? _value.startPositionUrl
          : startPositionUrl // ignore: cast_nullable_to_non_nullable
              as String,
      midPositionUrl: null == midPositionUrl
          ? _value.midPositionUrl
          : midPositionUrl // ignore: cast_nullable_to_non_nullable
              as String,
      endPositionUrl: null == endPositionUrl
          ? _value.endPositionUrl
          : endPositionUrl // ignore: cast_nullable_to_non_nullable
              as String,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$ExerciseImagesImplCopyWith<$Res>
    implements $ExerciseImagesCopyWith<$Res> {
  factory _$$ExerciseImagesImplCopyWith(_$ExerciseImagesImpl value,
          $Res Function(_$ExerciseImagesImpl) then) =
      __$$ExerciseImagesImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String startPositionUrl, String midPositionUrl, String endPositionUrl});
}

/// @nodoc
class __$$ExerciseImagesImplCopyWithImpl<$Res>
    extends _$ExerciseImagesCopyWithImpl<$Res, _$ExerciseImagesImpl>
    implements _$$ExerciseImagesImplCopyWith<$Res> {
  __$$ExerciseImagesImplCopyWithImpl(
      _$ExerciseImagesImpl _value, $Res Function(_$ExerciseImagesImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? startPositionUrl = null,
    Object? midPositionUrl = null,
    Object? endPositionUrl = null,
  }) {
    return _then(_$ExerciseImagesImpl(
      startPositionUrl: null == startPositionUrl
          ? _value.startPositionUrl
          : startPositionUrl // ignore: cast_nullable_to_non_nullable
              as String,
      midPositionUrl: null == midPositionUrl
          ? _value.midPositionUrl
          : midPositionUrl // ignore: cast_nullable_to_non_nullable
              as String,
      endPositionUrl: null == endPositionUrl
          ? _value.endPositionUrl
          : endPositionUrl // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// @nodoc

class _$ExerciseImagesImpl implements _ExerciseImages {
  const _$ExerciseImagesImpl(
      {required this.startPositionUrl,
      required this.midPositionUrl,
      required this.endPositionUrl});

  @override
  final String startPositionUrl;
  @override
  final String midPositionUrl;
  @override
  final String endPositionUrl;

  @override
  String toString() {
    return 'ExerciseImages(startPositionUrl: $startPositionUrl, midPositionUrl: $midPositionUrl, endPositionUrl: $endPositionUrl)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ExerciseImagesImpl &&
            (identical(other.startPositionUrl, startPositionUrl) ||
                other.startPositionUrl == startPositionUrl) &&
            (identical(other.midPositionUrl, midPositionUrl) ||
                other.midPositionUrl == midPositionUrl) &&
            (identical(other.endPositionUrl, endPositionUrl) ||
                other.endPositionUrl == endPositionUrl));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType, startPositionUrl, midPositionUrl, endPositionUrl);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$ExerciseImagesImplCopyWith<_$ExerciseImagesImpl> get copyWith =>
      __$$ExerciseImagesImplCopyWithImpl<_$ExerciseImagesImpl>(
          this, _$identity);
}

abstract class _ExerciseImages implements ExerciseImages {
  const factory _ExerciseImages(
      {required final String startPositionUrl,
      required final String midPositionUrl,
      required final String endPositionUrl}) = _$ExerciseImagesImpl;

  @override
  String get startPositionUrl;
  @override
  String get midPositionUrl;
  @override
  String get endPositionUrl;
  @override
  @JsonKey(ignore: true)
  _$$ExerciseImagesImplCopyWith<_$ExerciseImagesImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
