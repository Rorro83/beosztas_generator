// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'scheduler_settings.dart';

// **************************************************************************
// IsarCollectionGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types

extension GetSchedulerSettingsCollection on Isar {
  IsarCollection<SchedulerSettings> get schedulerSettings => this.collection();
}

const SchedulerSettingsSchema = CollectionSchema(
  name: r'SchedulerSettings',
  id: 4745870016696700720,
  properties: {
    r'fairnessEnabled': PropertySchema(
      id: 0,
      name: r'fairnessEnabled',
      type: IsarType.bool,
    ),
    r'restDaysEnabled': PropertySchema(
      id: 1,
      name: r'restDaysEnabled',
      type: IsarType.bool,
    ),
    r'weeklyLimitEnabled': PropertySchema(
      id: 2,
      name: r'weeklyLimitEnabled',
      type: IsarType.bool,
    ),
    r'workstationPriorityEnabled': PropertySchema(
      id: 3,
      name: r'workstationPriorityEnabled',
      type: IsarType.bool,
    ),
  },

  estimateSize: _schedulerSettingsEstimateSize,
  serialize: _schedulerSettingsSerialize,
  deserialize: _schedulerSettingsDeserialize,
  deserializeProp: _schedulerSettingsDeserializeProp,
  idName: r'isarId',
  indexes: {},
  links: {},
  embeddedSchemas: {},

  getId: _schedulerSettingsGetId,
  getLinks: _schedulerSettingsGetLinks,
  attach: _schedulerSettingsAttach,
  version: '3.3.0',
);

int _schedulerSettingsEstimateSize(
  SchedulerSettings object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  return bytesCount;
}

void _schedulerSettingsSerialize(
  SchedulerSettings object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeBool(offsets[0], object.fairnessEnabled);
  writer.writeBool(offsets[1], object.restDaysEnabled);
  writer.writeBool(offsets[2], object.weeklyLimitEnabled);
  writer.writeBool(offsets[3], object.workstationPriorityEnabled);
}

SchedulerSettings _schedulerSettingsDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = SchedulerSettings();
  object.fairnessEnabled = reader.readBool(offsets[0]);
  object.isarId = id;
  object.restDaysEnabled = reader.readBool(offsets[1]);
  object.weeklyLimitEnabled = reader.readBool(offsets[2]);
  object.workstationPriorityEnabled = reader.readBool(offsets[3]);
  return object;
}

P _schedulerSettingsDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readBool(offset)) as P;
    case 1:
      return (reader.readBool(offset)) as P;
    case 2:
      return (reader.readBool(offset)) as P;
    case 3:
      return (reader.readBool(offset)) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

Id _schedulerSettingsGetId(SchedulerSettings object) {
  return object.isarId;
}

List<IsarLinkBase<dynamic>> _schedulerSettingsGetLinks(
  SchedulerSettings object,
) {
  return [];
}

void _schedulerSettingsAttach(
  IsarCollection<dynamic> col,
  Id id,
  SchedulerSettings object,
) {
  object.isarId = id;
}

extension SchedulerSettingsQueryWhereSort
    on QueryBuilder<SchedulerSettings, SchedulerSettings, QWhere> {
  QueryBuilder<SchedulerSettings, SchedulerSettings, QAfterWhere> anyIsarId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }
}

extension SchedulerSettingsQueryWhere
    on QueryBuilder<SchedulerSettings, SchedulerSettings, QWhereClause> {
  QueryBuilder<SchedulerSettings, SchedulerSettings, QAfterWhereClause>
  isarIdEqualTo(Id isarId) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.between(lower: isarId, upper: isarId),
      );
    });
  }

  QueryBuilder<SchedulerSettings, SchedulerSettings, QAfterWhereClause>
  isarIdNotEqualTo(Id isarId) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(
              IdWhereClause.lessThan(upper: isarId, includeUpper: false),
            )
            .addWhereClause(
              IdWhereClause.greaterThan(lower: isarId, includeLower: false),
            );
      } else {
        return query
            .addWhereClause(
              IdWhereClause.greaterThan(lower: isarId, includeLower: false),
            )
            .addWhereClause(
              IdWhereClause.lessThan(upper: isarId, includeUpper: false),
            );
      }
    });
  }

  QueryBuilder<SchedulerSettings, SchedulerSettings, QAfterWhereClause>
  isarIdGreaterThan(Id isarId, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: isarId, includeLower: include),
      );
    });
  }

  QueryBuilder<SchedulerSettings, SchedulerSettings, QAfterWhereClause>
  isarIdLessThan(Id isarId, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: isarId, includeUpper: include),
      );
    });
  }

  QueryBuilder<SchedulerSettings, SchedulerSettings, QAfterWhereClause>
  isarIdBetween(
    Id lowerIsarId,
    Id upperIsarId, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.between(
          lower: lowerIsarId,
          includeLower: includeLower,
          upper: upperIsarId,
          includeUpper: includeUpper,
        ),
      );
    });
  }
}

extension SchedulerSettingsQueryFilter
    on QueryBuilder<SchedulerSettings, SchedulerSettings, QFilterCondition> {
  QueryBuilder<SchedulerSettings, SchedulerSettings, QAfterFilterCondition>
  fairnessEnabledEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'fairnessEnabled', value: value),
      );
    });
  }

  QueryBuilder<SchedulerSettings, SchedulerSettings, QAfterFilterCondition>
  isarIdEqualTo(Id value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'isarId', value: value),
      );
    });
  }

  QueryBuilder<SchedulerSettings, SchedulerSettings, QAfterFilterCondition>
  isarIdGreaterThan(Id value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'isarId',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<SchedulerSettings, SchedulerSettings, QAfterFilterCondition>
  isarIdLessThan(Id value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'isarId',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<SchedulerSettings, SchedulerSettings, QAfterFilterCondition>
  isarIdBetween(
    Id lower,
    Id upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'isarId',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<SchedulerSettings, SchedulerSettings, QAfterFilterCondition>
  restDaysEnabledEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'restDaysEnabled', value: value),
      );
    });
  }

  QueryBuilder<SchedulerSettings, SchedulerSettings, QAfterFilterCondition>
  weeklyLimitEnabledEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'weeklyLimitEnabled', value: value),
      );
    });
  }

  QueryBuilder<SchedulerSettings, SchedulerSettings, QAfterFilterCondition>
  workstationPriorityEnabledEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'workstationPriorityEnabled',
          value: value,
        ),
      );
    });
  }
}

extension SchedulerSettingsQueryObject
    on QueryBuilder<SchedulerSettings, SchedulerSettings, QFilterCondition> {}

extension SchedulerSettingsQueryLinks
    on QueryBuilder<SchedulerSettings, SchedulerSettings, QFilterCondition> {}

extension SchedulerSettingsQuerySortBy
    on QueryBuilder<SchedulerSettings, SchedulerSettings, QSortBy> {
  QueryBuilder<SchedulerSettings, SchedulerSettings, QAfterSortBy>
  sortByFairnessEnabled() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'fairnessEnabled', Sort.asc);
    });
  }

  QueryBuilder<SchedulerSettings, SchedulerSettings, QAfterSortBy>
  sortByFairnessEnabledDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'fairnessEnabled', Sort.desc);
    });
  }

  QueryBuilder<SchedulerSettings, SchedulerSettings, QAfterSortBy>
  sortByRestDaysEnabled() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'restDaysEnabled', Sort.asc);
    });
  }

  QueryBuilder<SchedulerSettings, SchedulerSettings, QAfterSortBy>
  sortByRestDaysEnabledDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'restDaysEnabled', Sort.desc);
    });
  }

  QueryBuilder<SchedulerSettings, SchedulerSettings, QAfterSortBy>
  sortByWeeklyLimitEnabled() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'weeklyLimitEnabled', Sort.asc);
    });
  }

  QueryBuilder<SchedulerSettings, SchedulerSettings, QAfterSortBy>
  sortByWeeklyLimitEnabledDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'weeklyLimitEnabled', Sort.desc);
    });
  }

  QueryBuilder<SchedulerSettings, SchedulerSettings, QAfterSortBy>
  sortByWorkstationPriorityEnabled() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'workstationPriorityEnabled', Sort.asc);
    });
  }

  QueryBuilder<SchedulerSettings, SchedulerSettings, QAfterSortBy>
  sortByWorkstationPriorityEnabledDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'workstationPriorityEnabled', Sort.desc);
    });
  }
}

extension SchedulerSettingsQuerySortThenBy
    on QueryBuilder<SchedulerSettings, SchedulerSettings, QSortThenBy> {
  QueryBuilder<SchedulerSettings, SchedulerSettings, QAfterSortBy>
  thenByFairnessEnabled() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'fairnessEnabled', Sort.asc);
    });
  }

  QueryBuilder<SchedulerSettings, SchedulerSettings, QAfterSortBy>
  thenByFairnessEnabledDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'fairnessEnabled', Sort.desc);
    });
  }

  QueryBuilder<SchedulerSettings, SchedulerSettings, QAfterSortBy>
  thenByIsarId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isarId', Sort.asc);
    });
  }

  QueryBuilder<SchedulerSettings, SchedulerSettings, QAfterSortBy>
  thenByIsarIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isarId', Sort.desc);
    });
  }

  QueryBuilder<SchedulerSettings, SchedulerSettings, QAfterSortBy>
  thenByRestDaysEnabled() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'restDaysEnabled', Sort.asc);
    });
  }

  QueryBuilder<SchedulerSettings, SchedulerSettings, QAfterSortBy>
  thenByRestDaysEnabledDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'restDaysEnabled', Sort.desc);
    });
  }

  QueryBuilder<SchedulerSettings, SchedulerSettings, QAfterSortBy>
  thenByWeeklyLimitEnabled() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'weeklyLimitEnabled', Sort.asc);
    });
  }

  QueryBuilder<SchedulerSettings, SchedulerSettings, QAfterSortBy>
  thenByWeeklyLimitEnabledDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'weeklyLimitEnabled', Sort.desc);
    });
  }

  QueryBuilder<SchedulerSettings, SchedulerSettings, QAfterSortBy>
  thenByWorkstationPriorityEnabled() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'workstationPriorityEnabled', Sort.asc);
    });
  }

  QueryBuilder<SchedulerSettings, SchedulerSettings, QAfterSortBy>
  thenByWorkstationPriorityEnabledDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'workstationPriorityEnabled', Sort.desc);
    });
  }
}

extension SchedulerSettingsQueryWhereDistinct
    on QueryBuilder<SchedulerSettings, SchedulerSettings, QDistinct> {
  QueryBuilder<SchedulerSettings, SchedulerSettings, QDistinct>
  distinctByFairnessEnabled() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'fairnessEnabled');
    });
  }

  QueryBuilder<SchedulerSettings, SchedulerSettings, QDistinct>
  distinctByRestDaysEnabled() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'restDaysEnabled');
    });
  }

  QueryBuilder<SchedulerSettings, SchedulerSettings, QDistinct>
  distinctByWeeklyLimitEnabled() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'weeklyLimitEnabled');
    });
  }

  QueryBuilder<SchedulerSettings, SchedulerSettings, QDistinct>
  distinctByWorkstationPriorityEnabled() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'workstationPriorityEnabled');
    });
  }
}

extension SchedulerSettingsQueryProperty
    on QueryBuilder<SchedulerSettings, SchedulerSettings, QQueryProperty> {
  QueryBuilder<SchedulerSettings, int, QQueryOperations> isarIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'isarId');
    });
  }

  QueryBuilder<SchedulerSettings, bool, QQueryOperations>
  fairnessEnabledProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'fairnessEnabled');
    });
  }

  QueryBuilder<SchedulerSettings, bool, QQueryOperations>
  restDaysEnabledProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'restDaysEnabled');
    });
  }

  QueryBuilder<SchedulerSettings, bool, QQueryOperations>
  weeklyLimitEnabledProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'weeklyLimitEnabled');
    });
  }

  QueryBuilder<SchedulerSettings, bool, QQueryOperations>
  workstationPriorityEnabledProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'workstationPriorityEnabled');
    });
  }
}
