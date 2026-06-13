// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'program_day_entity.dart';

// **************************************************************************
// IsarCollectionGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types

extension GetProgramDayEntityCollection on Isar {
  IsarCollection<ProgramDayEntity> get programDayEntitys => this.collection();
}

const ProgramDayEntitySchema = CollectionSchema(
  name: r'ProgramDayEntity',
  id: -733685422232432790,
  properties: {
    r'dayNumber': PropertySchema(
      id: 0,
      name: r'dayNumber',
      type: IsarType.long,
    ),
    r'focus': PropertySchema(
      id: 1,
      name: r'focus',
      type: IsarType.string,
    ),
    r'isRestDay': PropertySchema(
      id: 2,
      name: r'isRestDay',
      type: IsarType.bool,
    ),
    r'programId': PropertySchema(
      id: 3,
      name: r'programId',
      type: IsarType.long,
    )
  },
  estimateSize: _programDayEntityEstimateSize,
  serialize: _programDayEntitySerialize,
  deserialize: _programDayEntityDeserialize,
  deserializeProp: _programDayEntityDeserializeProp,
  idName: r'id',
  indexes: {},
  links: {},
  embeddedSchemas: {},
  getId: _programDayEntityGetId,
  getLinks: _programDayEntityGetLinks,
  attach: _programDayEntityAttach,
  version: '3.1.0+1',
);

int _programDayEntityEstimateSize(
  ProgramDayEntity object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  bytesCount += 3 + object.focus.length * 3;
  return bytesCount;
}

void _programDayEntitySerialize(
  ProgramDayEntity object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeLong(offsets[0], object.dayNumber);
  writer.writeString(offsets[1], object.focus);
  writer.writeBool(offsets[2], object.isRestDay);
  writer.writeLong(offsets[3], object.programId);
}

ProgramDayEntity _programDayEntityDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = ProgramDayEntity();
  object.dayNumber = reader.readLong(offsets[0]);
  object.focus = reader.readString(offsets[1]);
  object.id = id;
  object.isRestDay = reader.readBool(offsets[2]);
  object.programId = reader.readLong(offsets[3]);
  return object;
}

P _programDayEntityDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readLong(offset)) as P;
    case 1:
      return (reader.readString(offset)) as P;
    case 2:
      return (reader.readBool(offset)) as P;
    case 3:
      return (reader.readLong(offset)) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

Id _programDayEntityGetId(ProgramDayEntity object) {
  return object.id;
}

List<IsarLinkBase<dynamic>> _programDayEntityGetLinks(ProgramDayEntity object) {
  return [];
}

void _programDayEntityAttach(
    IsarCollection<dynamic> col, Id id, ProgramDayEntity object) {
  object.id = id;
}

extension ProgramDayEntityQueryWhereSort
    on QueryBuilder<ProgramDayEntity, ProgramDayEntity, QWhere> {
  QueryBuilder<ProgramDayEntity, ProgramDayEntity, QAfterWhere> anyId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }
}

extension ProgramDayEntityQueryWhere
    on QueryBuilder<ProgramDayEntity, ProgramDayEntity, QWhereClause> {
  QueryBuilder<ProgramDayEntity, ProgramDayEntity, QAfterWhereClause> idEqualTo(
      Id id) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(
        lower: id,
        upper: id,
      ));
    });
  }

  QueryBuilder<ProgramDayEntity, ProgramDayEntity, QAfterWhereClause>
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

  QueryBuilder<ProgramDayEntity, ProgramDayEntity, QAfterWhereClause>
      idGreaterThan(Id id, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: id, includeLower: include),
      );
    });
  }

  QueryBuilder<ProgramDayEntity, ProgramDayEntity, QAfterWhereClause>
      idLessThan(Id id, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: id, includeUpper: include),
      );
    });
  }

  QueryBuilder<ProgramDayEntity, ProgramDayEntity, QAfterWhereClause> idBetween(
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

extension ProgramDayEntityQueryFilter
    on QueryBuilder<ProgramDayEntity, ProgramDayEntity, QFilterCondition> {
  QueryBuilder<ProgramDayEntity, ProgramDayEntity, QAfterFilterCondition>
      dayNumberEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'dayNumber',
        value: value,
      ));
    });
  }

  QueryBuilder<ProgramDayEntity, ProgramDayEntity, QAfterFilterCondition>
      dayNumberGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'dayNumber',
        value: value,
      ));
    });
  }

  QueryBuilder<ProgramDayEntity, ProgramDayEntity, QAfterFilterCondition>
      dayNumberLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'dayNumber',
        value: value,
      ));
    });
  }

  QueryBuilder<ProgramDayEntity, ProgramDayEntity, QAfterFilterCondition>
      dayNumberBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'dayNumber',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<ProgramDayEntity, ProgramDayEntity, QAfterFilterCondition>
      focusEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'focus',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ProgramDayEntity, ProgramDayEntity, QAfterFilterCondition>
      focusGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'focus',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ProgramDayEntity, ProgramDayEntity, QAfterFilterCondition>
      focusLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'focus',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ProgramDayEntity, ProgramDayEntity, QAfterFilterCondition>
      focusBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'focus',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ProgramDayEntity, ProgramDayEntity, QAfterFilterCondition>
      focusStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'focus',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ProgramDayEntity, ProgramDayEntity, QAfterFilterCondition>
      focusEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'focus',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ProgramDayEntity, ProgramDayEntity, QAfterFilterCondition>
      focusContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'focus',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ProgramDayEntity, ProgramDayEntity, QAfterFilterCondition>
      focusMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'focus',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ProgramDayEntity, ProgramDayEntity, QAfterFilterCondition>
      focusIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'focus',
        value: '',
      ));
    });
  }

  QueryBuilder<ProgramDayEntity, ProgramDayEntity, QAfterFilterCondition>
      focusIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'focus',
        value: '',
      ));
    });
  }

  QueryBuilder<ProgramDayEntity, ProgramDayEntity, QAfterFilterCondition>
      idEqualTo(Id value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<ProgramDayEntity, ProgramDayEntity, QAfterFilterCondition>
      idGreaterThan(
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

  QueryBuilder<ProgramDayEntity, ProgramDayEntity, QAfterFilterCondition>
      idLessThan(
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

  QueryBuilder<ProgramDayEntity, ProgramDayEntity, QAfterFilterCondition>
      idBetween(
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

  QueryBuilder<ProgramDayEntity, ProgramDayEntity, QAfterFilterCondition>
      isRestDayEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'isRestDay',
        value: value,
      ));
    });
  }

  QueryBuilder<ProgramDayEntity, ProgramDayEntity, QAfterFilterCondition>
      programIdEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'programId',
        value: value,
      ));
    });
  }

  QueryBuilder<ProgramDayEntity, ProgramDayEntity, QAfterFilterCondition>
      programIdGreaterThan(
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

  QueryBuilder<ProgramDayEntity, ProgramDayEntity, QAfterFilterCondition>
      programIdLessThan(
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

  QueryBuilder<ProgramDayEntity, ProgramDayEntity, QAfterFilterCondition>
      programIdBetween(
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
}

extension ProgramDayEntityQueryObject
    on QueryBuilder<ProgramDayEntity, ProgramDayEntity, QFilterCondition> {}

extension ProgramDayEntityQueryLinks
    on QueryBuilder<ProgramDayEntity, ProgramDayEntity, QFilterCondition> {}

extension ProgramDayEntityQuerySortBy
    on QueryBuilder<ProgramDayEntity, ProgramDayEntity, QSortBy> {
  QueryBuilder<ProgramDayEntity, ProgramDayEntity, QAfterSortBy>
      sortByDayNumber() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'dayNumber', Sort.asc);
    });
  }

  QueryBuilder<ProgramDayEntity, ProgramDayEntity, QAfterSortBy>
      sortByDayNumberDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'dayNumber', Sort.desc);
    });
  }

  QueryBuilder<ProgramDayEntity, ProgramDayEntity, QAfterSortBy> sortByFocus() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'focus', Sort.asc);
    });
  }

  QueryBuilder<ProgramDayEntity, ProgramDayEntity, QAfterSortBy>
      sortByFocusDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'focus', Sort.desc);
    });
  }

  QueryBuilder<ProgramDayEntity, ProgramDayEntity, QAfterSortBy>
      sortByIsRestDay() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isRestDay', Sort.asc);
    });
  }

  QueryBuilder<ProgramDayEntity, ProgramDayEntity, QAfterSortBy>
      sortByIsRestDayDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isRestDay', Sort.desc);
    });
  }

  QueryBuilder<ProgramDayEntity, ProgramDayEntity, QAfterSortBy>
      sortByProgramId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'programId', Sort.asc);
    });
  }

  QueryBuilder<ProgramDayEntity, ProgramDayEntity, QAfterSortBy>
      sortByProgramIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'programId', Sort.desc);
    });
  }
}

extension ProgramDayEntityQuerySortThenBy
    on QueryBuilder<ProgramDayEntity, ProgramDayEntity, QSortThenBy> {
  QueryBuilder<ProgramDayEntity, ProgramDayEntity, QAfterSortBy>
      thenByDayNumber() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'dayNumber', Sort.asc);
    });
  }

  QueryBuilder<ProgramDayEntity, ProgramDayEntity, QAfterSortBy>
      thenByDayNumberDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'dayNumber', Sort.desc);
    });
  }

  QueryBuilder<ProgramDayEntity, ProgramDayEntity, QAfterSortBy> thenByFocus() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'focus', Sort.asc);
    });
  }

  QueryBuilder<ProgramDayEntity, ProgramDayEntity, QAfterSortBy>
      thenByFocusDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'focus', Sort.desc);
    });
  }

  QueryBuilder<ProgramDayEntity, ProgramDayEntity, QAfterSortBy> thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<ProgramDayEntity, ProgramDayEntity, QAfterSortBy>
      thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }

  QueryBuilder<ProgramDayEntity, ProgramDayEntity, QAfterSortBy>
      thenByIsRestDay() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isRestDay', Sort.asc);
    });
  }

  QueryBuilder<ProgramDayEntity, ProgramDayEntity, QAfterSortBy>
      thenByIsRestDayDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isRestDay', Sort.desc);
    });
  }

  QueryBuilder<ProgramDayEntity, ProgramDayEntity, QAfterSortBy>
      thenByProgramId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'programId', Sort.asc);
    });
  }

  QueryBuilder<ProgramDayEntity, ProgramDayEntity, QAfterSortBy>
      thenByProgramIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'programId', Sort.desc);
    });
  }
}

extension ProgramDayEntityQueryWhereDistinct
    on QueryBuilder<ProgramDayEntity, ProgramDayEntity, QDistinct> {
  QueryBuilder<ProgramDayEntity, ProgramDayEntity, QDistinct>
      distinctByDayNumber() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'dayNumber');
    });
  }

  QueryBuilder<ProgramDayEntity, ProgramDayEntity, QDistinct> distinctByFocus(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'focus', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<ProgramDayEntity, ProgramDayEntity, QDistinct>
      distinctByIsRestDay() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'isRestDay');
    });
  }

  QueryBuilder<ProgramDayEntity, ProgramDayEntity, QDistinct>
      distinctByProgramId() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'programId');
    });
  }
}

extension ProgramDayEntityQueryProperty
    on QueryBuilder<ProgramDayEntity, ProgramDayEntity, QQueryProperty> {
  QueryBuilder<ProgramDayEntity, int, QQueryOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'id');
    });
  }

  QueryBuilder<ProgramDayEntity, int, QQueryOperations> dayNumberProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'dayNumber');
    });
  }

  QueryBuilder<ProgramDayEntity, String, QQueryOperations> focusProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'focus');
    });
  }

  QueryBuilder<ProgramDayEntity, bool, QQueryOperations> isRestDayProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'isRestDay');
    });
  }

  QueryBuilder<ProgramDayEntity, int, QQueryOperations> programIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'programId');
    });
  }
}
