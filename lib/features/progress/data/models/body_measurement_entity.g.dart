// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'body_measurement_entity.dart';

// **************************************************************************
// IsarCollectionGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types

extension GetBodyMeasurementEntityCollection on Isar {
  IsarCollection<BodyMeasurementEntity> get bodyMeasurementEntitys =>
      this.collection();
}

const BodyMeasurementEntitySchema = CollectionSchema(
  name: r'BodyMeasurementEntity',
  id: 6040660647702983784,
  properties: {
    r'arm': PropertySchema(
      id: 0,
      name: r'arm',
      type: IsarType.double,
    ),
    r'calf': PropertySchema(
      id: 1,
      name: r'calf',
      type: IsarType.double,
    ),
    r'chest': PropertySchema(
      id: 2,
      name: r'chest',
      type: IsarType.double,
    ),
    r'date': PropertySchema(
      id: 3,
      name: r'date',
      type: IsarType.dateTime,
    ),
    r'thigh': PropertySchema(
      id: 4,
      name: r'thigh',
      type: IsarType.double,
    ),
    r'waist': PropertySchema(
      id: 5,
      name: r'waist',
      type: IsarType.double,
    ),
    r'weight': PropertySchema(
      id: 6,
      name: r'weight',
      type: IsarType.double,
    )
  },
  estimateSize: _bodyMeasurementEntityEstimateSize,
  serialize: _bodyMeasurementEntitySerialize,
  deserialize: _bodyMeasurementEntityDeserialize,
  deserializeProp: _bodyMeasurementEntityDeserializeProp,
  idName: r'id',
  indexes: {},
  links: {},
  embeddedSchemas: {},
  getId: _bodyMeasurementEntityGetId,
  getLinks: _bodyMeasurementEntityGetLinks,
  attach: _bodyMeasurementEntityAttach,
  version: '3.1.0+1',
);

int _bodyMeasurementEntityEstimateSize(
  BodyMeasurementEntity object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  return bytesCount;
}

void _bodyMeasurementEntitySerialize(
  BodyMeasurementEntity object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeDouble(offsets[0], object.arm);
  writer.writeDouble(offsets[1], object.calf);
  writer.writeDouble(offsets[2], object.chest);
  writer.writeDateTime(offsets[3], object.date);
  writer.writeDouble(offsets[4], object.thigh);
  writer.writeDouble(offsets[5], object.waist);
  writer.writeDouble(offsets[6], object.weight);
}

BodyMeasurementEntity _bodyMeasurementEntityDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = BodyMeasurementEntity();
  object.arm = reader.readDoubleOrNull(offsets[0]);
  object.calf = reader.readDoubleOrNull(offsets[1]);
  object.chest = reader.readDoubleOrNull(offsets[2]);
  object.date = reader.readDateTime(offsets[3]);
  object.id = id;
  object.thigh = reader.readDoubleOrNull(offsets[4]);
  object.waist = reader.readDoubleOrNull(offsets[5]);
  object.weight = reader.readDoubleOrNull(offsets[6]);
  return object;
}

P _bodyMeasurementEntityDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readDoubleOrNull(offset)) as P;
    case 1:
      return (reader.readDoubleOrNull(offset)) as P;
    case 2:
      return (reader.readDoubleOrNull(offset)) as P;
    case 3:
      return (reader.readDateTime(offset)) as P;
    case 4:
      return (reader.readDoubleOrNull(offset)) as P;
    case 5:
      return (reader.readDoubleOrNull(offset)) as P;
    case 6:
      return (reader.readDoubleOrNull(offset)) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

Id _bodyMeasurementEntityGetId(BodyMeasurementEntity object) {
  return object.id;
}

List<IsarLinkBase<dynamic>> _bodyMeasurementEntityGetLinks(
    BodyMeasurementEntity object) {
  return [];
}

void _bodyMeasurementEntityAttach(
    IsarCollection<dynamic> col, Id id, BodyMeasurementEntity object) {
  object.id = id;
}

extension BodyMeasurementEntityQueryWhereSort
    on QueryBuilder<BodyMeasurementEntity, BodyMeasurementEntity, QWhere> {
  QueryBuilder<BodyMeasurementEntity, BodyMeasurementEntity, QAfterWhere>
      anyId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }
}

extension BodyMeasurementEntityQueryWhere on QueryBuilder<BodyMeasurementEntity,
    BodyMeasurementEntity, QWhereClause> {
  QueryBuilder<BodyMeasurementEntity, BodyMeasurementEntity, QAfterWhereClause>
      idEqualTo(Id id) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(
        lower: id,
        upper: id,
      ));
    });
  }

  QueryBuilder<BodyMeasurementEntity, BodyMeasurementEntity, QAfterWhereClause>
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

  QueryBuilder<BodyMeasurementEntity, BodyMeasurementEntity, QAfterWhereClause>
      idGreaterThan(Id id, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: id, includeLower: include),
      );
    });
  }

  QueryBuilder<BodyMeasurementEntity, BodyMeasurementEntity, QAfterWhereClause>
      idLessThan(Id id, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: id, includeUpper: include),
      );
    });
  }

  QueryBuilder<BodyMeasurementEntity, BodyMeasurementEntity, QAfterWhereClause>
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

extension BodyMeasurementEntityQueryFilter on QueryBuilder<
    BodyMeasurementEntity, BodyMeasurementEntity, QFilterCondition> {
  QueryBuilder<BodyMeasurementEntity, BodyMeasurementEntity,
      QAfterFilterCondition> armIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'arm',
      ));
    });
  }

  QueryBuilder<BodyMeasurementEntity, BodyMeasurementEntity,
      QAfterFilterCondition> armIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'arm',
      ));
    });
  }

  QueryBuilder<BodyMeasurementEntity, BodyMeasurementEntity,
      QAfterFilterCondition> armEqualTo(
    double? value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'arm',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<BodyMeasurementEntity, BodyMeasurementEntity,
      QAfterFilterCondition> armGreaterThan(
    double? value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'arm',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<BodyMeasurementEntity, BodyMeasurementEntity,
      QAfterFilterCondition> armLessThan(
    double? value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'arm',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<BodyMeasurementEntity, BodyMeasurementEntity,
      QAfterFilterCondition> armBetween(
    double? lower,
    double? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'arm',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<BodyMeasurementEntity, BodyMeasurementEntity,
      QAfterFilterCondition> calfIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'calf',
      ));
    });
  }

  QueryBuilder<BodyMeasurementEntity, BodyMeasurementEntity,
      QAfterFilterCondition> calfIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'calf',
      ));
    });
  }

  QueryBuilder<BodyMeasurementEntity, BodyMeasurementEntity,
      QAfterFilterCondition> calfEqualTo(
    double? value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'calf',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<BodyMeasurementEntity, BodyMeasurementEntity,
      QAfterFilterCondition> calfGreaterThan(
    double? value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'calf',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<BodyMeasurementEntity, BodyMeasurementEntity,
      QAfterFilterCondition> calfLessThan(
    double? value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'calf',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<BodyMeasurementEntity, BodyMeasurementEntity,
      QAfterFilterCondition> calfBetween(
    double? lower,
    double? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'calf',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<BodyMeasurementEntity, BodyMeasurementEntity,
      QAfterFilterCondition> chestIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'chest',
      ));
    });
  }

  QueryBuilder<BodyMeasurementEntity, BodyMeasurementEntity,
      QAfterFilterCondition> chestIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'chest',
      ));
    });
  }

  QueryBuilder<BodyMeasurementEntity, BodyMeasurementEntity,
      QAfterFilterCondition> chestEqualTo(
    double? value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'chest',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<BodyMeasurementEntity, BodyMeasurementEntity,
      QAfterFilterCondition> chestGreaterThan(
    double? value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'chest',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<BodyMeasurementEntity, BodyMeasurementEntity,
      QAfterFilterCondition> chestLessThan(
    double? value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'chest',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<BodyMeasurementEntity, BodyMeasurementEntity,
      QAfterFilterCondition> chestBetween(
    double? lower,
    double? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'chest',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<BodyMeasurementEntity, BodyMeasurementEntity,
      QAfterFilterCondition> dateEqualTo(DateTime value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'date',
        value: value,
      ));
    });
  }

  QueryBuilder<BodyMeasurementEntity, BodyMeasurementEntity,
      QAfterFilterCondition> dateGreaterThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'date',
        value: value,
      ));
    });
  }

  QueryBuilder<BodyMeasurementEntity, BodyMeasurementEntity,
      QAfterFilterCondition> dateLessThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'date',
        value: value,
      ));
    });
  }

  QueryBuilder<BodyMeasurementEntity, BodyMeasurementEntity,
      QAfterFilterCondition> dateBetween(
    DateTime lower,
    DateTime upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'date',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<BodyMeasurementEntity, BodyMeasurementEntity,
      QAfterFilterCondition> idEqualTo(Id value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<BodyMeasurementEntity, BodyMeasurementEntity,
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

  QueryBuilder<BodyMeasurementEntity, BodyMeasurementEntity,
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

  QueryBuilder<BodyMeasurementEntity, BodyMeasurementEntity,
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

  QueryBuilder<BodyMeasurementEntity, BodyMeasurementEntity,
      QAfterFilterCondition> thighIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'thigh',
      ));
    });
  }

  QueryBuilder<BodyMeasurementEntity, BodyMeasurementEntity,
      QAfterFilterCondition> thighIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'thigh',
      ));
    });
  }

  QueryBuilder<BodyMeasurementEntity, BodyMeasurementEntity,
      QAfterFilterCondition> thighEqualTo(
    double? value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'thigh',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<BodyMeasurementEntity, BodyMeasurementEntity,
      QAfterFilterCondition> thighGreaterThan(
    double? value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'thigh',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<BodyMeasurementEntity, BodyMeasurementEntity,
      QAfterFilterCondition> thighLessThan(
    double? value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'thigh',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<BodyMeasurementEntity, BodyMeasurementEntity,
      QAfterFilterCondition> thighBetween(
    double? lower,
    double? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'thigh',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<BodyMeasurementEntity, BodyMeasurementEntity,
      QAfterFilterCondition> waistIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'waist',
      ));
    });
  }

  QueryBuilder<BodyMeasurementEntity, BodyMeasurementEntity,
      QAfterFilterCondition> waistIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'waist',
      ));
    });
  }

  QueryBuilder<BodyMeasurementEntity, BodyMeasurementEntity,
      QAfterFilterCondition> waistEqualTo(
    double? value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'waist',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<BodyMeasurementEntity, BodyMeasurementEntity,
      QAfterFilterCondition> waistGreaterThan(
    double? value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'waist',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<BodyMeasurementEntity, BodyMeasurementEntity,
      QAfterFilterCondition> waistLessThan(
    double? value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'waist',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<BodyMeasurementEntity, BodyMeasurementEntity,
      QAfterFilterCondition> waistBetween(
    double? lower,
    double? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'waist',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<BodyMeasurementEntity, BodyMeasurementEntity,
      QAfterFilterCondition> weightIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'weight',
      ));
    });
  }

  QueryBuilder<BodyMeasurementEntity, BodyMeasurementEntity,
      QAfterFilterCondition> weightIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'weight',
      ));
    });
  }

  QueryBuilder<BodyMeasurementEntity, BodyMeasurementEntity,
      QAfterFilterCondition> weightEqualTo(
    double? value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'weight',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<BodyMeasurementEntity, BodyMeasurementEntity,
      QAfterFilterCondition> weightGreaterThan(
    double? value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'weight',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<BodyMeasurementEntity, BodyMeasurementEntity,
      QAfterFilterCondition> weightLessThan(
    double? value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'weight',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<BodyMeasurementEntity, BodyMeasurementEntity,
      QAfterFilterCondition> weightBetween(
    double? lower,
    double? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'weight',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        epsilon: epsilon,
      ));
    });
  }
}

extension BodyMeasurementEntityQueryObject on QueryBuilder<
    BodyMeasurementEntity, BodyMeasurementEntity, QFilterCondition> {}

extension BodyMeasurementEntityQueryLinks on QueryBuilder<BodyMeasurementEntity,
    BodyMeasurementEntity, QFilterCondition> {}

extension BodyMeasurementEntityQuerySortBy
    on QueryBuilder<BodyMeasurementEntity, BodyMeasurementEntity, QSortBy> {
  QueryBuilder<BodyMeasurementEntity, BodyMeasurementEntity, QAfterSortBy>
      sortByArm() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'arm', Sort.asc);
    });
  }

  QueryBuilder<BodyMeasurementEntity, BodyMeasurementEntity, QAfterSortBy>
      sortByArmDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'arm', Sort.desc);
    });
  }

  QueryBuilder<BodyMeasurementEntity, BodyMeasurementEntity, QAfterSortBy>
      sortByCalf() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'calf', Sort.asc);
    });
  }

  QueryBuilder<BodyMeasurementEntity, BodyMeasurementEntity, QAfterSortBy>
      sortByCalfDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'calf', Sort.desc);
    });
  }

  QueryBuilder<BodyMeasurementEntity, BodyMeasurementEntity, QAfterSortBy>
      sortByChest() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'chest', Sort.asc);
    });
  }

  QueryBuilder<BodyMeasurementEntity, BodyMeasurementEntity, QAfterSortBy>
      sortByChestDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'chest', Sort.desc);
    });
  }

  QueryBuilder<BodyMeasurementEntity, BodyMeasurementEntity, QAfterSortBy>
      sortByDate() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'date', Sort.asc);
    });
  }

  QueryBuilder<BodyMeasurementEntity, BodyMeasurementEntity, QAfterSortBy>
      sortByDateDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'date', Sort.desc);
    });
  }

  QueryBuilder<BodyMeasurementEntity, BodyMeasurementEntity, QAfterSortBy>
      sortByThigh() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'thigh', Sort.asc);
    });
  }

  QueryBuilder<BodyMeasurementEntity, BodyMeasurementEntity, QAfterSortBy>
      sortByThighDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'thigh', Sort.desc);
    });
  }

  QueryBuilder<BodyMeasurementEntity, BodyMeasurementEntity, QAfterSortBy>
      sortByWaist() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'waist', Sort.asc);
    });
  }

  QueryBuilder<BodyMeasurementEntity, BodyMeasurementEntity, QAfterSortBy>
      sortByWaistDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'waist', Sort.desc);
    });
  }

  QueryBuilder<BodyMeasurementEntity, BodyMeasurementEntity, QAfterSortBy>
      sortByWeight() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'weight', Sort.asc);
    });
  }

  QueryBuilder<BodyMeasurementEntity, BodyMeasurementEntity, QAfterSortBy>
      sortByWeightDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'weight', Sort.desc);
    });
  }
}

extension BodyMeasurementEntityQuerySortThenBy
    on QueryBuilder<BodyMeasurementEntity, BodyMeasurementEntity, QSortThenBy> {
  QueryBuilder<BodyMeasurementEntity, BodyMeasurementEntity, QAfterSortBy>
      thenByArm() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'arm', Sort.asc);
    });
  }

  QueryBuilder<BodyMeasurementEntity, BodyMeasurementEntity, QAfterSortBy>
      thenByArmDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'arm', Sort.desc);
    });
  }

  QueryBuilder<BodyMeasurementEntity, BodyMeasurementEntity, QAfterSortBy>
      thenByCalf() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'calf', Sort.asc);
    });
  }

  QueryBuilder<BodyMeasurementEntity, BodyMeasurementEntity, QAfterSortBy>
      thenByCalfDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'calf', Sort.desc);
    });
  }

  QueryBuilder<BodyMeasurementEntity, BodyMeasurementEntity, QAfterSortBy>
      thenByChest() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'chest', Sort.asc);
    });
  }

  QueryBuilder<BodyMeasurementEntity, BodyMeasurementEntity, QAfterSortBy>
      thenByChestDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'chest', Sort.desc);
    });
  }

  QueryBuilder<BodyMeasurementEntity, BodyMeasurementEntity, QAfterSortBy>
      thenByDate() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'date', Sort.asc);
    });
  }

  QueryBuilder<BodyMeasurementEntity, BodyMeasurementEntity, QAfterSortBy>
      thenByDateDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'date', Sort.desc);
    });
  }

  QueryBuilder<BodyMeasurementEntity, BodyMeasurementEntity, QAfterSortBy>
      thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<BodyMeasurementEntity, BodyMeasurementEntity, QAfterSortBy>
      thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }

  QueryBuilder<BodyMeasurementEntity, BodyMeasurementEntity, QAfterSortBy>
      thenByThigh() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'thigh', Sort.asc);
    });
  }

  QueryBuilder<BodyMeasurementEntity, BodyMeasurementEntity, QAfterSortBy>
      thenByThighDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'thigh', Sort.desc);
    });
  }

  QueryBuilder<BodyMeasurementEntity, BodyMeasurementEntity, QAfterSortBy>
      thenByWaist() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'waist', Sort.asc);
    });
  }

  QueryBuilder<BodyMeasurementEntity, BodyMeasurementEntity, QAfterSortBy>
      thenByWaistDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'waist', Sort.desc);
    });
  }

  QueryBuilder<BodyMeasurementEntity, BodyMeasurementEntity, QAfterSortBy>
      thenByWeight() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'weight', Sort.asc);
    });
  }

  QueryBuilder<BodyMeasurementEntity, BodyMeasurementEntity, QAfterSortBy>
      thenByWeightDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'weight', Sort.desc);
    });
  }
}

extension BodyMeasurementEntityQueryWhereDistinct
    on QueryBuilder<BodyMeasurementEntity, BodyMeasurementEntity, QDistinct> {
  QueryBuilder<BodyMeasurementEntity, BodyMeasurementEntity, QDistinct>
      distinctByArm() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'arm');
    });
  }

  QueryBuilder<BodyMeasurementEntity, BodyMeasurementEntity, QDistinct>
      distinctByCalf() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'calf');
    });
  }

  QueryBuilder<BodyMeasurementEntity, BodyMeasurementEntity, QDistinct>
      distinctByChest() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'chest');
    });
  }

  QueryBuilder<BodyMeasurementEntity, BodyMeasurementEntity, QDistinct>
      distinctByDate() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'date');
    });
  }

  QueryBuilder<BodyMeasurementEntity, BodyMeasurementEntity, QDistinct>
      distinctByThigh() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'thigh');
    });
  }

  QueryBuilder<BodyMeasurementEntity, BodyMeasurementEntity, QDistinct>
      distinctByWaist() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'waist');
    });
  }

  QueryBuilder<BodyMeasurementEntity, BodyMeasurementEntity, QDistinct>
      distinctByWeight() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'weight');
    });
  }
}

extension BodyMeasurementEntityQueryProperty on QueryBuilder<
    BodyMeasurementEntity, BodyMeasurementEntity, QQueryProperty> {
  QueryBuilder<BodyMeasurementEntity, int, QQueryOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'id');
    });
  }

  QueryBuilder<BodyMeasurementEntity, double?, QQueryOperations> armProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'arm');
    });
  }

  QueryBuilder<BodyMeasurementEntity, double?, QQueryOperations>
      calfProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'calf');
    });
  }

  QueryBuilder<BodyMeasurementEntity, double?, QQueryOperations>
      chestProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'chest');
    });
  }

  QueryBuilder<BodyMeasurementEntity, DateTime, QQueryOperations>
      dateProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'date');
    });
  }

  QueryBuilder<BodyMeasurementEntity, double?, QQueryOperations>
      thighProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'thigh');
    });
  }

  QueryBuilder<BodyMeasurementEntity, double?, QQueryOperations>
      waistProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'waist');
    });
  }

  QueryBuilder<BodyMeasurementEntity, double?, QQueryOperations>
      weightProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'weight');
    });
  }
}
