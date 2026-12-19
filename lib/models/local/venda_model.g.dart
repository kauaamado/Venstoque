// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'venda_model.dart';

// **************************************************************************
// IsarCollectionGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types

extension GetVendaLocalCollection on Isar {
  IsarCollection<VendaLocal> get vendaLocals => this.collection();
}

const VendaLocalSchema = CollectionSchema(
  name: r'VendaLocal',
  id: 5162636752435704399,
  properties: {
    r'bootstrapGeneration': PropertySchema(
      id: 0,
      name: r'bootstrapGeneration',
      type: IsarType.long,
    ),
    r'canceladaEm': PropertySchema(
      id: 1,
      name: r'canceladaEm',
      type: IsarType.dateTime,
    ),
    r'clienteLocalId': PropertySchema(
      id: 2,
      name: r'clienteLocalId',
      type: IsarType.string,
    ),
    r'dataPrevistaRepasse': PropertySchema(
      id: 3,
      name: r'dataPrevistaRepasse',
      type: IsarType.dateTime,
    ),
    r'dataVenda': PropertySchema(
      id: 4,
      name: r'dataVenda',
      type: IsarType.dateTime,
    ),
    r'desconto': PropertySchema(
      id: 5,
      name: r'desconto',
      type: IsarType.double,
    ),
    r'editadaEm': PropertySchema(
      id: 6,
      name: r'editadaEm',
      type: IsarType.dateTime,
    ),
    r'empresaId': PropertySchema(
      id: 7,
      name: r'empresaId',
      type: IsarType.string,
    ),
    r'legacyId': PropertySchema(
      id: 8,
      name: r'legacyId',
      type: IsarType.long,
    ),
    r'motivoCancelamento': PropertySchema(
      id: 9,
      name: r'motivoCancelamento',
      type: IsarType.string,
    ),
    r'observacoes': PropertySchema(
      id: 10,
      name: r'observacoes',
      type: IsarType.string,
    ),
    r'regraVersao': PropertySchema(
      id: 11,
      name: r'regraVersao',
      type: IsarType.long,
    ),
    r'rowVersion': PropertySchema(
      id: 12,
      name: r'rowVersion',
      type: IsarType.long,
    ),
    r'status': PropertySchema(
      id: 13,
      name: r'status',
      type: IsarType.string,
    ),
    r'supabaseId': PropertySchema(
      id: 14,
      name: r'supabaseId',
      type: IsarType.string,
    ),
    r'syncOperationId': PropertySchema(
      id: 15,
      name: r'syncOperationId',
      type: IsarType.string,
    ),
    r'syncPending': PropertySchema(
      id: 16,
      name: r'syncPending',
      type: IsarType.bool,
    ),
    r'syncRevision': PropertySchema(
      id: 17,
      name: r'syncRevision',
      type: IsarType.long,
    ),
    r'taxaMeioPagamento': PropertySchema(
      id: 18,
      name: r'taxaMeioPagamento',
      type: IsarType.double,
    ),
    r'tipoPagamento': PropertySchema(
      id: 19,
      name: r'tipoPagamento',
      type: IsarType.string,
    ),
    r'valorBruto': PropertySchema(
      id: 20,
      name: r'valorBruto',
      type: IsarType.double,
    ),
    r'valorEntrada': PropertySchema(
      id: 21,
      name: r'valorEntrada',
      type: IsarType.double,
    ),
    r'valorLiquidoRepasse': PropertySchema(
      id: 22,
      name: r'valorLiquidoRepasse',
      type: IsarType.double,
    ),
    r'valorTotal': PropertySchema(
      id: 23,
      name: r'valorTotal',
      type: IsarType.double,
    )
  },
  estimateSize: _vendaLocalEstimateSize,
  serialize: _vendaLocalSerialize,
  deserialize: _vendaLocalDeserialize,
  deserializeProp: _vendaLocalDeserializeProp,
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
    r'dataVenda': IndexSchema(
      id: 7553672236023829952,
      name: r'dataVenda',
      unique: false,
      replace: false,
      properties: [
        IndexPropertySchema(
          name: r'dataVenda',
          type: IndexType.value,
          caseSensitive: false,
        )
      ],
    ),
    r'clienteLocalId': IndexSchema(
      id: 3867318844164730876,
      name: r'clienteLocalId',
      unique: false,
      replace: false,
      properties: [
        IndexPropertySchema(
          name: r'clienteLocalId',
          type: IndexType.hash,
          caseSensitive: true,
        )
      ],
    )
  },
  links: {
    r'cliente': LinkSchema(
      id: -8619936429595979693,
      name: r'cliente',
      target: r'ClienteLocal',
      single: true,
    )
  },
  embeddedSchemas: {},
  getId: _vendaLocalGetId,
  getLinks: _vendaLocalGetLinks,
  attach: _vendaLocalAttach,
  version: '3.3.2',
);

int _vendaLocalEstimateSize(
  VendaLocal object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  {
    final value = object.clienteLocalId;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  {
    final value = object.empresaId;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  {
    final value = object.motivoCancelamento;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  bytesCount += 3 + object.observacoes.length * 3;
  bytesCount += 3 + object.status.length * 3;
  {
    final value = object.supabaseId;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  {
    final value = object.syncOperationId;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  bytesCount += 3 + object.tipoPagamento.length * 3;
  return bytesCount;
}

void _vendaLocalSerialize(
  VendaLocal object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeLong(offsets[0], object.bootstrapGeneration);
  writer.writeDateTime(offsets[1], object.canceladaEm);
  writer.writeString(offsets[2], object.clienteLocalId);
  writer.writeDateTime(offsets[3], object.dataPrevistaRepasse);
  writer.writeDateTime(offsets[4], object.dataVenda);
  writer.writeDouble(offsets[5], object.desconto);
  writer.writeDateTime(offsets[6], object.editadaEm);
  writer.writeString(offsets[7], object.empresaId);
  writer.writeLong(offsets[8], object.legacyId);
  writer.writeString(offsets[9], object.motivoCancelamento);
  writer.writeString(offsets[10], object.observacoes);
  writer.writeLong(offsets[11], object.regraVersao);
  writer.writeLong(offsets[12], object.rowVersion);
  writer.writeString(offsets[13], object.status);
  writer.writeString(offsets[14], object.supabaseId);
  writer.writeString(offsets[15], object.syncOperationId);
  writer.writeBool(offsets[16], object.syncPending);
  writer.writeLong(offsets[17], object.syncRevision);
  writer.writeDouble(offsets[18], object.taxaMeioPagamento);
  writer.writeString(offsets[19], object.tipoPagamento);
  writer.writeDouble(offsets[20], object.valorBruto);
  writer.writeDouble(offsets[21], object.valorEntrada);
  writer.writeDouble(offsets[22], object.valorLiquidoRepasse);
  writer.writeDouble(offsets[23], object.valorTotal);
}

VendaLocal _vendaLocalDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = VendaLocal();
  object.bootstrapGeneration = reader.readLong(offsets[0]);
  object.canceladaEm = reader.readDateTimeOrNull(offsets[1]);
  object.clienteLocalId = reader.readStringOrNull(offsets[2]);
  object.dataPrevistaRepasse = reader.readDateTimeOrNull(offsets[3]);
  object.dataVenda = reader.readDateTime(offsets[4]);
  object.desconto = reader.readDouble(offsets[5]);
  object.editadaEm = reader.readDateTimeOrNull(offsets[6]);
  object.empresaId = reader.readStringOrNull(offsets[7]);
  object.id = id;
  object.legacyId = reader.readLongOrNull(offsets[8]);
  object.motivoCancelamento = reader.readStringOrNull(offsets[9]);
  object.observacoes = reader.readString(offsets[10]);
  object.regraVersao = reader.readLongOrNull(offsets[11]);
  object.rowVersion = reader.readLong(offsets[12]);
  object.status = reader.readString(offsets[13]);
  object.supabaseId = reader.readStringOrNull(offsets[14]);
  object.syncOperationId = reader.readStringOrNull(offsets[15]);
  object.syncPending = reader.readBool(offsets[16]);
  object.syncRevision = reader.readLong(offsets[17]);
  object.taxaMeioPagamento = reader.readDouble(offsets[18]);
  object.tipoPagamento = reader.readString(offsets[19]);
  object.valorBruto = reader.readDoubleOrNull(offsets[20]);
  object.valorEntrada = reader.readDouble(offsets[21]);
  object.valorLiquidoRepasse = reader.readDoubleOrNull(offsets[22]);
  object.valorTotal = reader.readDouble(offsets[23]);
  return object;
}

P _vendaLocalDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readLong(offset)) as P;
    case 1:
      return (reader.readDateTimeOrNull(offset)) as P;
    case 2:
      return (reader.readStringOrNull(offset)) as P;
    case 3:
      return (reader.readDateTimeOrNull(offset)) as P;
    case 4:
      return (reader.readDateTime(offset)) as P;
    case 5:
      return (reader.readDouble(offset)) as P;
    case 6:
      return (reader.readDateTimeOrNull(offset)) as P;
    case 7:
      return (reader.readStringOrNull(offset)) as P;
    case 8:
      return (reader.readLongOrNull(offset)) as P;
    case 9:
      return (reader.readStringOrNull(offset)) as P;
    case 10:
      return (reader.readString(offset)) as P;
    case 11:
      return (reader.readLongOrNull(offset)) as P;
    case 12:
      return (reader.readLong(offset)) as P;
    case 13:
      return (reader.readString(offset)) as P;
    case 14:
      return (reader.readStringOrNull(offset)) as P;
    case 15:
      return (reader.readStringOrNull(offset)) as P;
    case 16:
      return (reader.readBool(offset)) as P;
    case 17:
      return (reader.readLong(offset)) as P;
    case 18:
      return (reader.readDouble(offset)) as P;
    case 19:
      return (reader.readString(offset)) as P;
    case 20:
      return (reader.readDoubleOrNull(offset)) as P;
    case 21:
      return (reader.readDouble(offset)) as P;
    case 22:
      return (reader.readDoubleOrNull(offset)) as P;
    case 23:
      return (reader.readDouble(offset)) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

Id _vendaLocalGetId(VendaLocal object) {
  return object.id;
}

List<IsarLinkBase<dynamic>> _vendaLocalGetLinks(VendaLocal object) {
  return [object.cliente];
}

void _vendaLocalAttach(IsarCollection<dynamic> col, Id id, VendaLocal object) {
  object.id = id;
  object.cliente
      .attach(col, col.isar.collection<ClienteLocal>(), r'cliente', id);
}

extension VendaLocalQueryWhereSort
    on QueryBuilder<VendaLocal, VendaLocal, QWhere> {
  QueryBuilder<VendaLocal, VendaLocal, QAfterWhere> anyId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterWhere> anyDataVenda() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        const IndexWhereClause.any(indexName: r'dataVenda'),
      );
    });
  }
}

extension VendaLocalQueryWhere
    on QueryBuilder<VendaLocal, VendaLocal, QWhereClause> {
  QueryBuilder<VendaLocal, VendaLocal, QAfterWhereClause> idEqualTo(Id id) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(
        lower: id,
        upper: id,
      ));
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterWhereClause> idNotEqualTo(Id id) {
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

  QueryBuilder<VendaLocal, VendaLocal, QAfterWhereClause> idGreaterThan(Id id,
      {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: id, includeLower: include),
      );
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterWhereClause> idLessThan(Id id,
      {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: id, includeUpper: include),
      );
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterWhereClause> idBetween(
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

  QueryBuilder<VendaLocal, VendaLocal, QAfterWhereClause> supabaseIdIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(
        indexName: r'supabaseId',
        value: [null],
      ));
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterWhereClause>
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

  QueryBuilder<VendaLocal, VendaLocal, QAfterWhereClause> supabaseIdEqualTo(
      String? supabaseId) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(
        indexName: r'supabaseId',
        value: [supabaseId],
      ));
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterWhereClause> supabaseIdNotEqualTo(
      String? supabaseId) {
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

  QueryBuilder<VendaLocal, VendaLocal, QAfterWhereClause> empresaIdIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(
        indexName: r'empresaId',
        value: [null],
      ));
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterWhereClause> empresaIdIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.between(
        indexName: r'empresaId',
        lower: [null],
        includeLower: false,
        upper: [],
      ));
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterWhereClause> empresaIdEqualTo(
      String? empresaId) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(
        indexName: r'empresaId',
        value: [empresaId],
      ));
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterWhereClause> empresaIdNotEqualTo(
      String? empresaId) {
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

  QueryBuilder<VendaLocal, VendaLocal, QAfterWhereClause> dataVendaEqualTo(
      DateTime dataVenda) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(
        indexName: r'dataVenda',
        value: [dataVenda],
      ));
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterWhereClause> dataVendaNotEqualTo(
      DateTime dataVenda) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'dataVenda',
              lower: [],
              upper: [dataVenda],
              includeUpper: false,
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'dataVenda',
              lower: [dataVenda],
              includeLower: false,
              upper: [],
            ));
      } else {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'dataVenda',
              lower: [dataVenda],
              includeLower: false,
              upper: [],
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'dataVenda',
              lower: [],
              upper: [dataVenda],
              includeUpper: false,
            ));
      }
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterWhereClause> dataVendaGreaterThan(
    DateTime dataVenda, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.between(
        indexName: r'dataVenda',
        lower: [dataVenda],
        includeLower: include,
        upper: [],
      ));
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterWhereClause> dataVendaLessThan(
    DateTime dataVenda, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.between(
        indexName: r'dataVenda',
        lower: [],
        upper: [dataVenda],
        includeUpper: include,
      ));
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterWhereClause> dataVendaBetween(
    DateTime lowerDataVenda,
    DateTime upperDataVenda, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.between(
        indexName: r'dataVenda',
        lower: [lowerDataVenda],
        includeLower: includeLower,
        upper: [upperDataVenda],
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterWhereClause>
      clienteLocalIdIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(
        indexName: r'clienteLocalId',
        value: [null],
      ));
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterWhereClause>
      clienteLocalIdIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.between(
        indexName: r'clienteLocalId',
        lower: [null],
        includeLower: false,
        upper: [],
      ));
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterWhereClause> clienteLocalIdEqualTo(
      String? clienteLocalId) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(
        indexName: r'clienteLocalId',
        value: [clienteLocalId],
      ));
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterWhereClause>
      clienteLocalIdNotEqualTo(String? clienteLocalId) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'clienteLocalId',
              lower: [],
              upper: [clienteLocalId],
              includeUpper: false,
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'clienteLocalId',
              lower: [clienteLocalId],
              includeLower: false,
              upper: [],
            ));
      } else {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'clienteLocalId',
              lower: [clienteLocalId],
              includeLower: false,
              upper: [],
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'clienteLocalId',
              lower: [],
              upper: [clienteLocalId],
              includeUpper: false,
            ));
      }
    });
  }
}

extension VendaLocalQueryFilter
    on QueryBuilder<VendaLocal, VendaLocal, QFilterCondition> {
  QueryBuilder<VendaLocal, VendaLocal, QAfterFilterCondition>
      bootstrapGenerationEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'bootstrapGeneration',
        value: value,
      ));
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterFilterCondition>
      bootstrapGenerationGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'bootstrapGeneration',
        value: value,
      ));
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterFilterCondition>
      bootstrapGenerationLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'bootstrapGeneration',
        value: value,
      ));
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterFilterCondition>
      bootstrapGenerationBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'bootstrapGeneration',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterFilterCondition>
      canceladaEmIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'canceladaEm',
      ));
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterFilterCondition>
      canceladaEmIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'canceladaEm',
      ));
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterFilterCondition>
      canceladaEmEqualTo(DateTime? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'canceladaEm',
        value: value,
      ));
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterFilterCondition>
      canceladaEmGreaterThan(
    DateTime? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'canceladaEm',
        value: value,
      ));
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterFilterCondition>
      canceladaEmLessThan(
    DateTime? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'canceladaEm',
        value: value,
      ));
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterFilterCondition>
      canceladaEmBetween(
    DateTime? lower,
    DateTime? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'canceladaEm',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterFilterCondition>
      clienteLocalIdIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'clienteLocalId',
      ));
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterFilterCondition>
      clienteLocalIdIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'clienteLocalId',
      ));
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterFilterCondition>
      clienteLocalIdEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'clienteLocalId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterFilterCondition>
      clienteLocalIdGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'clienteLocalId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterFilterCondition>
      clienteLocalIdLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'clienteLocalId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterFilterCondition>
      clienteLocalIdBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'clienteLocalId',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterFilterCondition>
      clienteLocalIdStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'clienteLocalId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterFilterCondition>
      clienteLocalIdEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'clienteLocalId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterFilterCondition>
      clienteLocalIdContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'clienteLocalId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterFilterCondition>
      clienteLocalIdMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'clienteLocalId',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterFilterCondition>
      clienteLocalIdIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'clienteLocalId',
        value: '',
      ));
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterFilterCondition>
      clienteLocalIdIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'clienteLocalId',
        value: '',
      ));
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterFilterCondition>
      dataPrevistaRepasseIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'dataPrevistaRepasse',
      ));
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterFilterCondition>
      dataPrevistaRepasseIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'dataPrevistaRepasse',
      ));
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterFilterCondition>
      dataPrevistaRepasseEqualTo(DateTime? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'dataPrevistaRepasse',
        value: value,
      ));
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterFilterCondition>
      dataPrevistaRepasseGreaterThan(
    DateTime? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'dataPrevistaRepasse',
        value: value,
      ));
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterFilterCondition>
      dataPrevistaRepasseLessThan(
    DateTime? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'dataPrevistaRepasse',
        value: value,
      ));
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterFilterCondition>
      dataPrevistaRepasseBetween(
    DateTime? lower,
    DateTime? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'dataPrevistaRepasse',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterFilterCondition> dataVendaEqualTo(
      DateTime value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'dataVenda',
        value: value,
      ));
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterFilterCondition>
      dataVendaGreaterThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'dataVenda',
        value: value,
      ));
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterFilterCondition> dataVendaLessThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'dataVenda',
        value: value,
      ));
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterFilterCondition> dataVendaBetween(
    DateTime lower,
    DateTime upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'dataVenda',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterFilterCondition> descontoEqualTo(
    double value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'desconto',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterFilterCondition>
      descontoGreaterThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'desconto',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterFilterCondition> descontoLessThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'desconto',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterFilterCondition> descontoBetween(
    double lower,
    double upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'desconto',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterFilterCondition>
      editadaEmIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'editadaEm',
      ));
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterFilterCondition>
      editadaEmIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'editadaEm',
      ));
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterFilterCondition> editadaEmEqualTo(
      DateTime? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'editadaEm',
        value: value,
      ));
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterFilterCondition>
      editadaEmGreaterThan(
    DateTime? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'editadaEm',
        value: value,
      ));
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterFilterCondition> editadaEmLessThan(
    DateTime? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'editadaEm',
        value: value,
      ));
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterFilterCondition> editadaEmBetween(
    DateTime? lower,
    DateTime? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'editadaEm',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterFilterCondition>
      empresaIdIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'empresaId',
      ));
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterFilterCondition>
      empresaIdIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'empresaId',
      ));
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterFilterCondition> empresaIdEqualTo(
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

  QueryBuilder<VendaLocal, VendaLocal, QAfterFilterCondition>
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

  QueryBuilder<VendaLocal, VendaLocal, QAfterFilterCondition> empresaIdLessThan(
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

  QueryBuilder<VendaLocal, VendaLocal, QAfterFilterCondition> empresaIdBetween(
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

  QueryBuilder<VendaLocal, VendaLocal, QAfterFilterCondition>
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

  QueryBuilder<VendaLocal, VendaLocal, QAfterFilterCondition> empresaIdEndsWith(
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

  QueryBuilder<VendaLocal, VendaLocal, QAfterFilterCondition> empresaIdContains(
      String value,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'empresaId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterFilterCondition> empresaIdMatches(
      String pattern,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'empresaId',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterFilterCondition>
      empresaIdIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'empresaId',
        value: '',
      ));
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterFilterCondition>
      empresaIdIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'empresaId',
        value: '',
      ));
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterFilterCondition> idEqualTo(
      Id value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterFilterCondition> idGreaterThan(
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

  QueryBuilder<VendaLocal, VendaLocal, QAfterFilterCondition> idLessThan(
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

  QueryBuilder<VendaLocal, VendaLocal, QAfterFilterCondition> idBetween(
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

  QueryBuilder<VendaLocal, VendaLocal, QAfterFilterCondition> legacyIdIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'legacyId',
      ));
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterFilterCondition>
      legacyIdIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'legacyId',
      ));
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterFilterCondition> legacyIdEqualTo(
      int? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'legacyId',
        value: value,
      ));
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterFilterCondition>
      legacyIdGreaterThan(
    int? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'legacyId',
        value: value,
      ));
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterFilterCondition> legacyIdLessThan(
    int? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'legacyId',
        value: value,
      ));
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterFilterCondition> legacyIdBetween(
    int? lower,
    int? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'legacyId',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterFilterCondition>
      motivoCancelamentoIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'motivoCancelamento',
      ));
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterFilterCondition>
      motivoCancelamentoIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'motivoCancelamento',
      ));
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterFilterCondition>
      motivoCancelamentoEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'motivoCancelamento',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterFilterCondition>
      motivoCancelamentoGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'motivoCancelamento',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterFilterCondition>
      motivoCancelamentoLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'motivoCancelamento',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterFilterCondition>
      motivoCancelamentoBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'motivoCancelamento',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterFilterCondition>
      motivoCancelamentoStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'motivoCancelamento',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterFilterCondition>
      motivoCancelamentoEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'motivoCancelamento',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterFilterCondition>
      motivoCancelamentoContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'motivoCancelamento',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterFilterCondition>
      motivoCancelamentoMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'motivoCancelamento',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterFilterCondition>
      motivoCancelamentoIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'motivoCancelamento',
        value: '',
      ));
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterFilterCondition>
      motivoCancelamentoIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'motivoCancelamento',
        value: '',
      ));
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterFilterCondition>
      observacoesEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'observacoes',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterFilterCondition>
      observacoesGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'observacoes',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterFilterCondition>
      observacoesLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'observacoes',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterFilterCondition>
      observacoesBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'observacoes',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterFilterCondition>
      observacoesStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'observacoes',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterFilterCondition>
      observacoesEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'observacoes',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterFilterCondition>
      observacoesContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'observacoes',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterFilterCondition>
      observacoesMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'observacoes',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterFilterCondition>
      observacoesIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'observacoes',
        value: '',
      ));
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterFilterCondition>
      observacoesIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'observacoes',
        value: '',
      ));
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterFilterCondition>
      regraVersaoIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'regraVersao',
      ));
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterFilterCondition>
      regraVersaoIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'regraVersao',
      ));
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterFilterCondition>
      regraVersaoEqualTo(int? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'regraVersao',
        value: value,
      ));
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterFilterCondition>
      regraVersaoGreaterThan(
    int? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'regraVersao',
        value: value,
      ));
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterFilterCondition>
      regraVersaoLessThan(
    int? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'regraVersao',
        value: value,
      ));
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterFilterCondition>
      regraVersaoBetween(
    int? lower,
    int? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'regraVersao',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterFilterCondition> rowVersionEqualTo(
      int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'rowVersion',
        value: value,
      ));
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterFilterCondition>
      rowVersionGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'rowVersion',
        value: value,
      ));
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterFilterCondition>
      rowVersionLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'rowVersion',
        value: value,
      ));
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterFilterCondition> rowVersionBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'rowVersion',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterFilterCondition> statusEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'status',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterFilterCondition> statusGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'status',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterFilterCondition> statusLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'status',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterFilterCondition> statusBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'status',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterFilterCondition> statusStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'status',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterFilterCondition> statusEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'status',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterFilterCondition> statusContains(
      String value,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'status',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterFilterCondition> statusMatches(
      String pattern,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'status',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterFilterCondition> statusIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'status',
        value: '',
      ));
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterFilterCondition>
      statusIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'status',
        value: '',
      ));
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterFilterCondition>
      supabaseIdIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'supabaseId',
      ));
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterFilterCondition>
      supabaseIdIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'supabaseId',
      ));
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterFilterCondition> supabaseIdEqualTo(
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

  QueryBuilder<VendaLocal, VendaLocal, QAfterFilterCondition>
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

  QueryBuilder<VendaLocal, VendaLocal, QAfterFilterCondition>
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

  QueryBuilder<VendaLocal, VendaLocal, QAfterFilterCondition> supabaseIdBetween(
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

  QueryBuilder<VendaLocal, VendaLocal, QAfterFilterCondition>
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

  QueryBuilder<VendaLocal, VendaLocal, QAfterFilterCondition>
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

  QueryBuilder<VendaLocal, VendaLocal, QAfterFilterCondition>
      supabaseIdContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'supabaseId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterFilterCondition> supabaseIdMatches(
      String pattern,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'supabaseId',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterFilterCondition>
      supabaseIdIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'supabaseId',
        value: '',
      ));
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterFilterCondition>
      supabaseIdIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'supabaseId',
        value: '',
      ));
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterFilterCondition>
      syncOperationIdIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'syncOperationId',
      ));
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterFilterCondition>
      syncOperationIdIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'syncOperationId',
      ));
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterFilterCondition>
      syncOperationIdEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'syncOperationId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterFilterCondition>
      syncOperationIdGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'syncOperationId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterFilterCondition>
      syncOperationIdLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'syncOperationId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterFilterCondition>
      syncOperationIdBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'syncOperationId',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterFilterCondition>
      syncOperationIdStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'syncOperationId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterFilterCondition>
      syncOperationIdEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'syncOperationId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterFilterCondition>
      syncOperationIdContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'syncOperationId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterFilterCondition>
      syncOperationIdMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'syncOperationId',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterFilterCondition>
      syncOperationIdIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'syncOperationId',
        value: '',
      ));
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterFilterCondition>
      syncOperationIdIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'syncOperationId',
        value: '',
      ));
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterFilterCondition>
      syncPendingEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'syncPending',
        value: value,
      ));
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterFilterCondition>
      syncRevisionEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'syncRevision',
        value: value,
      ));
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterFilterCondition>
      syncRevisionGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'syncRevision',
        value: value,
      ));
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterFilterCondition>
      syncRevisionLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'syncRevision',
        value: value,
      ));
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterFilterCondition>
      syncRevisionBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'syncRevision',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterFilterCondition>
      taxaMeioPagamentoEqualTo(
    double value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'taxaMeioPagamento',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterFilterCondition>
      taxaMeioPagamentoGreaterThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'taxaMeioPagamento',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterFilterCondition>
      taxaMeioPagamentoLessThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'taxaMeioPagamento',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterFilterCondition>
      taxaMeioPagamentoBetween(
    double lower,
    double upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'taxaMeioPagamento',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterFilterCondition>
      tipoPagamentoEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'tipoPagamento',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterFilterCondition>
      tipoPagamentoGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'tipoPagamento',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterFilterCondition>
      tipoPagamentoLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'tipoPagamento',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterFilterCondition>
      tipoPagamentoBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'tipoPagamento',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterFilterCondition>
      tipoPagamentoStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'tipoPagamento',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterFilterCondition>
      tipoPagamentoEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'tipoPagamento',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterFilterCondition>
      tipoPagamentoContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'tipoPagamento',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterFilterCondition>
      tipoPagamentoMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'tipoPagamento',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterFilterCondition>
      tipoPagamentoIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'tipoPagamento',
        value: '',
      ));
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterFilterCondition>
      tipoPagamentoIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'tipoPagamento',
        value: '',
      ));
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterFilterCondition>
      valorBrutoIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'valorBruto',
      ));
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterFilterCondition>
      valorBrutoIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'valorBruto',
      ));
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterFilterCondition> valorBrutoEqualTo(
    double? value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'valorBruto',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterFilterCondition>
      valorBrutoGreaterThan(
    double? value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'valorBruto',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterFilterCondition>
      valorBrutoLessThan(
    double? value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'valorBruto',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterFilterCondition> valorBrutoBetween(
    double? lower,
    double? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'valorBruto',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterFilterCondition>
      valorEntradaEqualTo(
    double value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'valorEntrada',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterFilterCondition>
      valorEntradaGreaterThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'valorEntrada',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterFilterCondition>
      valorEntradaLessThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'valorEntrada',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterFilterCondition>
      valorEntradaBetween(
    double lower,
    double upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'valorEntrada',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterFilterCondition>
      valorLiquidoRepasseIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'valorLiquidoRepasse',
      ));
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterFilterCondition>
      valorLiquidoRepasseIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'valorLiquidoRepasse',
      ));
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterFilterCondition>
      valorLiquidoRepasseEqualTo(
    double? value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'valorLiquidoRepasse',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterFilterCondition>
      valorLiquidoRepasseGreaterThan(
    double? value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'valorLiquidoRepasse',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterFilterCondition>
      valorLiquidoRepasseLessThan(
    double? value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'valorLiquidoRepasse',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterFilterCondition>
      valorLiquidoRepasseBetween(
    double? lower,
    double? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'valorLiquidoRepasse',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterFilterCondition> valorTotalEqualTo(
    double value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'valorTotal',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterFilterCondition>
      valorTotalGreaterThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'valorTotal',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterFilterCondition>
      valorTotalLessThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'valorTotal',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterFilterCondition> valorTotalBetween(
    double lower,
    double upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'valorTotal',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        epsilon: epsilon,
      ));
    });
  }
}

extension VendaLocalQueryObject
    on QueryBuilder<VendaLocal, VendaLocal, QFilterCondition> {}

extension VendaLocalQueryLinks
    on QueryBuilder<VendaLocal, VendaLocal, QFilterCondition> {
  QueryBuilder<VendaLocal, VendaLocal, QAfterFilterCondition> cliente(
      FilterQuery<ClienteLocal> q) {
    return QueryBuilder.apply(this, (query) {
      return query.link(q, r'cliente');
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterFilterCondition> clienteIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.linkLength(r'cliente', 0, true, 0, true);
    });
  }
}

extension VendaLocalQuerySortBy
    on QueryBuilder<VendaLocal, VendaLocal, QSortBy> {
  QueryBuilder<VendaLocal, VendaLocal, QAfterSortBy>
      sortByBootstrapGeneration() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'bootstrapGeneration', Sort.asc);
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterSortBy>
      sortByBootstrapGenerationDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'bootstrapGeneration', Sort.desc);
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterSortBy> sortByCanceladaEm() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'canceladaEm', Sort.asc);
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterSortBy> sortByCanceladaEmDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'canceladaEm', Sort.desc);
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterSortBy> sortByClienteLocalId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'clienteLocalId', Sort.asc);
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterSortBy>
      sortByClienteLocalIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'clienteLocalId', Sort.desc);
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterSortBy>
      sortByDataPrevistaRepasse() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'dataPrevistaRepasse', Sort.asc);
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterSortBy>
      sortByDataPrevistaRepasseDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'dataPrevistaRepasse', Sort.desc);
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterSortBy> sortByDataVenda() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'dataVenda', Sort.asc);
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterSortBy> sortByDataVendaDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'dataVenda', Sort.desc);
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterSortBy> sortByDesconto() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'desconto', Sort.asc);
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterSortBy> sortByDescontoDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'desconto', Sort.desc);
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterSortBy> sortByEditadaEm() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'editadaEm', Sort.asc);
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterSortBy> sortByEditadaEmDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'editadaEm', Sort.desc);
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterSortBy> sortByEmpresaId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'empresaId', Sort.asc);
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterSortBy> sortByEmpresaIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'empresaId', Sort.desc);
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterSortBy> sortByLegacyId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'legacyId', Sort.asc);
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterSortBy> sortByLegacyIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'legacyId', Sort.desc);
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterSortBy>
      sortByMotivoCancelamento() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'motivoCancelamento', Sort.asc);
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterSortBy>
      sortByMotivoCancelamentoDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'motivoCancelamento', Sort.desc);
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterSortBy> sortByObservacoes() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'observacoes', Sort.asc);
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterSortBy> sortByObservacoesDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'observacoes', Sort.desc);
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterSortBy> sortByRegraVersao() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'regraVersao', Sort.asc);
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterSortBy> sortByRegraVersaoDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'regraVersao', Sort.desc);
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterSortBy> sortByRowVersion() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'rowVersion', Sort.asc);
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterSortBy> sortByRowVersionDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'rowVersion', Sort.desc);
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterSortBy> sortByStatus() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'status', Sort.asc);
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterSortBy> sortByStatusDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'status', Sort.desc);
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterSortBy> sortBySupabaseId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'supabaseId', Sort.asc);
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterSortBy> sortBySupabaseIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'supabaseId', Sort.desc);
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterSortBy> sortBySyncOperationId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'syncOperationId', Sort.asc);
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterSortBy>
      sortBySyncOperationIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'syncOperationId', Sort.desc);
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterSortBy> sortBySyncPending() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'syncPending', Sort.asc);
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterSortBy> sortBySyncPendingDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'syncPending', Sort.desc);
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterSortBy> sortBySyncRevision() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'syncRevision', Sort.asc);
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterSortBy> sortBySyncRevisionDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'syncRevision', Sort.desc);
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterSortBy> sortByTaxaMeioPagamento() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'taxaMeioPagamento', Sort.asc);
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterSortBy>
      sortByTaxaMeioPagamentoDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'taxaMeioPagamento', Sort.desc);
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterSortBy> sortByTipoPagamento() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'tipoPagamento', Sort.asc);
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterSortBy> sortByTipoPagamentoDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'tipoPagamento', Sort.desc);
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterSortBy> sortByValorBruto() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'valorBruto', Sort.asc);
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterSortBy> sortByValorBrutoDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'valorBruto', Sort.desc);
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterSortBy> sortByValorEntrada() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'valorEntrada', Sort.asc);
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterSortBy> sortByValorEntradaDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'valorEntrada', Sort.desc);
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterSortBy>
      sortByValorLiquidoRepasse() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'valorLiquidoRepasse', Sort.asc);
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterSortBy>
      sortByValorLiquidoRepasseDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'valorLiquidoRepasse', Sort.desc);
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterSortBy> sortByValorTotal() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'valorTotal', Sort.asc);
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterSortBy> sortByValorTotalDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'valorTotal', Sort.desc);
    });
  }
}

extension VendaLocalQuerySortThenBy
    on QueryBuilder<VendaLocal, VendaLocal, QSortThenBy> {
  QueryBuilder<VendaLocal, VendaLocal, QAfterSortBy>
      thenByBootstrapGeneration() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'bootstrapGeneration', Sort.asc);
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterSortBy>
      thenByBootstrapGenerationDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'bootstrapGeneration', Sort.desc);
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterSortBy> thenByCanceladaEm() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'canceladaEm', Sort.asc);
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterSortBy> thenByCanceladaEmDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'canceladaEm', Sort.desc);
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterSortBy> thenByClienteLocalId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'clienteLocalId', Sort.asc);
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterSortBy>
      thenByClienteLocalIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'clienteLocalId', Sort.desc);
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterSortBy>
      thenByDataPrevistaRepasse() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'dataPrevistaRepasse', Sort.asc);
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterSortBy>
      thenByDataPrevistaRepasseDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'dataPrevistaRepasse', Sort.desc);
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterSortBy> thenByDataVenda() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'dataVenda', Sort.asc);
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterSortBy> thenByDataVendaDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'dataVenda', Sort.desc);
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterSortBy> thenByDesconto() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'desconto', Sort.asc);
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterSortBy> thenByDescontoDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'desconto', Sort.desc);
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterSortBy> thenByEditadaEm() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'editadaEm', Sort.asc);
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterSortBy> thenByEditadaEmDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'editadaEm', Sort.desc);
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterSortBy> thenByEmpresaId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'empresaId', Sort.asc);
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterSortBy> thenByEmpresaIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'empresaId', Sort.desc);
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterSortBy> thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterSortBy> thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterSortBy> thenByLegacyId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'legacyId', Sort.asc);
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterSortBy> thenByLegacyIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'legacyId', Sort.desc);
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterSortBy>
      thenByMotivoCancelamento() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'motivoCancelamento', Sort.asc);
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterSortBy>
      thenByMotivoCancelamentoDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'motivoCancelamento', Sort.desc);
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterSortBy> thenByObservacoes() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'observacoes', Sort.asc);
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterSortBy> thenByObservacoesDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'observacoes', Sort.desc);
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterSortBy> thenByRegraVersao() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'regraVersao', Sort.asc);
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterSortBy> thenByRegraVersaoDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'regraVersao', Sort.desc);
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterSortBy> thenByRowVersion() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'rowVersion', Sort.asc);
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterSortBy> thenByRowVersionDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'rowVersion', Sort.desc);
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterSortBy> thenByStatus() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'status', Sort.asc);
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterSortBy> thenByStatusDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'status', Sort.desc);
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterSortBy> thenBySupabaseId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'supabaseId', Sort.asc);
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterSortBy> thenBySupabaseIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'supabaseId', Sort.desc);
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterSortBy> thenBySyncOperationId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'syncOperationId', Sort.asc);
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterSortBy>
      thenBySyncOperationIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'syncOperationId', Sort.desc);
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterSortBy> thenBySyncPending() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'syncPending', Sort.asc);
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterSortBy> thenBySyncPendingDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'syncPending', Sort.desc);
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterSortBy> thenBySyncRevision() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'syncRevision', Sort.asc);
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterSortBy> thenBySyncRevisionDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'syncRevision', Sort.desc);
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterSortBy> thenByTaxaMeioPagamento() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'taxaMeioPagamento', Sort.asc);
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterSortBy>
      thenByTaxaMeioPagamentoDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'taxaMeioPagamento', Sort.desc);
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterSortBy> thenByTipoPagamento() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'tipoPagamento', Sort.asc);
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterSortBy> thenByTipoPagamentoDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'tipoPagamento', Sort.desc);
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterSortBy> thenByValorBruto() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'valorBruto', Sort.asc);
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterSortBy> thenByValorBrutoDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'valorBruto', Sort.desc);
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterSortBy> thenByValorEntrada() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'valorEntrada', Sort.asc);
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterSortBy> thenByValorEntradaDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'valorEntrada', Sort.desc);
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterSortBy>
      thenByValorLiquidoRepasse() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'valorLiquidoRepasse', Sort.asc);
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterSortBy>
      thenByValorLiquidoRepasseDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'valorLiquidoRepasse', Sort.desc);
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterSortBy> thenByValorTotal() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'valorTotal', Sort.asc);
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QAfterSortBy> thenByValorTotalDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'valorTotal', Sort.desc);
    });
  }
}

extension VendaLocalQueryWhereDistinct
    on QueryBuilder<VendaLocal, VendaLocal, QDistinct> {
  QueryBuilder<VendaLocal, VendaLocal, QDistinct>
      distinctByBootstrapGeneration() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'bootstrapGeneration');
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QDistinct> distinctByCanceladaEm() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'canceladaEm');
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QDistinct> distinctByClienteLocalId(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'clienteLocalId',
          caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QDistinct>
      distinctByDataPrevistaRepasse() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'dataPrevistaRepasse');
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QDistinct> distinctByDataVenda() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'dataVenda');
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QDistinct> distinctByDesconto() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'desconto');
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QDistinct> distinctByEditadaEm() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'editadaEm');
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QDistinct> distinctByEmpresaId(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'empresaId', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QDistinct> distinctByLegacyId() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'legacyId');
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QDistinct> distinctByMotivoCancelamento(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'motivoCancelamento',
          caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QDistinct> distinctByObservacoes(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'observacoes', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QDistinct> distinctByRegraVersao() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'regraVersao');
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QDistinct> distinctByRowVersion() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'rowVersion');
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QDistinct> distinctByStatus(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'status', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QDistinct> distinctBySupabaseId(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'supabaseId', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QDistinct> distinctBySyncOperationId(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'syncOperationId',
          caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QDistinct> distinctBySyncPending() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'syncPending');
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QDistinct> distinctBySyncRevision() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'syncRevision');
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QDistinct>
      distinctByTaxaMeioPagamento() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'taxaMeioPagamento');
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QDistinct> distinctByTipoPagamento(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'tipoPagamento',
          caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QDistinct> distinctByValorBruto() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'valorBruto');
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QDistinct> distinctByValorEntrada() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'valorEntrada');
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QDistinct>
      distinctByValorLiquidoRepasse() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'valorLiquidoRepasse');
    });
  }

  QueryBuilder<VendaLocal, VendaLocal, QDistinct> distinctByValorTotal() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'valorTotal');
    });
  }
}

extension VendaLocalQueryProperty
    on QueryBuilder<VendaLocal, VendaLocal, QQueryProperty> {
  QueryBuilder<VendaLocal, int, QQueryOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'id');
    });
  }

  QueryBuilder<VendaLocal, int, QQueryOperations>
      bootstrapGenerationProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'bootstrapGeneration');
    });
  }

  QueryBuilder<VendaLocal, DateTime?, QQueryOperations> canceladaEmProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'canceladaEm');
    });
  }

  QueryBuilder<VendaLocal, String?, QQueryOperations> clienteLocalIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'clienteLocalId');
    });
  }

  QueryBuilder<VendaLocal, DateTime?, QQueryOperations>
      dataPrevistaRepasseProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'dataPrevistaRepasse');
    });
  }

  QueryBuilder<VendaLocal, DateTime, QQueryOperations> dataVendaProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'dataVenda');
    });
  }

  QueryBuilder<VendaLocal, double, QQueryOperations> descontoProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'desconto');
    });
  }

  QueryBuilder<VendaLocal, DateTime?, QQueryOperations> editadaEmProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'editadaEm');
    });
  }

  QueryBuilder<VendaLocal, String?, QQueryOperations> empresaIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'empresaId');
    });
  }

  QueryBuilder<VendaLocal, int?, QQueryOperations> legacyIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'legacyId');
    });
  }

  QueryBuilder<VendaLocal, String?, QQueryOperations>
      motivoCancelamentoProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'motivoCancelamento');
    });
  }

  QueryBuilder<VendaLocal, String, QQueryOperations> observacoesProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'observacoes');
    });
  }

  QueryBuilder<VendaLocal, int?, QQueryOperations> regraVersaoProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'regraVersao');
    });
  }

  QueryBuilder<VendaLocal, int, QQueryOperations> rowVersionProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'rowVersion');
    });
  }

  QueryBuilder<VendaLocal, String, QQueryOperations> statusProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'status');
    });
  }

  QueryBuilder<VendaLocal, String?, QQueryOperations> supabaseIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'supabaseId');
    });
  }

  QueryBuilder<VendaLocal, String?, QQueryOperations>
      syncOperationIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'syncOperationId');
    });
  }

  QueryBuilder<VendaLocal, bool, QQueryOperations> syncPendingProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'syncPending');
    });
  }

  QueryBuilder<VendaLocal, int, QQueryOperations> syncRevisionProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'syncRevision');
    });
  }

  QueryBuilder<VendaLocal, double, QQueryOperations>
      taxaMeioPagamentoProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'taxaMeioPagamento');
    });
  }

  QueryBuilder<VendaLocal, String, QQueryOperations> tipoPagamentoProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'tipoPagamento');
    });
  }

  QueryBuilder<VendaLocal, double?, QQueryOperations> valorBrutoProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'valorBruto');
    });
  }

  QueryBuilder<VendaLocal, double, QQueryOperations> valorEntradaProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'valorEntrada');
    });
  }

  QueryBuilder<VendaLocal, double?, QQueryOperations>
      valorLiquidoRepasseProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'valorLiquidoRepasse');
    });
  }

  QueryBuilder<VendaLocal, double, QQueryOperations> valorTotalProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'valorTotal');
    });
  }
}
