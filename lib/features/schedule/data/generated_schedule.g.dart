// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'generated_schedule.dart';

// **************************************************************************
// IsarCollectionGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types

extension GetGeneratedScheduleCollection on Isar {
  IsarCollection<GeneratedSchedule> get generatedSchedules => this.collection();
}

const GeneratedScheduleSchema = CollectionSchema(
  name: r'GeneratedSchedule',
  id: -8234060268176867331,
  properties: {
    r'blocks': PropertySchema(
      id: 0,
      name: r'blocks',
      type: IsarType.objectList,

      target: r'GeneratedScheduleBlock',
    ),
    r'createdAt': PropertySchema(
      id: 1,
      name: r'createdAt',
      type: IsarType.dateTime,
    ),
    r'date': PropertySchema(id: 2, name: r'date', type: IsarType.dateTime),
    r'id': PropertySchema(id: 3, name: r'id', type: IsarType.string),
    r'status': PropertySchema(
      id: 4,
      name: r'status',
      type: IsarType.byte,
      enumMap: _GeneratedSchedulestatusEnumValueMap,
    ),
  },

  estimateSize: _generatedScheduleEstimateSize,
  serialize: _generatedScheduleSerialize,
  deserialize: _generatedScheduleDeserialize,
  deserializeProp: _generatedScheduleDeserializeProp,
  idName: r'isarId',
  indexes: {
    r'id': IndexSchema(
      id: -3268401673993471357,
      name: r'id',
      unique: true,
      replace: true,
      properties: [
        IndexPropertySchema(
          name: r'id',
          type: IndexType.hash,
          caseSensitive: true,
        ),
      ],
    ),
  },
  links: {},
  embeddedSchemas: {
    r'GeneratedScheduleBlock': GeneratedScheduleBlockSchema,
    r'GeneratedAssignment': GeneratedAssignmentSchema,
  },

  getId: _generatedScheduleGetId,
  getLinks: _generatedScheduleGetLinks,
  attach: _generatedScheduleAttach,
  version: '3.3.0',
);

int _generatedScheduleEstimateSize(
  GeneratedSchedule object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  bytesCount += 3 + object.blocks.length * 3;
  {
    final offsets = allOffsets[GeneratedScheduleBlock]!;
    for (var i = 0; i < object.blocks.length; i++) {
      final value = object.blocks[i];
      bytesCount += GeneratedScheduleBlockSchema.estimateSize(
        value,
        offsets,
        allOffsets,
      );
    }
  }
  bytesCount += 3 + object.id.length * 3;
  return bytesCount;
}

void _generatedScheduleSerialize(
  GeneratedSchedule object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeObjectList<GeneratedScheduleBlock>(
    offsets[0],
    allOffsets,
    GeneratedScheduleBlockSchema.serialize,
    object.blocks,
  );
  writer.writeDateTime(offsets[1], object.createdAt);
  writer.writeDateTime(offsets[2], object.date);
  writer.writeString(offsets[3], object.id);
  writer.writeByte(offsets[4], object.status.index);
}

GeneratedSchedule _generatedScheduleDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = GeneratedSchedule();
  object.blocks =
      reader.readObjectList<GeneratedScheduleBlock>(
        offsets[0],
        GeneratedScheduleBlockSchema.deserialize,
        allOffsets,
        GeneratedScheduleBlock(),
      ) ??
      [];
  object.createdAt = reader.readDateTime(offsets[1]);
  object.date = reader.readDateTime(offsets[2]);
  object.id = reader.readString(offsets[3]);
  object.isarId = id;
  object.status =
      _GeneratedSchedulestatusValueEnumMap[reader.readByteOrNull(offsets[4])] ??
      ScheduleStatus.full;
  return object;
}

P _generatedScheduleDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readObjectList<GeneratedScheduleBlock>(
                offset,
                GeneratedScheduleBlockSchema.deserialize,
                allOffsets,
                GeneratedScheduleBlock(),
              ) ??
              [])
          as P;
    case 1:
      return (reader.readDateTime(offset)) as P;
    case 2:
      return (reader.readDateTime(offset)) as P;
    case 3:
      return (reader.readString(offset)) as P;
    case 4:
      return (_GeneratedSchedulestatusValueEnumMap[reader.readByteOrNull(
                offset,
              )] ??
              ScheduleStatus.full)
          as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

const _GeneratedSchedulestatusEnumValueMap = {
  'full': 0,
  'partial': 1,
  'empty': 2,
};
const _GeneratedSchedulestatusValueEnumMap = {
  0: ScheduleStatus.full,
  1: ScheduleStatus.partial,
  2: ScheduleStatus.empty,
};

Id _generatedScheduleGetId(GeneratedSchedule object) {
  return object.isarId;
}

List<IsarLinkBase<dynamic>> _generatedScheduleGetLinks(
  GeneratedSchedule object,
) {
  return [];
}

void _generatedScheduleAttach(
  IsarCollection<dynamic> col,
  Id id,
  GeneratedSchedule object,
) {
  object.isarId = id;
}

extension GeneratedScheduleByIndex on IsarCollection<GeneratedSchedule> {
  Future<GeneratedSchedule?> getById(String id) {
    return getByIndex(r'id', [id]);
  }

  GeneratedSchedule? getByIdSync(String id) {
    return getByIndexSync(r'id', [id]);
  }

  Future<bool> deleteById(String id) {
    return deleteByIndex(r'id', [id]);
  }

  bool deleteByIdSync(String id) {
    return deleteByIndexSync(r'id', [id]);
  }

  Future<List<GeneratedSchedule?>> getAllById(List<String> idValues) {
    final values = idValues.map((e) => [e]).toList();
    return getAllByIndex(r'id', values);
  }

  List<GeneratedSchedule?> getAllByIdSync(List<String> idValues) {
    final values = idValues.map((e) => [e]).toList();
    return getAllByIndexSync(r'id', values);
  }

  Future<int> deleteAllById(List<String> idValues) {
    final values = idValues.map((e) => [e]).toList();
    return deleteAllByIndex(r'id', values);
  }

  int deleteAllByIdSync(List<String> idValues) {
    final values = idValues.map((e) => [e]).toList();
    return deleteAllByIndexSync(r'id', values);
  }

  Future<Id> putById(GeneratedSchedule object) {
    return putByIndex(r'id', object);
  }

  Id putByIdSync(GeneratedSchedule object, {bool saveLinks = true}) {
    return putByIndexSync(r'id', object, saveLinks: saveLinks);
  }

  Future<List<Id>> putAllById(List<GeneratedSchedule> objects) {
    return putAllByIndex(r'id', objects);
  }

  List<Id> putAllByIdSync(
    List<GeneratedSchedule> objects, {
    bool saveLinks = true,
  }) {
    return putAllByIndexSync(r'id', objects, saveLinks: saveLinks);
  }
}

extension GeneratedScheduleQueryWhereSort
    on QueryBuilder<GeneratedSchedule, GeneratedSchedule, QWhere> {
  QueryBuilder<GeneratedSchedule, GeneratedSchedule, QAfterWhere> anyIsarId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }
}

extension GeneratedScheduleQueryWhere
    on QueryBuilder<GeneratedSchedule, GeneratedSchedule, QWhereClause> {
  QueryBuilder<GeneratedSchedule, GeneratedSchedule, QAfterWhereClause>
  isarIdEqualTo(Id isarId) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.between(lower: isarId, upper: isarId),
      );
    });
  }

  QueryBuilder<GeneratedSchedule, GeneratedSchedule, QAfterWhereClause>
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

  QueryBuilder<GeneratedSchedule, GeneratedSchedule, QAfterWhereClause>
  isarIdGreaterThan(Id isarId, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: isarId, includeLower: include),
      );
    });
  }

  QueryBuilder<GeneratedSchedule, GeneratedSchedule, QAfterWhereClause>
  isarIdLessThan(Id isarId, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: isarId, includeUpper: include),
      );
    });
  }

  QueryBuilder<GeneratedSchedule, GeneratedSchedule, QAfterWhereClause>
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

  QueryBuilder<GeneratedSchedule, GeneratedSchedule, QAfterWhereClause>
  idEqualTo(String id) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.equalTo(indexName: r'id', value: [id]),
      );
    });
  }

  QueryBuilder<GeneratedSchedule, GeneratedSchedule, QAfterWhereClause>
  idNotEqualTo(String id) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'id',
                lower: [],
                upper: [id],
                includeUpper: false,
              ),
            )
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'id',
                lower: [id],
                includeLower: false,
                upper: [],
              ),
            );
      } else {
        return query
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'id',
                lower: [id],
                includeLower: false,
                upper: [],
              ),
            )
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'id',
                lower: [],
                upper: [id],
                includeUpper: false,
              ),
            );
      }
    });
  }
}

extension GeneratedScheduleQueryFilter
    on QueryBuilder<GeneratedSchedule, GeneratedSchedule, QFilterCondition> {
  QueryBuilder<GeneratedSchedule, GeneratedSchedule, QAfterFilterCondition>
  blocksLengthEqualTo(int length) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'blocks', length, true, length, true);
    });
  }

  QueryBuilder<GeneratedSchedule, GeneratedSchedule, QAfterFilterCondition>
  blocksIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'blocks', 0, true, 0, true);
    });
  }

  QueryBuilder<GeneratedSchedule, GeneratedSchedule, QAfterFilterCondition>
  blocksIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'blocks', 0, false, 999999, true);
    });
  }

  QueryBuilder<GeneratedSchedule, GeneratedSchedule, QAfterFilterCondition>
  blocksLengthLessThan(int length, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'blocks', 0, true, length, include);
    });
  }

  QueryBuilder<GeneratedSchedule, GeneratedSchedule, QAfterFilterCondition>
  blocksLengthGreaterThan(int length, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'blocks', length, include, 999999, true);
    });
  }

  QueryBuilder<GeneratedSchedule, GeneratedSchedule, QAfterFilterCondition>
  blocksLengthBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'blocks',
        lower,
        includeLower,
        upper,
        includeUpper,
      );
    });
  }

  QueryBuilder<GeneratedSchedule, GeneratedSchedule, QAfterFilterCondition>
  createdAtEqualTo(DateTime value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'createdAt', value: value),
      );
    });
  }

  QueryBuilder<GeneratedSchedule, GeneratedSchedule, QAfterFilterCondition>
  createdAtGreaterThan(DateTime value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'createdAt',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<GeneratedSchedule, GeneratedSchedule, QAfterFilterCondition>
  createdAtLessThan(DateTime value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'createdAt',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<GeneratedSchedule, GeneratedSchedule, QAfterFilterCondition>
  createdAtBetween(
    DateTime lower,
    DateTime upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'createdAt',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<GeneratedSchedule, GeneratedSchedule, QAfterFilterCondition>
  dateEqualTo(DateTime value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'date', value: value),
      );
    });
  }

  QueryBuilder<GeneratedSchedule, GeneratedSchedule, QAfterFilterCondition>
  dateGreaterThan(DateTime value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'date',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<GeneratedSchedule, GeneratedSchedule, QAfterFilterCondition>
  dateLessThan(DateTime value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'date',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<GeneratedSchedule, GeneratedSchedule, QAfterFilterCondition>
  dateBetween(
    DateTime lower,
    DateTime upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'date',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<GeneratedSchedule, GeneratedSchedule, QAfterFilterCondition>
  idEqualTo(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'id',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<GeneratedSchedule, GeneratedSchedule, QAfterFilterCondition>
  idGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'id',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<GeneratedSchedule, GeneratedSchedule, QAfterFilterCondition>
  idLessThan(String value, {bool include = false, bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'id',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<GeneratedSchedule, GeneratedSchedule, QAfterFilterCondition>
  idBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'id',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<GeneratedSchedule, GeneratedSchedule, QAfterFilterCondition>
  idStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'id',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<GeneratedSchedule, GeneratedSchedule, QAfterFilterCondition>
  idEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'id',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<GeneratedSchedule, GeneratedSchedule, QAfterFilterCondition>
  idContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'id',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<GeneratedSchedule, GeneratedSchedule, QAfterFilterCondition>
  idMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'id',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<GeneratedSchedule, GeneratedSchedule, QAfterFilterCondition>
  idIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'id', value: ''),
      );
    });
  }

  QueryBuilder<GeneratedSchedule, GeneratedSchedule, QAfterFilterCondition>
  idIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'id', value: ''),
      );
    });
  }

  QueryBuilder<GeneratedSchedule, GeneratedSchedule, QAfterFilterCondition>
  isarIdEqualTo(Id value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'isarId', value: value),
      );
    });
  }

  QueryBuilder<GeneratedSchedule, GeneratedSchedule, QAfterFilterCondition>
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

  QueryBuilder<GeneratedSchedule, GeneratedSchedule, QAfterFilterCondition>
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

  QueryBuilder<GeneratedSchedule, GeneratedSchedule, QAfterFilterCondition>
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

  QueryBuilder<GeneratedSchedule, GeneratedSchedule, QAfterFilterCondition>
  statusEqualTo(ScheduleStatus value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'status', value: value),
      );
    });
  }

  QueryBuilder<GeneratedSchedule, GeneratedSchedule, QAfterFilterCondition>
  statusGreaterThan(ScheduleStatus value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'status',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<GeneratedSchedule, GeneratedSchedule, QAfterFilterCondition>
  statusLessThan(ScheduleStatus value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'status',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<GeneratedSchedule, GeneratedSchedule, QAfterFilterCondition>
  statusBetween(
    ScheduleStatus lower,
    ScheduleStatus upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'status',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }
}

extension GeneratedScheduleQueryObject
    on QueryBuilder<GeneratedSchedule, GeneratedSchedule, QFilterCondition> {
  QueryBuilder<GeneratedSchedule, GeneratedSchedule, QAfterFilterCondition>
  blocksElement(FilterQuery<GeneratedScheduleBlock> q) {
    return QueryBuilder.apply(this, (query) {
      return query.object(q, r'blocks');
    });
  }
}

extension GeneratedScheduleQueryLinks
    on QueryBuilder<GeneratedSchedule, GeneratedSchedule, QFilterCondition> {}

extension GeneratedScheduleQuerySortBy
    on QueryBuilder<GeneratedSchedule, GeneratedSchedule, QSortBy> {
  QueryBuilder<GeneratedSchedule, GeneratedSchedule, QAfterSortBy>
  sortByCreatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'createdAt', Sort.asc);
    });
  }

  QueryBuilder<GeneratedSchedule, GeneratedSchedule, QAfterSortBy>
  sortByCreatedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'createdAt', Sort.desc);
    });
  }

  QueryBuilder<GeneratedSchedule, GeneratedSchedule, QAfterSortBy>
  sortByDate() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'date', Sort.asc);
    });
  }

  QueryBuilder<GeneratedSchedule, GeneratedSchedule, QAfterSortBy>
  sortByDateDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'date', Sort.desc);
    });
  }

  QueryBuilder<GeneratedSchedule, GeneratedSchedule, QAfterSortBy> sortById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<GeneratedSchedule, GeneratedSchedule, QAfterSortBy>
  sortByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }

  QueryBuilder<GeneratedSchedule, GeneratedSchedule, QAfterSortBy>
  sortByStatus() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'status', Sort.asc);
    });
  }

  QueryBuilder<GeneratedSchedule, GeneratedSchedule, QAfterSortBy>
  sortByStatusDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'status', Sort.desc);
    });
  }
}

extension GeneratedScheduleQuerySortThenBy
    on QueryBuilder<GeneratedSchedule, GeneratedSchedule, QSortThenBy> {
  QueryBuilder<GeneratedSchedule, GeneratedSchedule, QAfterSortBy>
  thenByCreatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'createdAt', Sort.asc);
    });
  }

  QueryBuilder<GeneratedSchedule, GeneratedSchedule, QAfterSortBy>
  thenByCreatedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'createdAt', Sort.desc);
    });
  }

  QueryBuilder<GeneratedSchedule, GeneratedSchedule, QAfterSortBy>
  thenByDate() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'date', Sort.asc);
    });
  }

  QueryBuilder<GeneratedSchedule, GeneratedSchedule, QAfterSortBy>
  thenByDateDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'date', Sort.desc);
    });
  }

  QueryBuilder<GeneratedSchedule, GeneratedSchedule, QAfterSortBy> thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<GeneratedSchedule, GeneratedSchedule, QAfterSortBy>
  thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }

  QueryBuilder<GeneratedSchedule, GeneratedSchedule, QAfterSortBy>
  thenByIsarId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isarId', Sort.asc);
    });
  }

  QueryBuilder<GeneratedSchedule, GeneratedSchedule, QAfterSortBy>
  thenByIsarIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isarId', Sort.desc);
    });
  }

  QueryBuilder<GeneratedSchedule, GeneratedSchedule, QAfterSortBy>
  thenByStatus() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'status', Sort.asc);
    });
  }

  QueryBuilder<GeneratedSchedule, GeneratedSchedule, QAfterSortBy>
  thenByStatusDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'status', Sort.desc);
    });
  }
}

extension GeneratedScheduleQueryWhereDistinct
    on QueryBuilder<GeneratedSchedule, GeneratedSchedule, QDistinct> {
  QueryBuilder<GeneratedSchedule, GeneratedSchedule, QDistinct>
  distinctByCreatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'createdAt');
    });
  }

  QueryBuilder<GeneratedSchedule, GeneratedSchedule, QDistinct>
  distinctByDate() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'date');
    });
  }

  QueryBuilder<GeneratedSchedule, GeneratedSchedule, QDistinct> distinctById({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'id', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<GeneratedSchedule, GeneratedSchedule, QDistinct>
  distinctByStatus() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'status');
    });
  }
}

extension GeneratedScheduleQueryProperty
    on QueryBuilder<GeneratedSchedule, GeneratedSchedule, QQueryProperty> {
  QueryBuilder<GeneratedSchedule, int, QQueryOperations> isarIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'isarId');
    });
  }

  QueryBuilder<
    GeneratedSchedule,
    List<GeneratedScheduleBlock>,
    QQueryOperations
  >
  blocksProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'blocks');
    });
  }

  QueryBuilder<GeneratedSchedule, DateTime, QQueryOperations>
  createdAtProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'createdAt');
    });
  }

  QueryBuilder<GeneratedSchedule, DateTime, QQueryOperations> dateProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'date');
    });
  }

  QueryBuilder<GeneratedSchedule, String, QQueryOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'id');
    });
  }

  QueryBuilder<GeneratedSchedule, ScheduleStatus, QQueryOperations>
  statusProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'status');
    });
  }
}

// **************************************************************************
// IsarEmbeddedGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types

const GeneratedScheduleBlockSchema = Schema(
  name: r'GeneratedScheduleBlock',
  id: 4103196742893028250,
  properties: {
    r'assignments': PropertySchema(
      id: 0,
      name: r'assignments',
      type: IsarType.objectList,

      target: r'GeneratedAssignment',
    ),
    r'endTime': PropertySchema(
      id: 1,
      name: r'endTime',
      type: IsarType.dateTime,
    ),
    r'id': PropertySchema(id: 2, name: r'id', type: IsarType.string),
    r'order': PropertySchema(id: 3, name: r'order', type: IsarType.long),
    r'startTime': PropertySchema(
      id: 4,
      name: r'startTime',
      type: IsarType.dateTime,
    ),
    r'status': PropertySchema(
      id: 5,
      name: r'status',
      type: IsarType.byte,
      enumMap: _GeneratedScheduleBlockstatusEnumValueMap,
    ),
  },

  estimateSize: _generatedScheduleBlockEstimateSize,
  serialize: _generatedScheduleBlockSerialize,
  deserialize: _generatedScheduleBlockDeserialize,
  deserializeProp: _generatedScheduleBlockDeserializeProp,
);

int _generatedScheduleBlockEstimateSize(
  GeneratedScheduleBlock object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  bytesCount += 3 + object.assignments.length * 3;
  {
    final offsets = allOffsets[GeneratedAssignment]!;
    for (var i = 0; i < object.assignments.length; i++) {
      final value = object.assignments[i];
      bytesCount += GeneratedAssignmentSchema.estimateSize(
        value,
        offsets,
        allOffsets,
      );
    }
  }
  bytesCount += 3 + object.id.length * 3;
  return bytesCount;
}

void _generatedScheduleBlockSerialize(
  GeneratedScheduleBlock object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeObjectList<GeneratedAssignment>(
    offsets[0],
    allOffsets,
    GeneratedAssignmentSchema.serialize,
    object.assignments,
  );
  writer.writeDateTime(offsets[1], object.endTime);
  writer.writeString(offsets[2], object.id);
  writer.writeLong(offsets[3], object.order);
  writer.writeDateTime(offsets[4], object.startTime);
  writer.writeByte(offsets[5], object.status.index);
}

GeneratedScheduleBlock _generatedScheduleBlockDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = GeneratedScheduleBlock();
  object.assignments =
      reader.readObjectList<GeneratedAssignment>(
        offsets[0],
        GeneratedAssignmentSchema.deserialize,
        allOffsets,
        GeneratedAssignment(),
      ) ??
      [];
  object.endTime = reader.readDateTime(offsets[1]);
  object.id = reader.readString(offsets[2]);
  object.order = reader.readLong(offsets[3]);
  object.startTime = reader.readDateTime(offsets[4]);
  object.status =
      _GeneratedScheduleBlockstatusValueEnumMap[reader.readByteOrNull(
        offsets[5],
      )] ??
      ScheduleStatus.full;
  return object;
}

P _generatedScheduleBlockDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readObjectList<GeneratedAssignment>(
                offset,
                GeneratedAssignmentSchema.deserialize,
                allOffsets,
                GeneratedAssignment(),
              ) ??
              [])
          as P;
    case 1:
      return (reader.readDateTime(offset)) as P;
    case 2:
      return (reader.readString(offset)) as P;
    case 3:
      return (reader.readLong(offset)) as P;
    case 4:
      return (reader.readDateTime(offset)) as P;
    case 5:
      return (_GeneratedScheduleBlockstatusValueEnumMap[reader.readByteOrNull(
                offset,
              )] ??
              ScheduleStatus.full)
          as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

const _GeneratedScheduleBlockstatusEnumValueMap = {
  'full': 0,
  'partial': 1,
  'empty': 2,
};
const _GeneratedScheduleBlockstatusValueEnumMap = {
  0: ScheduleStatus.full,
  1: ScheduleStatus.partial,
  2: ScheduleStatus.empty,
};

extension GeneratedScheduleBlockQueryFilter
    on
        QueryBuilder<
          GeneratedScheduleBlock,
          GeneratedScheduleBlock,
          QFilterCondition
        > {
  QueryBuilder<
    GeneratedScheduleBlock,
    GeneratedScheduleBlock,
    QAfterFilterCondition
  >
  assignmentsLengthEqualTo(int length) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'assignments', length, true, length, true);
    });
  }

  QueryBuilder<
    GeneratedScheduleBlock,
    GeneratedScheduleBlock,
    QAfterFilterCondition
  >
  assignmentsIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'assignments', 0, true, 0, true);
    });
  }

  QueryBuilder<
    GeneratedScheduleBlock,
    GeneratedScheduleBlock,
    QAfterFilterCondition
  >
  assignmentsIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'assignments', 0, false, 999999, true);
    });
  }

  QueryBuilder<
    GeneratedScheduleBlock,
    GeneratedScheduleBlock,
    QAfterFilterCondition
  >
  assignmentsLengthLessThan(int length, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'assignments', 0, true, length, include);
    });
  }

  QueryBuilder<
    GeneratedScheduleBlock,
    GeneratedScheduleBlock,
    QAfterFilterCondition
  >
  assignmentsLengthGreaterThan(int length, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'assignments', length, include, 999999, true);
    });
  }

  QueryBuilder<
    GeneratedScheduleBlock,
    GeneratedScheduleBlock,
    QAfterFilterCondition
  >
  assignmentsLengthBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'assignments',
        lower,
        includeLower,
        upper,
        includeUpper,
      );
    });
  }

  QueryBuilder<
    GeneratedScheduleBlock,
    GeneratedScheduleBlock,
    QAfterFilterCondition
  >
  endTimeEqualTo(DateTime value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'endTime', value: value),
      );
    });
  }

  QueryBuilder<
    GeneratedScheduleBlock,
    GeneratedScheduleBlock,
    QAfterFilterCondition
  >
  endTimeGreaterThan(DateTime value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'endTime',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<
    GeneratedScheduleBlock,
    GeneratedScheduleBlock,
    QAfterFilterCondition
  >
  endTimeLessThan(DateTime value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'endTime',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<
    GeneratedScheduleBlock,
    GeneratedScheduleBlock,
    QAfterFilterCondition
  >
  endTimeBetween(
    DateTime lower,
    DateTime upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'endTime',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<
    GeneratedScheduleBlock,
    GeneratedScheduleBlock,
    QAfterFilterCondition
  >
  idEqualTo(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'id',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    GeneratedScheduleBlock,
    GeneratedScheduleBlock,
    QAfterFilterCondition
  >
  idGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'id',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    GeneratedScheduleBlock,
    GeneratedScheduleBlock,
    QAfterFilterCondition
  >
  idLessThan(String value, {bool include = false, bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'id',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    GeneratedScheduleBlock,
    GeneratedScheduleBlock,
    QAfterFilterCondition
  >
  idBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'id',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    GeneratedScheduleBlock,
    GeneratedScheduleBlock,
    QAfterFilterCondition
  >
  idStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'id',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    GeneratedScheduleBlock,
    GeneratedScheduleBlock,
    QAfterFilterCondition
  >
  idEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'id',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    GeneratedScheduleBlock,
    GeneratedScheduleBlock,
    QAfterFilterCondition
  >
  idContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'id',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    GeneratedScheduleBlock,
    GeneratedScheduleBlock,
    QAfterFilterCondition
  >
  idMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'id',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    GeneratedScheduleBlock,
    GeneratedScheduleBlock,
    QAfterFilterCondition
  >
  idIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'id', value: ''),
      );
    });
  }

  QueryBuilder<
    GeneratedScheduleBlock,
    GeneratedScheduleBlock,
    QAfterFilterCondition
  >
  idIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'id', value: ''),
      );
    });
  }

  QueryBuilder<
    GeneratedScheduleBlock,
    GeneratedScheduleBlock,
    QAfterFilterCondition
  >
  orderEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'order', value: value),
      );
    });
  }

  QueryBuilder<
    GeneratedScheduleBlock,
    GeneratedScheduleBlock,
    QAfterFilterCondition
  >
  orderGreaterThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'order',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<
    GeneratedScheduleBlock,
    GeneratedScheduleBlock,
    QAfterFilterCondition
  >
  orderLessThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'order',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<
    GeneratedScheduleBlock,
    GeneratedScheduleBlock,
    QAfterFilterCondition
  >
  orderBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'order',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<
    GeneratedScheduleBlock,
    GeneratedScheduleBlock,
    QAfterFilterCondition
  >
  startTimeEqualTo(DateTime value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'startTime', value: value),
      );
    });
  }

  QueryBuilder<
    GeneratedScheduleBlock,
    GeneratedScheduleBlock,
    QAfterFilterCondition
  >
  startTimeGreaterThan(DateTime value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'startTime',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<
    GeneratedScheduleBlock,
    GeneratedScheduleBlock,
    QAfterFilterCondition
  >
  startTimeLessThan(DateTime value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'startTime',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<
    GeneratedScheduleBlock,
    GeneratedScheduleBlock,
    QAfterFilterCondition
  >
  startTimeBetween(
    DateTime lower,
    DateTime upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'startTime',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<
    GeneratedScheduleBlock,
    GeneratedScheduleBlock,
    QAfterFilterCondition
  >
  statusEqualTo(ScheduleStatus value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'status', value: value),
      );
    });
  }

  QueryBuilder<
    GeneratedScheduleBlock,
    GeneratedScheduleBlock,
    QAfterFilterCondition
  >
  statusGreaterThan(ScheduleStatus value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'status',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<
    GeneratedScheduleBlock,
    GeneratedScheduleBlock,
    QAfterFilterCondition
  >
  statusLessThan(ScheduleStatus value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'status',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<
    GeneratedScheduleBlock,
    GeneratedScheduleBlock,
    QAfterFilterCondition
  >
  statusBetween(
    ScheduleStatus lower,
    ScheduleStatus upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'status',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }
}

extension GeneratedScheduleBlockQueryObject
    on
        QueryBuilder<
          GeneratedScheduleBlock,
          GeneratedScheduleBlock,
          QFilterCondition
        > {
  QueryBuilder<
    GeneratedScheduleBlock,
    GeneratedScheduleBlock,
    QAfterFilterCondition
  >
  assignmentsElement(FilterQuery<GeneratedAssignment> q) {
    return QueryBuilder.apply(this, (query) {
      return query.object(q, r'assignments');
    });
  }
}

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types

const GeneratedAssignmentSchema = Schema(
  name: r'GeneratedAssignment',
  id: -2595165346670808052,
  properties: {
    r'employeeId': PropertySchema(
      id: 0,
      name: r'employeeId',
      type: IsarType.string,
    ),
    r'employeeName': PropertySchema(
      id: 1,
      name: r'employeeName',
      type: IsarType.string,
    ),
    r'workstationId': PropertySchema(
      id: 2,
      name: r'workstationId',
      type: IsarType.string,
    ),
    r'workstationName': PropertySchema(
      id: 3,
      name: r'workstationName',
      type: IsarType.string,
    ),
  },

  estimateSize: _generatedAssignmentEstimateSize,
  serialize: _generatedAssignmentSerialize,
  deserialize: _generatedAssignmentDeserialize,
  deserializeProp: _generatedAssignmentDeserializeProp,
);

int _generatedAssignmentEstimateSize(
  GeneratedAssignment object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  bytesCount += 3 + object.employeeId.length * 3;
  bytesCount += 3 + object.employeeName.length * 3;
  bytesCount += 3 + object.workstationId.length * 3;
  bytesCount += 3 + object.workstationName.length * 3;
  return bytesCount;
}

void _generatedAssignmentSerialize(
  GeneratedAssignment object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeString(offsets[0], object.employeeId);
  writer.writeString(offsets[1], object.employeeName);
  writer.writeString(offsets[2], object.workstationId);
  writer.writeString(offsets[3], object.workstationName);
}

GeneratedAssignment _generatedAssignmentDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = GeneratedAssignment();
  object.employeeId = reader.readString(offsets[0]);
  object.employeeName = reader.readString(offsets[1]);
  object.workstationId = reader.readString(offsets[2]);
  object.workstationName = reader.readString(offsets[3]);
  return object;
}

P _generatedAssignmentDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readString(offset)) as P;
    case 1:
      return (reader.readString(offset)) as P;
    case 2:
      return (reader.readString(offset)) as P;
    case 3:
      return (reader.readString(offset)) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

extension GeneratedAssignmentQueryFilter
    on
        QueryBuilder<
          GeneratedAssignment,
          GeneratedAssignment,
          QFilterCondition
        > {
  QueryBuilder<GeneratedAssignment, GeneratedAssignment, QAfterFilterCondition>
  employeeIdEqualTo(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'employeeId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<GeneratedAssignment, GeneratedAssignment, QAfterFilterCondition>
  employeeIdGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'employeeId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<GeneratedAssignment, GeneratedAssignment, QAfterFilterCondition>
  employeeIdLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'employeeId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<GeneratedAssignment, GeneratedAssignment, QAfterFilterCondition>
  employeeIdBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'employeeId',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<GeneratedAssignment, GeneratedAssignment, QAfterFilterCondition>
  employeeIdStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'employeeId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<GeneratedAssignment, GeneratedAssignment, QAfterFilterCondition>
  employeeIdEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'employeeId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<GeneratedAssignment, GeneratedAssignment, QAfterFilterCondition>
  employeeIdContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'employeeId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<GeneratedAssignment, GeneratedAssignment, QAfterFilterCondition>
  employeeIdMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'employeeId',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<GeneratedAssignment, GeneratedAssignment, QAfterFilterCondition>
  employeeIdIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'employeeId', value: ''),
      );
    });
  }

  QueryBuilder<GeneratedAssignment, GeneratedAssignment, QAfterFilterCondition>
  employeeIdIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'employeeId', value: ''),
      );
    });
  }

  QueryBuilder<GeneratedAssignment, GeneratedAssignment, QAfterFilterCondition>
  employeeNameEqualTo(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'employeeName',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<GeneratedAssignment, GeneratedAssignment, QAfterFilterCondition>
  employeeNameGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'employeeName',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<GeneratedAssignment, GeneratedAssignment, QAfterFilterCondition>
  employeeNameLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'employeeName',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<GeneratedAssignment, GeneratedAssignment, QAfterFilterCondition>
  employeeNameBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'employeeName',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<GeneratedAssignment, GeneratedAssignment, QAfterFilterCondition>
  employeeNameStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'employeeName',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<GeneratedAssignment, GeneratedAssignment, QAfterFilterCondition>
  employeeNameEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'employeeName',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<GeneratedAssignment, GeneratedAssignment, QAfterFilterCondition>
  employeeNameContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'employeeName',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<GeneratedAssignment, GeneratedAssignment, QAfterFilterCondition>
  employeeNameMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'employeeName',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<GeneratedAssignment, GeneratedAssignment, QAfterFilterCondition>
  employeeNameIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'employeeName', value: ''),
      );
    });
  }

  QueryBuilder<GeneratedAssignment, GeneratedAssignment, QAfterFilterCondition>
  employeeNameIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'employeeName', value: ''),
      );
    });
  }

  QueryBuilder<GeneratedAssignment, GeneratedAssignment, QAfterFilterCondition>
  workstationIdEqualTo(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'workstationId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<GeneratedAssignment, GeneratedAssignment, QAfterFilterCondition>
  workstationIdGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'workstationId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<GeneratedAssignment, GeneratedAssignment, QAfterFilterCondition>
  workstationIdLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'workstationId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<GeneratedAssignment, GeneratedAssignment, QAfterFilterCondition>
  workstationIdBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'workstationId',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<GeneratedAssignment, GeneratedAssignment, QAfterFilterCondition>
  workstationIdStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'workstationId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<GeneratedAssignment, GeneratedAssignment, QAfterFilterCondition>
  workstationIdEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'workstationId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<GeneratedAssignment, GeneratedAssignment, QAfterFilterCondition>
  workstationIdContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'workstationId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<GeneratedAssignment, GeneratedAssignment, QAfterFilterCondition>
  workstationIdMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'workstationId',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<GeneratedAssignment, GeneratedAssignment, QAfterFilterCondition>
  workstationIdIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'workstationId', value: ''),
      );
    });
  }

  QueryBuilder<GeneratedAssignment, GeneratedAssignment, QAfterFilterCondition>
  workstationIdIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'workstationId', value: ''),
      );
    });
  }

  QueryBuilder<GeneratedAssignment, GeneratedAssignment, QAfterFilterCondition>
  workstationNameEqualTo(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'workstationName',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<GeneratedAssignment, GeneratedAssignment, QAfterFilterCondition>
  workstationNameGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'workstationName',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<GeneratedAssignment, GeneratedAssignment, QAfterFilterCondition>
  workstationNameLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'workstationName',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<GeneratedAssignment, GeneratedAssignment, QAfterFilterCondition>
  workstationNameBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'workstationName',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<GeneratedAssignment, GeneratedAssignment, QAfterFilterCondition>
  workstationNameStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'workstationName',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<GeneratedAssignment, GeneratedAssignment, QAfterFilterCondition>
  workstationNameEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'workstationName',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<GeneratedAssignment, GeneratedAssignment, QAfterFilterCondition>
  workstationNameContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'workstationName',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<GeneratedAssignment, GeneratedAssignment, QAfterFilterCondition>
  workstationNameMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'workstationName',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<GeneratedAssignment, GeneratedAssignment, QAfterFilterCondition>
  workstationNameIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'workstationName', value: ''),
      );
    });
  }

  QueryBuilder<GeneratedAssignment, GeneratedAssignment, QAfterFilterCondition>
  workstationNameIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'workstationName', value: ''),
      );
    });
  }
}

extension GeneratedAssignmentQueryObject
    on
        QueryBuilder<
          GeneratedAssignment,
          GeneratedAssignment,
          QFilterCondition
        > {}
