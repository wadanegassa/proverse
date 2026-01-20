// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'connection.dart';

// **************************************************************************
// IsarCollectionGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types

extension GetConnectionCollection on Isar {
  IsarCollection<Connection> get connections => this.collection();
}

const ConnectionSchema = CollectionSchema(
  name: r'Connection',
  id: -5328354073345989876,
  properties: {
    r'fromNodeId': PropertySchema(
      id: 0,
      name: r'fromNodeId',
      type: IsarType.string,
    ),
    r'toNodeId': PropertySchema(
      id: 1,
      name: r'toNodeId',
      type: IsarType.string,
    )
  },
  estimateSize: _connectionEstimateSize,
  serialize: _connectionSerialize,
  deserialize: _connectionDeserialize,
  deserializeProp: _connectionDeserializeProp,
  idName: r'id',
  indexes: {
    r'fromNodeId': IndexSchema(
      id: -9042604163791509280,
      name: r'fromNodeId',
      unique: false,
      replace: false,
      properties: [
        IndexPropertySchema(
          name: r'fromNodeId',
          type: IndexType.hash,
          caseSensitive: true,
        )
      ],
    ),
    r'toNodeId': IndexSchema(
      id: 1866613335958658031,
      name: r'toNodeId',
      unique: false,
      replace: false,
      properties: [
        IndexPropertySchema(
          name: r'toNodeId',
          type: IndexType.hash,
          caseSensitive: true,
        )
      ],
    )
  },
  links: {},
  embeddedSchemas: {},
  getId: _connectionGetId,
  getLinks: _connectionGetLinks,
  attach: _connectionAttach,
  version: '3.1.0+1',
);

int _connectionEstimateSize(
  Connection object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  bytesCount += 3 + object.fromNodeId.length * 3;
  bytesCount += 3 + object.toNodeId.length * 3;
  return bytesCount;
}

void _connectionSerialize(
  Connection object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeString(offsets[0], object.fromNodeId);
  writer.writeString(offsets[1], object.toNodeId);
}

Connection _connectionDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = Connection();
  object.fromNodeId = reader.readString(offsets[0]);
  object.id = id;
  object.toNodeId = reader.readString(offsets[1]);
  return object;
}

P _connectionDeserializeProp<P>(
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
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

Id _connectionGetId(Connection object) {
  return object.id;
}

List<IsarLinkBase<dynamic>> _connectionGetLinks(Connection object) {
  return [];
}

void _connectionAttach(IsarCollection<dynamic> col, Id id, Connection object) {
  object.id = id;
}

extension ConnectionQueryWhereSort
    on QueryBuilder<Connection, Connection, QWhere> {
  QueryBuilder<Connection, Connection, QAfterWhere> anyId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }
}

extension ConnectionQueryWhere
    on QueryBuilder<Connection, Connection, QWhereClause> {
  QueryBuilder<Connection, Connection, QAfterWhereClause> idEqualTo(Id id) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(
        lower: id,
        upper: id,
      ));
    });
  }

  QueryBuilder<Connection, Connection, QAfterWhereClause> idNotEqualTo(Id id) {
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

  QueryBuilder<Connection, Connection, QAfterWhereClause> idGreaterThan(Id id,
      {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: id, includeLower: include),
      );
    });
  }

  QueryBuilder<Connection, Connection, QAfterWhereClause> idLessThan(Id id,
      {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: id, includeUpper: include),
      );
    });
  }

  QueryBuilder<Connection, Connection, QAfterWhereClause> idBetween(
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

  QueryBuilder<Connection, Connection, QAfterWhereClause> fromNodeIdEqualTo(
      String fromNodeId) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(
        indexName: r'fromNodeId',
        value: [fromNodeId],
      ));
    });
  }

  QueryBuilder<Connection, Connection, QAfterWhereClause> fromNodeIdNotEqualTo(
      String fromNodeId) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'fromNodeId',
              lower: [],
              upper: [fromNodeId],
              includeUpper: false,
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'fromNodeId',
              lower: [fromNodeId],
              includeLower: false,
              upper: [],
            ));
      } else {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'fromNodeId',
              lower: [fromNodeId],
              includeLower: false,
              upper: [],
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'fromNodeId',
              lower: [],
              upper: [fromNodeId],
              includeUpper: false,
            ));
      }
    });
  }

  QueryBuilder<Connection, Connection, QAfterWhereClause> toNodeIdEqualTo(
      String toNodeId) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(
        indexName: r'toNodeId',
        value: [toNodeId],
      ));
    });
  }

  QueryBuilder<Connection, Connection, QAfterWhereClause> toNodeIdNotEqualTo(
      String toNodeId) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'toNodeId',
              lower: [],
              upper: [toNodeId],
              includeUpper: false,
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'toNodeId',
              lower: [toNodeId],
              includeLower: false,
              upper: [],
            ));
      } else {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'toNodeId',
              lower: [toNodeId],
              includeLower: false,
              upper: [],
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'toNodeId',
              lower: [],
              upper: [toNodeId],
              includeUpper: false,
            ));
      }
    });
  }
}

extension ConnectionQueryFilter
    on QueryBuilder<Connection, Connection, QFilterCondition> {
  QueryBuilder<Connection, Connection, QAfterFilterCondition> fromNodeIdEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'fromNodeId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Connection, Connection, QAfterFilterCondition>
      fromNodeIdGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'fromNodeId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Connection, Connection, QAfterFilterCondition>
      fromNodeIdLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'fromNodeId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Connection, Connection, QAfterFilterCondition> fromNodeIdBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'fromNodeId',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Connection, Connection, QAfterFilterCondition>
      fromNodeIdStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'fromNodeId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Connection, Connection, QAfterFilterCondition>
      fromNodeIdEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'fromNodeId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Connection, Connection, QAfterFilterCondition>
      fromNodeIdContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'fromNodeId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Connection, Connection, QAfterFilterCondition> fromNodeIdMatches(
      String pattern,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'fromNodeId',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Connection, Connection, QAfterFilterCondition>
      fromNodeIdIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'fromNodeId',
        value: '',
      ));
    });
  }

  QueryBuilder<Connection, Connection, QAfterFilterCondition>
      fromNodeIdIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'fromNodeId',
        value: '',
      ));
    });
  }

  QueryBuilder<Connection, Connection, QAfterFilterCondition> idEqualTo(
      Id value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<Connection, Connection, QAfterFilterCondition> idGreaterThan(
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

  QueryBuilder<Connection, Connection, QAfterFilterCondition> idLessThan(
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

  QueryBuilder<Connection, Connection, QAfterFilterCondition> idBetween(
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

  QueryBuilder<Connection, Connection, QAfterFilterCondition> toNodeIdEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'toNodeId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Connection, Connection, QAfterFilterCondition>
      toNodeIdGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'toNodeId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Connection, Connection, QAfterFilterCondition> toNodeIdLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'toNodeId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Connection, Connection, QAfterFilterCondition> toNodeIdBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'toNodeId',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Connection, Connection, QAfterFilterCondition>
      toNodeIdStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'toNodeId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Connection, Connection, QAfterFilterCondition> toNodeIdEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'toNodeId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Connection, Connection, QAfterFilterCondition> toNodeIdContains(
      String value,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'toNodeId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Connection, Connection, QAfterFilterCondition> toNodeIdMatches(
      String pattern,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'toNodeId',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Connection, Connection, QAfterFilterCondition>
      toNodeIdIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'toNodeId',
        value: '',
      ));
    });
  }

  QueryBuilder<Connection, Connection, QAfterFilterCondition>
      toNodeIdIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'toNodeId',
        value: '',
      ));
    });
  }
}

extension ConnectionQueryObject
    on QueryBuilder<Connection, Connection, QFilterCondition> {}

extension ConnectionQueryLinks
    on QueryBuilder<Connection, Connection, QFilterCondition> {}

extension ConnectionQuerySortBy
    on QueryBuilder<Connection, Connection, QSortBy> {
  QueryBuilder<Connection, Connection, QAfterSortBy> sortByFromNodeId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'fromNodeId', Sort.asc);
    });
  }

  QueryBuilder<Connection, Connection, QAfterSortBy> sortByFromNodeIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'fromNodeId', Sort.desc);
    });
  }

  QueryBuilder<Connection, Connection, QAfterSortBy> sortByToNodeId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'toNodeId', Sort.asc);
    });
  }

  QueryBuilder<Connection, Connection, QAfterSortBy> sortByToNodeIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'toNodeId', Sort.desc);
    });
  }
}

extension ConnectionQuerySortThenBy
    on QueryBuilder<Connection, Connection, QSortThenBy> {
  QueryBuilder<Connection, Connection, QAfterSortBy> thenByFromNodeId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'fromNodeId', Sort.asc);
    });
  }

  QueryBuilder<Connection, Connection, QAfterSortBy> thenByFromNodeIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'fromNodeId', Sort.desc);
    });
  }

  QueryBuilder<Connection, Connection, QAfterSortBy> thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<Connection, Connection, QAfterSortBy> thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }

  QueryBuilder<Connection, Connection, QAfterSortBy> thenByToNodeId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'toNodeId', Sort.asc);
    });
  }

  QueryBuilder<Connection, Connection, QAfterSortBy> thenByToNodeIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'toNodeId', Sort.desc);
    });
  }
}

extension ConnectionQueryWhereDistinct
    on QueryBuilder<Connection, Connection, QDistinct> {
  QueryBuilder<Connection, Connection, QDistinct> distinctByFromNodeId(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'fromNodeId', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<Connection, Connection, QDistinct> distinctByToNodeId(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'toNodeId', caseSensitive: caseSensitive);
    });
  }
}

extension ConnectionQueryProperty
    on QueryBuilder<Connection, Connection, QQueryProperty> {
  QueryBuilder<Connection, int, QQueryOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'id');
    });
  }

  QueryBuilder<Connection, String, QQueryOperations> fromNodeIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'fromNodeId');
    });
  }

  QueryBuilder<Connection, String, QQueryOperations> toNodeIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'toNodeId');
    });
  }
}
