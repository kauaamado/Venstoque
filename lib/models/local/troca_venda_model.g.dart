// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'troca_venda_model.dart';

// **************************************************************************
// IsarCollectionGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types

extension GetTrocaVendaLocalCollection on Isar {
  IsarCollection<TrocaVendaLocal> get trocaVendaLocals => this.collection();
}

const TrocaVendaLocalSchema = CollectionSchema(
  name: r'TrocaVendaLocal',
  id: 3755865982307889826,
  properties: {
    r'createdAt': PropertySchema(
      id: 0,
      name: r'createdAt',
      type: IsarType.dateTime,
    ),
    r'diferenca': PropertySchema(
      id: 1,
      name: r'diferenca',
      type: IsarType.double,
    ),
    r'empresaId': PropertySchema(
      id: 2,
      name: r'empresaId',
      type: IsarType.string,
    ),
    r'formaPagamentoAcerto': PropertySchema(
      id: 3,
      name: r'formaPagamentoAcerto',
      type: IsarType.string,
    ),
    r'idempotencyKey': PropertySchema(
      id: 4,
      name: r'idempotencyKey',
      type: IsarType.string,
    ),
    r'itensJson': PropertySchema(
      id: 5,
      name: r'itensJson',
      type: IsarType.string,
    ),
    r'motivo': PropertySchema(
      id: 6,
      name: r'motivo',
      type: IsarType.string,
    ),
    r'supabaseId': PropertySchema(
      id: 7,
      name: r'supabaseId',
      type: IsarType.string,
    ),
    r'syncPending': PropertySchema(
      id: 8,
      name: r'syncPending',
      type: IsarType.bool,
    ),
    r'tipoAcerto': PropertySchema(
      id: 9,
      name: r'tipoAcerto',
      type: IsarType.string,
    ),
    r'valorDevolvido': PropertySchema(
      id: 10,
      name: r'valorDevolvido',
      type: IsarType.double,
    ),
    r'valorNovo': PropertySchema(
      id: 11,
      name: r'valorNovo',
      type: IsarType.double,
    ),
    r'vendaLocalId': PropertySchema(
      id: 12,
      name: r'vendaLocalId',
      type: IsarType.long,
    )
  },
  estimateSize: _trocaVendaLocalEstimateSize,
  serialize: _trocaVendaLocalSerialize,
  deserialize: _trocaVendaLocalDeserialize,
  deserializeProp: _trocaVendaLocalDeserializeProp,
  idName: r'id',
  indexes: {
    r'supabaseId': IndexSchema(
      id: 2753382765909358918,
      name: r'supabaseId',
      unique: false,
      replace: false,
      properties: [
        IndexPropertySchema(
          name: r'supabaseId',
          type: IndexType.hash,
          caseSensitive: true,
        )
      ],
    ),
    r'empresaId': IndexSchema(
      id: 4061495233042072508,
      name: r'empresaId',
      unique: false,
      replace: false,
      properties: [
        IndexPropertySchema(
          name: r'empresaId',
          type: IndexType.hash,
          caseSensitive: true,
        )
      ],
    ),
    r'vendaLocalId': IndexSchema(
      id: 1187682264922099292,
      name: r'vendaLocalId',
      unique: false,
      replace: false,
      properties: [
        IndexPropertySchema(
          name: r'vendaLocalId',
          type: IndexType.value,
          caseSensitive: false,
        )
      ],
    ),
    r'idempotencyKey': IndexSchema(
      id: 6522471565226449816,
      name: r'idempotencyKey',
      unique: false,
      replace: false,
      properties: [
        IndexPropertySchema(
          name: r'idempotencyKey',
          type: IndexType.hash,
          caseSensitive: true,
        )
      ],
    )
  },
  links: {},
  embeddedSchemas: {},
  getId: _trocaVendaLocalGetId,
  getLinks: _trocaVendaLocalGetLinks,
  attach: _trocaVendaLocalAttach,
  version: '3.3.2',
);

int _trocaVendaLocalEstimateSize(
  TrocaVendaLocal object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  {
    final value = object.empresaId;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  {
    final value = object.formaPagamentoAcerto;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  bytesCount += 3 + object.idempotencyKey.length * 3;
  bytesCount += 3 + object.itensJson.length * 3;
  bytesCount += 3 + object.motivo.length * 3;
  {
    final value = object.supabaseId;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  bytesCount += 3 + object.tipoAcerto.length * 3;
  return bytesCount;
}

void _trocaVendaLocalSerialize(
  TrocaVendaLocal object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeDateTime(offsets[0], object.createdAt);
  writer.writeDouble(offsets[1], object.diferenca);
  writer.writeString(offsets[2], object.empresaId);
  writer.writeString(offsets[3], object.formaPagamentoAcerto);
  writer.writeString(offsets[4], object.idempotencyKey);
  writer.writeString(offsets[5], object.itensJson);
  writer.writeString(offsets[6], object.motivo);
  writer.writeString(offsets[7], object.supabaseId);
  writer.writeBool(offsets[8], object.syncPending);
  writer.writeString(offsets[9], object.tipoAcerto);
  writer.writeDouble(offsets[10], object.valorDevolvido);
  writer.writeDouble(offsets[11], object.valorNovo);
  writer.writeLong(offsets[12], object.vendaLocalId);
}

TrocaVendaLocal _trocaVendaLocalDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = TrocaVendaLocal();
  object.createdAt = reader.readDateTime(offsets[0]);
  object.diferenca = reader.readDouble(offsets[1]);
  object.empresaId = reader.readStringOrNull(offsets[2]);
  object.formaPagamentoAcerto = reader.readStringOrNull(offsets[3]);
  object.id = id;
  object.idempotencyKey = reader.readString(offsets[4]);
  object.itensJson = reader.readString(offsets[5]);
  object.motivo = reader.readString(offsets[6]);
  object.supabaseId = reader.readStringOrNull(offsets[7]);
  object.syncPending = reader.readBool(offsets[8]);
  object.tipoAcerto = reader.readString(offsets[9]);
  object.valorDevolvido = reader.readDouble(offsets[10]);
  object.valorNovo = reader.readDouble(offsets[11]);
  object.vendaLocalId = reader.readLongOrNull(offsets[12]);
  return object;
}

P _trocaVendaLocalDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readDateTime(offset)) as P;
    case 1:
      return (reader.readDouble(offset)) as P;
    case 2:
      return (reader.readStringOrNull(offset)) as P;
    case 3:
      return (reader.readStringOrNull(offset)) as P;
    case 4:
      return (reader.readString(offset)) as P;
    case 5:
      return (reader.readString(offset)) as P;
    case 6:
      return (reader.readString(offset)) as P;
    case 7:
      return (reader.readStringOrNull(offset)) as P;
    case 8:
      return (reader.readBool(offset)) as P;
    case 9:
      return (reader.readString(offset)) as P;
    case 10:
      return (reader.readDouble(offset)) as P;
    case 11:
      return (reader.readDouble(offset)) as P;
    case 12:
      return (reader.readLongOrNull(offset)) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

Id _trocaVendaLocalGetId(TrocaVendaLocal object) {
  return object.id;
}

List<IsarLinkBase<dynamic>> _trocaVendaLocalGetLinks(TrocaVendaLocal object) {
  return [];
}

void _trocaVendaLocalAttach(
    IsarCollection<dynamic> col, Id id, TrocaVendaLocal object) {
  object.id = id;
}

extension TrocaVendaLocalQueryWhereSort
    on QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QWhere> {
  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterWhere> anyId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterWhere>
      anyVendaLocalId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        const IndexWhereClause.any(indexName: r'vendaLocalId'),
      );
    });
  }
}

extension TrocaVendaLocalQueryWhere
    on QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QWhereClause> {
  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterWhereClause> idEqualTo(
      Id id) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(
        lower: id,
        upper: id,
      ));
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterWhereClause>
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

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterWhereClause>
      idGreaterThan(Id id, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: id, includeLower: include),
      );
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterWhereClause> idLessThan(
      Id id,
      {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: id, includeUpper: include),
      );
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterWhereClause> idBetween(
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

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterWhereClause>
      supabaseIdIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(
        indexName: r'supabaseId',
        value: [null],
      ));
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterWhereClause>
      supabaseIdIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.between(
        indexName: r'supabaseId',
        lower: [null],
        includeLower: false,
        upper: [],
      ));
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterWhereClause>
      supabaseIdEqualTo(String? supabaseId) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(
        indexName: r'supabaseId',
        value: [supabaseId],
      ));
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterWhereClause>
      supabaseIdNotEqualTo(String? supabaseId) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'supabaseId',
              lower: [],
              upper: [supabaseId],
              includeUpper: false,
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'supabaseId',
              lower: [supabaseId],
              includeLower: false,
              upper: [],
            ));
      } else {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'supabaseId',
              lower: [supabaseId],
              includeLower: false,
              upper: [],
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'supabaseId',
              lower: [],
              upper: [supabaseId],
              includeUpper: false,
            ));
      }
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterWhereClause>
      empresaIdIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(
        indexName: r'empresaId',
        value: [null],
      ));
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterWhereClause>
      empresaIdIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.between(
        indexName: r'empresaId',
        lower: [null],
        includeLower: false,
        upper: [],
      ));
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterWhereClause>
      empresaIdEqualTo(String? empresaId) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(
        indexName: r'empresaId',
        value: [empresaId],
      ));
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterWhereClause>
      empresaIdNotEqualTo(String? empresaId) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'empresaId',
              lower: [],
              upper: [empresaId],
              includeUpper: false,
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'empresaId',
              lower: [empresaId],
              includeLower: false,
              upper: [],
            ));
      } else {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'empresaId',
              lower: [empresaId],
              includeLower: false,
              upper: [],
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'empresaId',
              lower: [],
              upper: [empresaId],
              includeUpper: false,
            ));
      }
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterWhereClause>
      vendaLocalIdIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(
        indexName: r'vendaLocalId',
        value: [null],
      ));
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterWhereClause>
      vendaLocalIdIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.between(
        indexName: r'vendaLocalId',
        lower: [null],
        includeLower: false,
        upper: [],
      ));
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterWhereClause>
      vendaLocalIdEqualTo(int? vendaLocalId) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(
        indexName: r'vendaLocalId',
        value: [vendaLocalId],
      ));
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterWhereClause>
      vendaLocalIdNotEqualTo(int? vendaLocalId) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'vendaLocalId',
              lower: [],
              upper: [vendaLocalId],
              includeUpper: false,
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'vendaLocalId',
              lower: [vendaLocalId],
              includeLower: false,
              upper: [],
            ));
      } else {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'vendaLocalId',
              lower: [vendaLocalId],
              includeLower: false,
              upper: [],
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'vendaLocalId',
              lower: [],
              upper: [vendaLocalId],
              includeUpper: false,
            ));
      }
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterWhereClause>
      vendaLocalIdGreaterThan(
    int? vendaLocalId, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.between(
        indexName: r'vendaLocalId',
        lower: [vendaLocalId],
        includeLower: include,
        upper: [],
      ));
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterWhereClause>
      vendaLocalIdLessThan(
    int? vendaLocalId, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.between(
        indexName: r'vendaLocalId',
        lower: [],
        upper: [vendaLocalId],
        includeUpper: include,
      ));
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterWhereClause>
      vendaLocalIdBetween(
    int? lowerVendaLocalId,
    int? upperVendaLocalId, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.between(
        indexName: r'vendaLocalId',
        lower: [lowerVendaLocalId],
        includeLower: includeLower,
        upper: [upperVendaLocalId],
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterWhereClause>
      idempotencyKeyEqualTo(String idempotencyKey) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(
        indexName: r'idempotencyKey',
        value: [idempotencyKey],
      ));
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterWhereClause>
      idempotencyKeyNotEqualTo(String idempotencyKey) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'idempotencyKey',
              lower: [],
              upper: [idempotencyKey],
              includeUpper: false,
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'idempotencyKey',
              lower: [idempotencyKey],
              includeLower: false,
              upper: [],
            ));
      } else {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'idempotencyKey',
              lower: [idempotencyKey],
              includeLower: false,
              upper: [],
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'idempotencyKey',
              lower: [],
              upper: [idempotencyKey],
              includeUpper: false,
            ));
      }
    });
  }
}

extension TrocaVendaLocalQueryFilter
    on QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QFilterCondition> {
  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterFilterCondition>
      createdAtEqualTo(DateTime value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'createdAt',
        value: value,
      ));
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterFilterCondition>
      createdAtGreaterThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'createdAt',
        value: value,
      ));
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterFilterCondition>
      createdAtLessThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'createdAt',
        value: value,
      ));
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterFilterCondition>
      createdAtBetween(
    DateTime lower,
    DateTime upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'createdAt',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterFilterCondition>
      diferencaEqualTo(
    double value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'diferenca',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterFilterCondition>
      diferencaGreaterThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'diferenca',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterFilterCondition>
      diferencaLessThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'diferenca',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterFilterCondition>
      diferencaBetween(
    double lower,
    double upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'diferenca',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterFilterCondition>
      empresaIdIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'empresaId',
      ));
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterFilterCondition>
      empresaIdIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'empresaId',
      ));
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterFilterCondition>
      empresaIdEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'empresaId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterFilterCondition>
      empresaIdGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'empresaId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterFilterCondition>
      empresaIdLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'empresaId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterFilterCondition>
      empresaIdBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'empresaId',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterFilterCondition>
      empresaIdStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'empresaId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterFilterCondition>
      empresaIdEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'empresaId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterFilterCondition>
      empresaIdContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'empresaId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterFilterCondition>
      empresaIdMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'empresaId',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterFilterCondition>
      empresaIdIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'empresaId',
        value: '',
      ));
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterFilterCondition>
      empresaIdIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'empresaId',
        value: '',
      ));
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterFilterCondition>
      formaPagamentoAcertoIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'formaPagamentoAcerto',
      ));
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterFilterCondition>
      formaPagamentoAcertoIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'formaPagamentoAcerto',
      ));
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterFilterCondition>
      formaPagamentoAcertoEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'formaPagamentoAcerto',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterFilterCondition>
      formaPagamentoAcertoGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'formaPagamentoAcerto',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterFilterCondition>
      formaPagamentoAcertoLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'formaPagamentoAcerto',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterFilterCondition>
      formaPagamentoAcertoBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'formaPagamentoAcerto',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterFilterCondition>
      formaPagamentoAcertoStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'formaPagamentoAcerto',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterFilterCondition>
      formaPagamentoAcertoEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'formaPagamentoAcerto',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterFilterCondition>
      formaPagamentoAcertoContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'formaPagamentoAcerto',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterFilterCondition>
      formaPagamentoAcertoMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'formaPagamentoAcerto',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterFilterCondition>
      formaPagamentoAcertoIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'formaPagamentoAcerto',
        value: '',
      ));
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterFilterCondition>
      formaPagamentoAcertoIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'formaPagamentoAcerto',
        value: '',
      ));
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterFilterCondition>
      idEqualTo(Id value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterFilterCondition>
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

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterFilterCondition>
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

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterFilterCondition>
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

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterFilterCondition>
      idempotencyKeyEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'idempotencyKey',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterFilterCondition>
      idempotencyKeyGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'idempotencyKey',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterFilterCondition>
      idempotencyKeyLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'idempotencyKey',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterFilterCondition>
      idempotencyKeyBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'idempotencyKey',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterFilterCondition>
      idempotencyKeyStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'idempotencyKey',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterFilterCondition>
      idempotencyKeyEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'idempotencyKey',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterFilterCondition>
      idempotencyKeyContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'idempotencyKey',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterFilterCondition>
      idempotencyKeyMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'idempotencyKey',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterFilterCondition>
      idempotencyKeyIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'idempotencyKey',
        value: '',
      ));
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterFilterCondition>
      idempotencyKeyIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'idempotencyKey',
        value: '',
      ));
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterFilterCondition>
      itensJsonEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'itensJson',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterFilterCondition>
      itensJsonGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'itensJson',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterFilterCondition>
      itensJsonLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'itensJson',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterFilterCondition>
      itensJsonBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'itensJson',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterFilterCondition>
      itensJsonStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'itensJson',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterFilterCondition>
      itensJsonEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'itensJson',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterFilterCondition>
      itensJsonContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'itensJson',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterFilterCondition>
      itensJsonMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'itensJson',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterFilterCondition>
      itensJsonIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'itensJson',
        value: '',
      ));
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterFilterCondition>
      itensJsonIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'itensJson',
        value: '',
      ));
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterFilterCondition>
      motivoEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'motivo',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterFilterCondition>
      motivoGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'motivo',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterFilterCondition>
      motivoLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'motivo',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterFilterCondition>
      motivoBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'motivo',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterFilterCondition>
      motivoStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'motivo',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterFilterCondition>
      motivoEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'motivo',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterFilterCondition>
      motivoContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'motivo',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterFilterCondition>
      motivoMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'motivo',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterFilterCondition>
      motivoIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'motivo',
        value: '',
      ));
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterFilterCondition>
      motivoIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'motivo',
        value: '',
      ));
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterFilterCondition>
      supabaseIdIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'supabaseId',
      ));
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterFilterCondition>
      supabaseIdIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'supabaseId',
      ));
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterFilterCondition>
      supabaseIdEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'supabaseId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterFilterCondition>
      supabaseIdGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'supabaseId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterFilterCondition>
      supabaseIdLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'supabaseId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterFilterCondition>
      supabaseIdBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'supabaseId',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterFilterCondition>
      supabaseIdStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'supabaseId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterFilterCondition>
      supabaseIdEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'supabaseId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterFilterCondition>
      supabaseIdContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'supabaseId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterFilterCondition>
      supabaseIdMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'supabaseId',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterFilterCondition>
      supabaseIdIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'supabaseId',
        value: '',
      ));
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterFilterCondition>
      supabaseIdIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'supabaseId',
        value: '',
      ));
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterFilterCondition>
      syncPendingEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'syncPending',
        value: value,
      ));
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterFilterCondition>
      tipoAcertoEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'tipoAcerto',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterFilterCondition>
      tipoAcertoGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'tipoAcerto',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterFilterCondition>
      tipoAcertoLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'tipoAcerto',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterFilterCondition>
      tipoAcertoBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'tipoAcerto',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterFilterCondition>
      tipoAcertoStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'tipoAcerto',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterFilterCondition>
      tipoAcertoEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'tipoAcerto',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterFilterCondition>
      tipoAcertoContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'tipoAcerto',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterFilterCondition>
      tipoAcertoMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'tipoAcerto',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterFilterCondition>
      tipoAcertoIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'tipoAcerto',
        value: '',
      ));
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterFilterCondition>
      tipoAcertoIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'tipoAcerto',
        value: '',
      ));
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterFilterCondition>
      valorDevolvidoEqualTo(
    double value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'valorDevolvido',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterFilterCondition>
      valorDevolvidoGreaterThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'valorDevolvido',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterFilterCondition>
      valorDevolvidoLessThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'valorDevolvido',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterFilterCondition>
      valorDevolvidoBetween(
    double lower,
    double upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'valorDevolvido',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterFilterCondition>
      valorNovoEqualTo(
    double value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'valorNovo',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterFilterCondition>
      valorNovoGreaterThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'valorNovo',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterFilterCondition>
      valorNovoLessThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'valorNovo',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterFilterCondition>
      valorNovoBetween(
    double lower,
    double upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'valorNovo',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterFilterCondition>
      vendaLocalIdIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'vendaLocalId',
      ));
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterFilterCondition>
      vendaLocalIdIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'vendaLocalId',
      ));
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterFilterCondition>
      vendaLocalIdEqualTo(int? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'vendaLocalId',
        value: value,
      ));
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterFilterCondition>
      vendaLocalIdGreaterThan(
    int? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'vendaLocalId',
        value: value,
      ));
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterFilterCondition>
      vendaLocalIdLessThan(
    int? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'vendaLocalId',
        value: value,
      ));
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterFilterCondition>
      vendaLocalIdBetween(
    int? lower,
    int? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'vendaLocalId',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }
}

extension TrocaVendaLocalQueryObject
    on QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QFilterCondition> {}

extension TrocaVendaLocalQueryLinks
    on QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QFilterCondition> {}

extension TrocaVendaLocalQuerySortBy
    on QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QSortBy> {
  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterSortBy>
      sortByCreatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'createdAt', Sort.asc);
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterSortBy>
      sortByCreatedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'createdAt', Sort.desc);
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterSortBy>
      sortByDiferenca() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'diferenca', Sort.asc);
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterSortBy>
      sortByDiferencaDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'diferenca', Sort.desc);
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterSortBy>
      sortByEmpresaId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'empresaId', Sort.asc);
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterSortBy>
      sortByEmpresaIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'empresaId', Sort.desc);
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterSortBy>
      sortByFormaPagamentoAcerto() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'formaPagamentoAcerto', Sort.asc);
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterSortBy>
      sortByFormaPagamentoAcertoDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'formaPagamentoAcerto', Sort.desc);
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterSortBy>
      sortByIdempotencyKey() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'idempotencyKey', Sort.asc);
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterSortBy>
      sortByIdempotencyKeyDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'idempotencyKey', Sort.desc);
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterSortBy>
      sortByItensJson() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'itensJson', Sort.asc);
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterSortBy>
      sortByItensJsonDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'itensJson', Sort.desc);
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterSortBy> sortByMotivo() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'motivo', Sort.asc);
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterSortBy>
      sortByMotivoDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'motivo', Sort.desc);
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterSortBy>
      sortBySupabaseId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'supabaseId', Sort.asc);
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterSortBy>
      sortBySupabaseIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'supabaseId', Sort.desc);
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterSortBy>
      sortBySyncPending() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'syncPending', Sort.asc);
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterSortBy>
      sortBySyncPendingDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'syncPending', Sort.desc);
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterSortBy>
      sortByTipoAcerto() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'tipoAcerto', Sort.asc);
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterSortBy>
      sortByTipoAcertoDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'tipoAcerto', Sort.desc);
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterSortBy>
      sortByValorDevolvido() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'valorDevolvido', Sort.asc);
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterSortBy>
      sortByValorDevolvidoDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'valorDevolvido', Sort.desc);
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterSortBy>
      sortByValorNovo() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'valorNovo', Sort.asc);
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterSortBy>
      sortByValorNovoDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'valorNovo', Sort.desc);
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterSortBy>
      sortByVendaLocalId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'vendaLocalId', Sort.asc);
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterSortBy>
      sortByVendaLocalIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'vendaLocalId', Sort.desc);
    });
  }
}

extension TrocaVendaLocalQuerySortThenBy
    on QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QSortThenBy> {
  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterSortBy>
      thenByCreatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'createdAt', Sort.asc);
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterSortBy>
      thenByCreatedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'createdAt', Sort.desc);
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterSortBy>
      thenByDiferenca() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'diferenca', Sort.asc);
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterSortBy>
      thenByDiferencaDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'diferenca', Sort.desc);
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterSortBy>
      thenByEmpresaId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'empresaId', Sort.asc);
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterSortBy>
      thenByEmpresaIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'empresaId', Sort.desc);
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterSortBy>
      thenByFormaPagamentoAcerto() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'formaPagamentoAcerto', Sort.asc);
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterSortBy>
      thenByFormaPagamentoAcertoDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'formaPagamentoAcerto', Sort.desc);
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterSortBy> thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterSortBy> thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterSortBy>
      thenByIdempotencyKey() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'idempotencyKey', Sort.asc);
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterSortBy>
      thenByIdempotencyKeyDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'idempotencyKey', Sort.desc);
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterSortBy>
      thenByItensJson() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'itensJson', Sort.asc);
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterSortBy>
      thenByItensJsonDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'itensJson', Sort.desc);
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterSortBy> thenByMotivo() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'motivo', Sort.asc);
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterSortBy>
      thenByMotivoDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'motivo', Sort.desc);
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterSortBy>
      thenBySupabaseId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'supabaseId', Sort.asc);
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterSortBy>
      thenBySupabaseIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'supabaseId', Sort.desc);
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterSortBy>
      thenBySyncPending() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'syncPending', Sort.asc);
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterSortBy>
      thenBySyncPendingDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'syncPending', Sort.desc);
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterSortBy>
      thenByTipoAcerto() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'tipoAcerto', Sort.asc);
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterSortBy>
      thenByTipoAcertoDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'tipoAcerto', Sort.desc);
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterSortBy>
      thenByValorDevolvido() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'valorDevolvido', Sort.asc);
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterSortBy>
      thenByValorDevolvidoDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'valorDevolvido', Sort.desc);
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterSortBy>
      thenByValorNovo() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'valorNovo', Sort.asc);
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterSortBy>
      thenByValorNovoDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'valorNovo', Sort.desc);
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterSortBy>
      thenByVendaLocalId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'vendaLocalId', Sort.asc);
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QAfterSortBy>
      thenByVendaLocalIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'vendaLocalId', Sort.desc);
    });
  }
}

extension TrocaVendaLocalQueryWhereDistinct
    on QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QDistinct> {
  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QDistinct>
      distinctByCreatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'createdAt');
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QDistinct>
      distinctByDiferenca() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'diferenca');
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QDistinct> distinctByEmpresaId(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'empresaId', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QDistinct>
      distinctByFormaPagamentoAcerto({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'formaPagamentoAcerto',
          caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QDistinct>
      distinctByIdempotencyKey({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'idempotencyKey',
          caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QDistinct> distinctByItensJson(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'itensJson', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QDistinct> distinctByMotivo(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'motivo', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QDistinct>
      distinctBySupabaseId({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'supabaseId', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QDistinct>
      distinctBySyncPending() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'syncPending');
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QDistinct>
      distinctByTipoAcerto({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'tipoAcerto', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QDistinct>
      distinctByValorDevolvido() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'valorDevolvido');
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QDistinct>
      distinctByValorNovo() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'valorNovo');
    });
  }

  QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QDistinct>
      distinctByVendaLocalId() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'vendaLocalId');
    });
  }
}

extension TrocaVendaLocalQueryProperty
    on QueryBuilder<TrocaVendaLocal, TrocaVendaLocal, QQueryProperty> {
  QueryBuilder<TrocaVendaLocal, int, QQueryOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'id');
    });
  }

  QueryBuilder<TrocaVendaLocal, DateTime, QQueryOperations>
      createdAtProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'createdAt');
    });
  }

  QueryBuilder<TrocaVendaLocal, double, QQueryOperations> diferencaProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'diferenca');
    });
  }

  QueryBuilder<TrocaVendaLocal, String?, QQueryOperations> empresaIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'empresaId');
    });
  }

  QueryBuilder<TrocaVendaLocal, String?, QQueryOperations>
      formaPagamentoAcertoProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'formaPagamentoAcerto');
    });
  }

  QueryBuilder<TrocaVendaLocal, String, QQueryOperations>
      idempotencyKeyProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'idempotencyKey');
    });
  }

  QueryBuilder<TrocaVendaLocal, String, QQueryOperations> itensJsonProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'itensJson');
    });
  }

  QueryBuilder<TrocaVendaLocal, String, QQueryOperations> motivoProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'motivo');
    });
  }

  QueryBuilder<TrocaVendaLocal, String?, QQueryOperations>
      supabaseIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'supabaseId');
    });
  }

  QueryBuilder<TrocaVendaLocal, bool, QQueryOperations> syncPendingProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'syncPending');
    });
  }

  QueryBuilder<TrocaVendaLocal, String, QQueryOperations> tipoAcertoProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'tipoAcerto');
    });
  }

  QueryBuilder<TrocaVendaLocal, double, QQueryOperations>
      valorDevolvidoProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'valorDevolvido');
    });
  }

  QueryBuilder<TrocaVendaLocal, double, QQueryOperations> valorNovoProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'valorNovo');
    });
  }

  QueryBuilder<TrocaVendaLocal, int?, QQueryOperations> vendaLocalIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'vendaLocalId');
    });
  }
}
