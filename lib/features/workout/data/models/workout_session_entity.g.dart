// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'workout_session_entity.dart';

// **************************************************************************
// IsarCollectionGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types

extension GetWorkoutSessionEntityCollection on Isar {
  IsarCollection<WorkoutSessionEntity> get workoutSessionEntitys =>
      this.collection();
}

const WorkoutSessionEntitySchema = CollectionSchema(
  name: r'WorkoutSessionEntity',
  id: -6069350179983245833,
  properties: {
    r'completedAt': PropertySchema(
      id: 0,
      name: r'completedAt',
      type: IsarType.dateTime,
    ),
    r'dayId': PropertySchema(
      id: 1,
      name: r'dayId',
      type: IsarType.long,
    ),
    r'durationSeconds': PropertySchema(
      id: 2,
      name: r'durationSeconds',
      type: IsarType.long,
    ),
    r'isCompleted': PropertySchema(
      id: 3,
      name: r'isCompleted',
      type: IsarType.bool,
    ),
    r'programId': PropertySchema(
      id: 4,
      name: r'programId',
      type: IsarType.long,
    ),
    r'startedAt': PropertySchema(
      id: 5,
      name: r'startedAt',
      type: IsarType.dateTime,
    ),
    r'totalSetsCompleted': PropertySchema(
      id: 6,
      name: r'totalSetsCompleted',
      type: IsarType.long,
    )
  },
  estimateSize: _workoutSessionEntityEstimateSize,
  serialize: _workoutSessionEntitySerialize,
  deserialize: _workoutSessionEntityDeserialize,
  deserializeProp: _workoutSessionEntityDeserializeProp,
  idName: r'id',
  indexes: {},
  links: {},
  embeddedSchemas: {},
  getId: _workoutSessionEntityGetId,
  getLinks: _workoutSessionEntityGetLinks,
  attach: _workoutSessionEntityAttach,
  version: '3.1.0+1',
);

int _workoutSessionEntityEstimateSize(
  WorkoutSessionEntity object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  return bytesCount;
}

void _workoutSessionEntitySerialize(
  WorkoutSessionEntity object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeDateTime(offsets[0], object.completedAt);
  writer.writeLong(offsets[1], object.dayId);
  writer.writeLong(offsets[2], object.durationSeconds);
  writer.writeBool(offsets[3], object.isCompleted);
  writer.writeLong(offsets[4], object.programId);
  writer.writeDateTime(offsets[5], object.startedAt);
  writer.writeLong(offsets[6], object.totalSetsCompleted);
}

WorkoutSessionEntity _workoutSessionEntityDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = WorkoutSessionEntity();
  object.completedAt = reader.readDateTimeOrNull(offsets[0]);
  object.dayId = reader.readLong(offsets[1]);
  object.durationSeconds = reader.readLong(offsets[2]);
  object.id = id;
  object.isCompleted = reader.readBool(offsets[3]);
  object.programId = reader.readLong(offsets[4]);
  object.startedAt = reader.readDateTime(offsets[5]);
  object.totalSetsCompleted = reader.readLong(offsets[6]);
  return object;
}

P _workoutSessionEntityDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readDateTimeOrNull(offset)) as P;
    case 1:
      return (reader.readLong(offset)) as P;
    case 2:
      return (reader.readLong(offset)) as P;
    case 3:
      return (reader.readBool(offset)) as P;
    case 4:
      return (reader.readLong(offset)) as P;
    case 5:
      return (reader.readDateTime(offset)) as P;
    case 6:
      return (reader.readLong(offset)) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

Id _workoutSessionEntityGetId(WorkoutSessionEntity object) {
  return object.id;
}

List<IsarLinkBase<dynamic>> _workoutSessionEntityGetLinks(
    WorkoutSessionEntity object) {
  return [];
}

void _workoutSessionEntityAttach(
    IsarCollection<dynamic> col, Id id, WorkoutSessionEntity object) {
  object.id = id;
}

extension WorkoutSessionEntityQueryWhereSort
    on QueryBuilder<WorkoutSessionEntity, WorkoutSessionEntity, QWhere> {
  QueryBuilder<WorkoutSessionEntity, WorkoutSessionEntity, QAfterWhere>
      anyId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }
}

extension WorkoutSessionEntityQueryWhere
    on QueryBuilder<WorkoutSessionEntity, WorkoutSessionEntity, QWhereClause> {
  QueryBuilder<WorkoutSessionEntity, WorkoutSessionEntity, QAfterWhereClause>
      idEqualTo(Id id) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(
        lower: id,
        upper: id,
      ));
    });
  }

  QueryBuilder<WorkoutSessionEntity, WorkoutSessionEntity, QAfterWhereClause>
      idNotEqualTo(Id id) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(
              IdWhereClause.lessThan(upper: id, includeUpper: false),
            )
            .addWhereClause(
              IdWhereClause.greaterThan(lower: id, includeLower: false),
            );
      } else {
        return query
            .addWhereClause(
              IdWhereClause.greaterThan(lower: id, includeLower: false),
            )
            .addWhereClause(
              IdWhereClause.lessThan(upper: id, includeUpper: false),
            );
      }
    });
  }

  QueryBuilder<WorkoutSessionEntity, WorkoutSessionEntity, QAfterWhereClause>
      idGreaterThan(Id id, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: id, includeLower: include),
      );
    });
  }

  QueryBuilder<WorkoutSessionEntity, WorkoutSessionEntity, QAfterWhereClause>
      idLessThan(Id id, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: id, includeUpper: include),
      );
    });
  }

  QueryBuilder<WorkoutSessionEntity, WorkoutSessionEntity, QAfterWhereClause>
      idBetween(
    Id lowerId,
    Id upperId, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(
        lower: lowerId,
        includeLower: includeLower,
        upper: upperId,
        includeUpper: includeUpper,
      ));
    });
  }
}

extension WorkoutSessionEntityQueryFilter on QueryBuilder<WorkoutSessionEntity,
    WorkoutSessionEntity, QFilterCondition> {
  QueryBuilder<WorkoutSessionEntity, WorkoutSessionEntity,
      QAfterFilterCondition> completedAtIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'completedAt',
      ));
    });
  }

  QueryBuilder<WorkoutSessionEntity, WorkoutSessionEntity,
      QAfterFilterCondition> completedAtIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'completedAt',
      ));
    });
  }

  QueryBuilder<WorkoutSessionEntity, WorkoutSessionEntity,
      QAfterFilterCondition> completedAtEqualTo(DateTime? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'completedAt',
        value: value,
      ));
    });
  }

  QueryBuilder<WorkoutSessionEntity, WorkoutSessionEntity,
      QAfterFilterCondition> completedAtGreaterThan(
    DateTime? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'completedAt',
        value: value,
      ));
    });
  }

  QueryBuilder<WorkoutSessionEntity, WorkoutSessionEntity,
      QAfterFilterCondition> completedAtLessThan(
    DateTime? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'completedAt',
        value: value,
      ));
    });
  }

  QueryBuilder<WorkoutSessionEntity, WorkoutSessionEntity,
      QAfterFilterCondition> completedAtBetween(
    DateTime? lower,
    DateTime? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'completedAt',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<WorkoutSessionEntity, WorkoutSessionEntity,
      QAfterFilterCondition> dayIdEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'dayId',
        value: value,
      ));
    });
  }

  QueryBuilder<WorkoutSessionEntity, WorkoutSessionEntity,
      QAfterFilterCondition> dayIdGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'dayId',
        value: value,
      ));
    });
  }

  QueryBuilder<WorkoutSessionEntity, WorkoutSessionEntity,
      QAfterFilterCondition> dayIdLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'dayId',
        value: value,
      ));
    });
  }

  QueryBuilder<WorkoutSessionEntity, WorkoutSessionEntity,
      QAfterFilterCondition> dayIdBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'dayId',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<WorkoutSessionEntity, WorkoutSessionEntity,
      QAfterFilterCondition> durationSecondsEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'durationSeconds',
        value: value,
      ));
    });
  }

  QueryBuilder<WorkoutSessionEntity, WorkoutSessionEntity,
      QAfterFilterCondition> durationSecondsGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'durationSeconds',
        value: value,
      ));
    });
  }

  QueryBuilder<WorkoutSessionEntity, WorkoutSessionEntity,
      QAfterFilterCondition> durationSecondsLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'durationSeconds',
        value: value,
      ));
    });
  }

  QueryBuilder<WorkoutSessionEntity, WorkoutSessionEntity,
      QAfterFilterCondition> durationSecondsBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'durationSeconds',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<WorkoutSessionEntity, WorkoutSessionEntity,
      QAfterFilterCondition> idEqualTo(Id value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<WorkoutSessionEntity, WorkoutSessionEntity,
      QAfterFilterCondition> idGreaterThan(
    Id value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<WorkoutSessionEntity, WorkoutSessionEntity,
      QAfterFilterCondition> idLessThan(
    Id value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<WorkoutSessionEntity, WorkoutSessionEntity,
      QAfterFilterCondition> idBetween(
    Id lower,
    Id upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'id',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<WorkoutSessionEntity, WorkoutSessionEntity,
      QAfterFilterCondition> isCompletedEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'isCompleted',
        value: value,
      ));
    });
  }

  QueryBuilder<WorkoutSessionEntity, WorkoutSessionEntity,
      QAfterFilterCondition> programIdEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'programId',
        value: value,
      ));
    });
  }

  QueryBuilder<WorkoutSessionEntity, WorkoutSessionEntity,
      QAfterFilterCondition> programIdGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'programId',
        value: value,
      ));
    });
  }

  QueryBuilder<WorkoutSessionEntity, WorkoutSessionEntity,
      QAfterFilterCondition> programIdLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'programId',
        value: value,
      ));
    });
  }

  QueryBuilder<WorkoutSessionEntity, WorkoutSessionEntity,
      QAfterFilterCondition> programIdBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'programId',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<WorkoutSessionEntity, WorkoutSessionEntity,
      QAfterFilterCondition> startedAtEqualTo(DateTime value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'startedAt',
        value: value,
      ));
    });
  }

  QueryBuilder<WorkoutSessionEntity, WorkoutSessionEntity,
      QAfterFilterCondition> startedAtGreaterThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'startedAt',
        value: value,
      ));
    });
  }

  QueryBuilder<WorkoutSessionEntity, WorkoutSessionEntity,
      QAfterFilterCondition> startedAtLessThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'startedAt',
        value: value,
      ));
    });
  }

  QueryBuilder<WorkoutSessionEntity, WorkoutSessionEntity,
      QAfterFilterCondition> startedAtBetween(
    DateTime lower,
    DateTime upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'startedAt',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<WorkoutSessionEntity, WorkoutSessionEntity,
      QAfterFilterCondition> totalSetsCompletedEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'totalSetsCompleted',
        value: value,
      ));
    });
  }

  QueryBuilder<WorkoutSessionEntity, WorkoutSessionEntity,
      QAfterFilterCondition> totalSetsCompletedGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'totalSetsCompleted',
        value: value,
      ));
    });
  }

  QueryBuilder<WorkoutSessionEntity, WorkoutSessionEntity,
      QAfterFilterCondition> totalSetsCompletedLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'totalSetsCompleted',
        value: value,
      ));
    });
  }

  QueryBuilder<WorkoutSessionEntity, WorkoutSessionEntity,
      QAfterFilterCondition> totalSetsCompletedBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'totalSetsCompleted',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }
}

extension WorkoutSessionEntityQueryObject on QueryBuilder<WorkoutSessionEntity,
    WorkoutSessionEntity, QFilterCondition> {}

extension WorkoutSessionEntityQueryLinks on QueryBuilder<WorkoutSessionEntity,
    WorkoutSessionEntity, QFilterCondition> {}

extension WorkoutSessionEntityQuerySortBy
    on QueryBuilder<WorkoutSessionEntity, WorkoutSessionEntity, QSortBy> {
  QueryBuilder<WorkoutSessionEntity, WorkoutSessionEntity, QAfterSortBy>
      sortByCompletedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'completedAt', Sort.asc);
    });
  }

  QueryBuilder<WorkoutSessionEntity, WorkoutSessionEntity, QAfterSortBy>
      sortByCompletedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'completedAt', Sort.desc);
    });
  }

  QueryBuilder<WorkoutSessionEntity, WorkoutSessionEntity, QAfterSortBy>
      sortByDayId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'dayId', Sort.asc);
    });
  }

  QueryBuilder<WorkoutSessionEntity, WorkoutSessionEntity, QAfterSortBy>
      sortByDayIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'dayId', Sort.desc);
    });
  }

  QueryBuilder<WorkoutSessionEntity, WorkoutSessionEntity, QAfterSortBy>
      sortByDurationSeconds() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'durationSeconds', Sort.asc);
    });
  }

  QueryBuilder<WorkoutSessionEntity, WorkoutSessionEntity, QAfterSortBy>
      sortByDurationSecondsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'durationSeconds', Sort.desc);
    });
  }

  QueryBuilder<WorkoutSessionEntity, WorkoutSessionEntity, QAfterSortBy>
      sortByIsCompleted() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isCompleted', Sort.asc);
    });
  }

  QueryBuilder<WorkoutSessionEntity, WorkoutSessionEntity, QAfterSortBy>
      sortByIsCompletedDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isCompleted', Sort.desc);
    });
  }

  QueryBuilder<WorkoutSessionEntity, WorkoutSessionEntity, QAfterSortBy>
      sortByProgramId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'programId', Sort.asc);
    });
  }

  QueryBuilder<WorkoutSessionEntity, WorkoutSessionEntity, QAfterSortBy>
      sortByProgramIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'programId', Sort.desc);
    });
  }

  QueryBuilder<WorkoutSessionEntity, WorkoutSessionEntity, QAfterSortBy>
      sortByStartedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'startedAt', Sort.asc);
    });
  }

  QueryBuilder<WorkoutSessionEntity, WorkoutSessionEntity, QAfterSortBy>
      sortByStartedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'startedAt', Sort.desc);
    });
  }

  QueryBuilder<WorkoutSessionEntity, WorkoutSessionEntity, QAfterSortBy>
      sortByTotalSetsCompleted() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'totalSetsCompleted', Sort.asc);
    });
  }

  QueryBuilder<WorkoutSessionEntity, WorkoutSessionEntity, QAfterSortBy>
      sortByTotalSetsCompletedDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'totalSetsCompleted', Sort.desc);
    });
  }
}

extension WorkoutSessionEntityQuerySortThenBy
    on QueryBuilder<WorkoutSessionEntity, WorkoutSessionEntity, QSortThenBy> {
  QueryBuilder<WorkoutSessionEntity, WorkoutSessionEntity, QAfterSortBy>
      thenByCompletedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'completedAt', Sort.asc);
    });
  }

  QueryBuilder<WorkoutSessionEntity, WorkoutSessionEntity, QAfterSortBy>
      thenByCompletedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'completedAt', Sort.desc);
    });
  }

  QueryBuilder<WorkoutSessionEntity, WorkoutSessionEntity, QAfterSortBy>
      thenByDayId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'dayId', Sort.asc);
    });
  }

  QueryBuilder<WorkoutSessionEntity, WorkoutSessionEntity, QAfterSortBy>
      thenByDayIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'dayId', Sort.desc);
    });
  }

  QueryBuilder<WorkoutSessionEntity, WorkoutSessionEntity, QAfterSortBy>
      thenByDurationSeconds() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'durationSeconds', Sort.asc);
    });
  }

  QueryBuilder<WorkoutSessionEntity, WorkoutSessionEntity, QAfterSortBy>
      thenByDurationSecondsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'durationSeconds', Sort.desc);
    });
  }

  QueryBuilder<WorkoutSessionEntity, WorkoutSessionEntity, QAfterSortBy>
      thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<WorkoutSessionEntity, WorkoutSessionEntity, QAfterSortBy>
      thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }

  QueryBuilder<WorkoutSessionEntity, WorkoutSessionEntity, QAfterSortBy>
      thenByIsCompleted() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isCompleted', Sort.asc);
    });
  }

  QueryBuilder<WorkoutSessionEntity, WorkoutSessionEntity, QAfterSortBy>
      thenByIsCompletedDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isCompleted', Sort.desc);
    });
  }

  QueryBuilder<WorkoutSessionEntity, WorkoutSessionEntity, QAfterSortBy>
      thenByProgramId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'programId', Sort.asc);
    });
  }

  QueryBuilder<WorkoutSessionEntity, WorkoutSessionEntity, QAfterSortBy>
      thenByProgramIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'programId', Sort.desc);
    });
  }

  QueryBuilder<WorkoutSessionEntity, WorkoutSessionEntity, QAfterSortBy>
      thenByStartedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'startedAt', Sort.asc);
    });
  }

  QueryBuilder<WorkoutSessionEntity, WorkoutSessionEntity, QAfterSortBy>
      thenByStartedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'startedAt', Sort.desc);
    });
  }

  QueryBuilder<WorkoutSessionEntity, WorkoutSessionEntity, QAfterSortBy>
      thenByTotalSetsCompleted() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'totalSetsCompleted', Sort.asc);
    });
  }

  QueryBuilder<WorkoutSessionEntity, WorkoutSessionEntity, QAfterSortBy>
      thenByTotalSetsCompletedDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'totalSetsCompleted', Sort.desc);
    });
  }
}

extension WorkoutSessionEntityQueryWhereDistinct
    on QueryBuilder<WorkoutSessionEntity, WorkoutSessionEntity, QDistinct> {
  QueryBuilder<WorkoutSessionEntity, WorkoutSessionEntity, QDistinct>
      distinctByCompletedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'completedAt');
    });
  }

  QueryBuilder<WorkoutSessionEntity, WorkoutSessionEntity, QDistinct>
      distinctByDayId() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'dayId');
    });
  }

  QueryBuilder<WorkoutSessionEntity, WorkoutSessionEntity, QDistinct>
      distinctByDurationSeconds() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'durationSeconds');
    });
  }

  QueryBuilder<WorkoutSessionEntity, WorkoutSessionEntity, QDistinct>
      distinctByIsCompleted() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'isCompleted');
    });
  }

  QueryBuilder<WorkoutSessionEntity, WorkoutSessionEntity, QDistinct>
      distinctByProgramId() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'programId');
    });
  }

  QueryBuilder<WorkoutSessionEntity, WorkoutSessionEntity, QDistinct>
      distinctByStartedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'startedAt');
    });
  }

  QueryBuilder<WorkoutSessionEntity, WorkoutSessionEntity, QDistinct>
      distinctByTotalSetsCompleted() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'totalSetsCompleted');
    });
  }
}

extension WorkoutSessionEntityQueryProperty on QueryBuilder<
    WorkoutSessionEntity, WorkoutSessionEntity, QQueryProperty> {
  QueryBuilder<WorkoutSessionEntity, int, QQueryOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'id');
    });
  }

  QueryBuilder<WorkoutSessionEntity, DateTime?, QQueryOperations>
      completedAtProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'completedAt');
    });
  }

  QueryBuilder<WorkoutSessionEntity, int, QQueryOperations> dayIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'dayId');
    });
  }

  QueryBuilder<WorkoutSessionEntity, int, QQueryOperations>
      durationSecondsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'durationSeconds');
    });
  }

  QueryBuilder<WorkoutSessionEntity, bool, QQueryOperations>
      isCompletedProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'isCompleted');
    });
  }

  QueryBuilder<WorkoutSessionEntity, int, QQueryOperations>
      programIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'programId');
    });
  }

  QueryBuilder<WorkoutSessionEntity, DateTime, QQueryOperations>
      startedAtProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'startedAt');
    });
  }

  QueryBuilder<WorkoutSessionEntity, int, QQueryOperations>
      totalSetsCompletedProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'totalSetsCompleted');
    });
  }
}
