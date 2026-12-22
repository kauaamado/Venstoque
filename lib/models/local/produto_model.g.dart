// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'produto_model.dart';

// **************************************************************************
// IsarCollectionGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types

extension GetProdutoLocalCollection on Isar {
  IsarCollection<ProdutoLocal> get produtoLocals => this.collection();
}

const ProdutoLocalSchema = CollectionSchema(
  name: r'ProdutoLocal',
  id: -2867617703037322759,
  properties: {
    r'anunciadoFb': PropertySchema(
      id: 0,
      name: r'anunciadoFb',
      type: IsarType.bool,
    ),
    r'anunciadoFbEm': PropertySchema(
      id: 1,
      name: r'anunciadoFbEm',
      type: IsarType.dateTime,
    ),
    r'anunciadoOlx': PropertySchema(
      id: 2,
      name: r'anunciadoOlx',
      type: IsarType.bool,
    ),
    r'anunciadoOlxEm': PropertySchema(
      id: 3,
      name: r'anunciadoOlxEm',
      type: IsarType.dateTime,
    ),
    r'ativo': PropertySchema(
      id: 4,
      name: r'ativo',
      type: IsarType.bool,
    ),
    r'atributosJson': PropertySchema(
      id: 5,
      name: r'atributosJson',
      type: IsarType.string,
    ),
    r'bootstrapGeneration': PropertySchema(
      id: 6,
      name: r'bootstrapGeneration',
      type: IsarType.long,
    ),
    r'categoria': PropertySchema(
      id: 7,
      name: r'categoria',
      type: IsarType.string,
    ),
    r'codigoBarras': PropertySchema(
      id: 8,
      name: r'codigoBarras',
      type: IsarType.string,
    ),
    r'cor': PropertySchema(
      id: 9,
      name: r'cor',
      type: IsarType.string,
    ),
    r'descricao': PropertySchema(
      id: 10,
      name: r'descricao',
      type: IsarType.string,
    ),
    r'empresaId': PropertySchema(
      id: 11,
      name: r'empresaId',
      type: IsarType.string,
    ),
    r'estoqueEncomendado': PropertySchema(
      id: 12,
      name: r'estoqueEncomendado',
      type: IsarType.long,
    ),
    r'estoqueMinimo': PropertySchema(
      id: 13,
      name: r'estoqueMinimo',
      type: IsarType.long,
    ),
    r'estoqueReservado': PropertySchema(
      id: 14,
      name: r'estoqueReservado',
      type: IsarType.long,
    ),
    r'excluidoEm': PropertySchema(
      id: 15,
      name: r'excluidoEm',
      type: IsarType.dateTime,
    ),
    r'fornecedor': PropertySchema(
      id: 16,
      name: r'fornecedor',
      type: IsarType.string,
    ),
    r'fotos': PropertySchema(
      id: 17,
      name: r'fotos',
      type: IsarType.stringList,
    ),
    r'imagemUrl': PropertySchema(
      id: 18,
      name: r'imagemUrl',
      type: IsarType.string,
    ),
    r'modelo': PropertySchema(
      id: 19,
      name: r'modelo',
      type: IsarType.string,
    ),
    r'nome': PropertySchema(
      id: 20,
      name: r'nome',
      type: IsarType.string,
    ),
    r'pendingDelete': PropertySchema(
      id: 21,
      name: r'pendingDelete',
      type: IsarType.bool,
    ),
    r'precoAvista': PropertySchema(
      id: 22,
      name: r'precoAvista',
      type: IsarType.double,
    ),
    r'precoCusto': PropertySchema(
      id: 23,
      name: r'precoCusto',
      type: IsarType.double,
    ),
    r'precoPromocional': PropertySchema(
      id: 24,
      name: r'precoPromocional',
      type: IsarType.double,
    ),
    r'previsaoEntregaEm': PropertySchema(
      id: 25,
      name: r'previsaoEntregaEm',
      type: IsarType.dateTime,
    ),
    r'produtoPaiId': PropertySchema(
      id: 26,
      name: r'produtoPaiId',
      type: IsarType.string,
    ),
    r'promocaoAte': PropertySchema(
      id: 27,
      name: r'promocaoAte',
      type: IsarType.dateTime,
    ),
    r'quantidadeEstoque': PropertySchema(
      id: 28,
      name: r'quantidadeEstoque',
      type: IsarType.long,
    ),
    r'rowVersion': PropertySchema(
      id: 29,
      name: r'rowVersion',
      type: IsarType.long,
    ),
    r'sku': PropertySchema(
      id: 30,
      name: r'sku',
      type: IsarType.string,
    ),
    r'slug': PropertySchema(
      id: 31,
      name: r'slug',
      type: IsarType.string,
    ),
    r'supabaseId': PropertySchema(
      id: 32,
      name: r'supabaseId',
      type: IsarType.string,
    ),
    r'syncPending': PropertySchema(
      id: 33,
      name: r'syncPending',
      type: IsarType.bool,
    ),
    r'syncRevision': PropertySchema(
      id: 34,
      name: r'syncRevision',
      type: IsarType.long,
    ),
    r'valorVenda': PropertySchema(
      id: 35,
      name: r'valorVenda',
      type: IsarType.double,
    )
  },
  estimateSize: _produtoLocalEstimateSize,
  serialize: _produtoLocalSerialize,
  deserialize: _produtoLocalDeserialize,
  deserializeProp: _produtoLocalDeserializeProp,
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
    r'rowVersion': IndexSchema(
      id: 2605361139837295030,
      name: r'rowVersion',
      unique: false,
      replace: false,
      properties: [
        IndexPropertySchema(
          name: r'rowVersion',
          type: IndexType.value,
          caseSensitive: false,
        )
      ],
    )
  },
  links: {},
  embeddedSchemas: {},
  getId: _produtoLocalGetId,
  getLinks: _produtoLocalGetLinks,
  attach: _produtoLocalAttach,
  version: '3.3.2',
);

int _produtoLocalEstimateSize(
  ProdutoLocal object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  {
    final value = object.atributosJson;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  bytesCount += 3 + object.categoria.length * 3;
  {
    final value = object.codigoBarras;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  {
    final value = object.cor;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  {
    final value = object.descricao;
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
  bytesCount += 3 + object.fornecedor.length * 3;
  bytesCount += 3 + object.fotos.length * 3;
  {
    for (var i = 0; i < object.fotos.length; i++) {
      final value = object.fotos[i];
      bytesCount += value.length * 3;
    }
  }
  {
    final value = object.imagemUrl;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  {
    final value = object.modelo;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  bytesCount += 3 + object.nome.length * 3;
  {
    final value = object.produtoPaiId;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  {
    final value = object.sku;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  {
    final value = object.slug;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  {
    final value = object.supabaseId;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  return bytesCount;
}

void _produtoLocalSerialize(
  ProdutoLocal object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeBool(offsets[0], object.anunciadoFb);
  writer.writeDateTime(offsets[1], object.anunciadoFbEm);
  writer.writeBool(offsets[2], object.anunciadoOlx);
  writer.writeDateTime(offsets[3], object.anunciadoOlxEm);
  writer.writeBool(offsets[4], object.ativo);
  writer.writeString(offsets[5], object.atributosJson);
  writer.writeLong(offsets[6], object.bootstrapGeneration);
  writer.writeString(offsets[7], object.categoria);
  writer.writeString(offsets[8], object.codigoBarras);
  writer.writeString(offsets[9], object.cor);
  writer.writeString(offsets[10], object.descricao);
  writer.writeString(offsets[11], object.empresaId);
  writer.writeLong(offsets[12], object.estoqueEncomendado);
  writer.writeLong(offsets[13], object.estoqueMinimo);
  writer.writeLong(offsets[14], object.estoqueReservado);
  writer.writeDateTime(offsets[15], object.excluidoEm);
  writer.writeString(offsets[16], object.fornecedor);
  writer.writeStringList(offsets[17], object.fotos);
  writer.writeString(offsets[18], object.imagemUrl);
  writer.writeString(offsets[19], object.modelo);
  writer.writeString(offsets[20], object.nome);
  writer.writeBool(offsets[21], object.pendingDelete);
  writer.writeDouble(offsets[22], object.precoAvista);
  writer.writeDouble(offsets[23], object.precoCusto);
  writer.writeDouble(offsets[24], object.precoPromocional);
  writer.writeDateTime(offsets[25], object.previsaoEntregaEm);
  writer.writeString(offsets[26], object.produtoPaiId);
  writer.writeDateTime(offsets[27], object.promocaoAte);
  writer.writeLong(offsets[28], object.quantidadeEstoque);
  writer.writeLong(offsets[29], object.rowVersion);
  writer.writeString(offsets[30], object.sku);
  writer.writeString(offsets[31], object.slug);
  writer.writeString(offsets[32], object.supabaseId);
  writer.writeBool(offsets[33], object.syncPending);
  writer.writeLong(offsets[34], object.syncRevision);
  writer.writeDouble(offsets[35], object.valorVenda);
}

ProdutoLocal _produtoLocalDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = ProdutoLocal();
  object.anunciadoFb = reader.readBool(offsets[0]);
  object.anunciadoFbEm = reader.readDateTimeOrNull(offsets[1]);
  object.anunciadoOlx = reader.readBool(offsets[2]);
  object.anunciadoOlxEm = reader.readDateTimeOrNull(offsets[3]);
  object.ativo = reader.readBool(offsets[4]);
  object.atributosJson = reader.readStringOrNull(offsets[5]);
  object.bootstrapGeneration = reader.readLong(offsets[6]);
  object.categoria = reader.readString(offsets[7]);
  object.codigoBarras = reader.readStringOrNull(offsets[8]);
  object.cor = reader.readStringOrNull(offsets[9]);
  object.descricao = reader.readStringOrNull(offsets[10]);
  object.empresaId = reader.readStringOrNull(offsets[11]);
  object.estoqueEncomendado = reader.readLong(offsets[12]);
  object.estoqueMinimo = reader.readLong(offsets[13]);
  object.estoqueReservado = reader.readLong(offsets[14]);
  object.excluidoEm = reader.readDateTimeOrNull(offsets[15]);
  object.fornecedor = reader.readString(offsets[16]);
  object.fotos = reader.readStringList(offsets[17]) ?? [];
  object.id = id;
  object.imagemUrl = reader.readStringOrNull(offsets[18]);
  object.modelo = reader.readStringOrNull(offsets[19]);
  object.nome = reader.readString(offsets[20]);
  object.pendingDelete = reader.readBool(offsets[21]);
  object.precoAvista = reader.readDoubleOrNull(offsets[22]);
  object.precoCusto = reader.readDouble(offsets[23]);
  object.precoPromocional = reader.readDoubleOrNull(offsets[24]);
  object.previsaoEntregaEm = reader.readDateTimeOrNull(offsets[25]);
  object.produtoPaiId = reader.readStringOrNull(offsets[26]);
  object.promocaoAte = reader.readDateTimeOrNull(offsets[27]);
  object.quantidadeEstoque = reader.readLong(offsets[28]);
  object.rowVersion = reader.readLong(offsets[29]);
  object.sku = reader.readStringOrNull(offsets[30]);
  object.slug = reader.readStringOrNull(offsets[31]);
  object.supabaseId = reader.readStringOrNull(offsets[32]);
  object.syncPending = reader.readBool(offsets[33]);
  object.syncRevision = reader.readLong(offsets[34]);
  object.valorVenda = reader.readDouble(offsets[35]);
  return object;
}

P _produtoLocalDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readBool(offset)) as P;
    case 1:
      return (reader.readDateTimeOrNull(offset)) as P;
    case 2:
      return (reader.readBool(offset)) as P;
    case 3:
      return (reader.readDateTimeOrNull(offset)) as P;
    case 4:
      return (reader.readBool(offset)) as P;
    case 5:
      return (reader.readStringOrNull(offset)) as P;
    case 6:
      return (reader.readLong(offset)) as P;
    case 7:
      return (reader.readString(offset)) as P;
    case 8:
      return (reader.readStringOrNull(offset)) as P;
    case 9:
      return (reader.readStringOrNull(offset)) as P;
    case 10:
      return (reader.readStringOrNull(offset)) as P;
    case 11:
      return (reader.readStringOrNull(offset)) as P;
    case 12:
      return (reader.readLong(offset)) as P;
    case 13:
      return (reader.readLong(offset)) as P;
    case 14:
      return (reader.readLong(offset)) as P;
    case 15:
      return (reader.readDateTimeOrNull(offset)) as P;
    case 16:
      return (reader.readString(offset)) as P;
    case 17:
      return (reader.readStringList(offset) ?? []) as P;
    case 18:
      return (reader.readStringOrNull(offset)) as P;
    case 19:
      return (reader.readStringOrNull(offset)) as P;
    case 20:
      return (reader.readString(offset)) as P;
    case 21:
      return (reader.readBool(offset)) as P;
    case 22:
      return (reader.readDoubleOrNull(offset)) as P;
    case 23:
      return (reader.readDouble(offset)) as P;
    case 24:
      return (reader.readDoubleOrNull(offset)) as P;
    case 25:
      return (reader.readDateTimeOrNull(offset)) as P;
    case 26:
      return (reader.readStringOrNull(offset)) as P;
    case 27:
      return (reader.readDateTimeOrNull(offset)) as P;
    case 28:
      return (reader.readLong(offset)) as P;
    case 29:
      return (reader.readLong(offset)) as P;
    case 30:
      return (reader.readStringOrNull(offset)) as P;
    case 31:
      return (reader.readStringOrNull(offset)) as P;
    case 32:
      return (reader.readStringOrNull(offset)) as P;
    case 33:
      return (reader.readBool(offset)) as P;
    case 34:
      return (reader.readLong(offset)) as P;
    case 35:
      return (reader.readDouble(offset)) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

Id _produtoLocalGetId(ProdutoLocal object) {
  return object.id;
}

List<IsarLinkBase<dynamic>> _produtoLocalGetLinks(ProdutoLocal object) {
  return [];
}

void _produtoLocalAttach(
    IsarCollection<dynamic> col, Id id, ProdutoLocal object) {
  object.id = id;
}

extension ProdutoLocalQueryWhereSort
    on QueryBuilder<ProdutoLocal, ProdutoLocal, QWhere> {
  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterWhere> anyId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterWhere> anyRowVersion() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        const IndexWhereClause.any(indexName: r'rowVersion'),
      );
    });
  }
}

extension ProdutoLocalQueryWhere
    on QueryBuilder<ProdutoLocal, ProdutoLocal, QWhereClause> {
  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterWhereClause> idEqualTo(Id id) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(
        lower: id,
        upper: id,
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterWhereClause> idNotEqualTo(
      Id id) {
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

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterWhereClause> idGreaterThan(
      Id id,
      {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: id, includeLower: include),
      );
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterWhereClause> idLessThan(Id id,
      {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: id, includeUpper: include),
      );
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterWhereClause> idBetween(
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

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterWhereClause>
      supabaseIdIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(
        indexName: r'supabaseId',
        value: [null],
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterWhereClause>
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

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterWhereClause> supabaseIdEqualTo(
      String? supabaseId) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(
        indexName: r'supabaseId',
        value: [supabaseId],
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterWhereClause>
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

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterWhereClause>
      empresaIdIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(
        indexName: r'empresaId',
        value: [null],
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterWhereClause>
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

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterWhereClause> empresaIdEqualTo(
      String? empresaId) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(
        indexName: r'empresaId',
        value: [empresaId],
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterWhereClause>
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

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterWhereClause> rowVersionEqualTo(
      int rowVersion) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(
        indexName: r'rowVersion',
        value: [rowVersion],
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterWhereClause>
      rowVersionNotEqualTo(int rowVersion) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'rowVersion',
              lower: [],
              upper: [rowVersion],
              includeUpper: false,
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'rowVersion',
              lower: [rowVersion],
              includeLower: false,
              upper: [],
            ));
      } else {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'rowVersion',
              lower: [rowVersion],
              includeLower: false,
              upper: [],
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'rowVersion',
              lower: [],
              upper: [rowVersion],
              includeUpper: false,
            ));
      }
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterWhereClause>
      rowVersionGreaterThan(
    int rowVersion, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.between(
        indexName: r'rowVersion',
        lower: [rowVersion],
        includeLower: include,
        upper: [],
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterWhereClause>
      rowVersionLessThan(
    int rowVersion, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.between(
        indexName: r'rowVersion',
        lower: [],
        upper: [rowVersion],
        includeUpper: include,
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterWhereClause> rowVersionBetween(
    int lowerRowVersion,
    int upperRowVersion, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.between(
        indexName: r'rowVersion',
        lower: [lowerRowVersion],
        includeLower: includeLower,
        upper: [upperRowVersion],
        includeUpper: includeUpper,
      ));
    });
  }
}

extension ProdutoLocalQueryFilter
    on QueryBuilder<ProdutoLocal, ProdutoLocal, QFilterCondition> {
  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      anunciadoFbEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'anunciadoFb',
        value: value,
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      anunciadoFbEmIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'anunciadoFbEm',
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      anunciadoFbEmIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'anunciadoFbEm',
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      anunciadoFbEmEqualTo(DateTime? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'anunciadoFbEm',
        value: value,
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      anunciadoFbEmGreaterThan(
    DateTime? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'anunciadoFbEm',
        value: value,
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      anunciadoFbEmLessThan(
    DateTime? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'anunciadoFbEm',
        value: value,
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      anunciadoFbEmBetween(
    DateTime? lower,
    DateTime? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'anunciadoFbEm',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      anunciadoOlxEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'anunciadoOlx',
        value: value,
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      anunciadoOlxEmIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'anunciadoOlxEm',
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      anunciadoOlxEmIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'anunciadoOlxEm',
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      anunciadoOlxEmEqualTo(DateTime? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'anunciadoOlxEm',
        value: value,
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      anunciadoOlxEmGreaterThan(
    DateTime? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'anunciadoOlxEm',
        value: value,
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      anunciadoOlxEmLessThan(
    DateTime? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'anunciadoOlxEm',
        value: value,
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      anunciadoOlxEmBetween(
    DateTime? lower,
    DateTime? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'anunciadoOlxEm',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition> ativoEqualTo(
      bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'ativo',
        value: value,
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      atributosJsonIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'atributosJson',
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      atributosJsonIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'atributosJson',
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      atributosJsonEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'atributosJson',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      atributosJsonGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'atributosJson',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      atributosJsonLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'atributosJson',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      atributosJsonBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'atributosJson',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      atributosJsonStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'atributosJson',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      atributosJsonEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'atributosJson',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      atributosJsonContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'atributosJson',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      atributosJsonMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'atributosJson',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      atributosJsonIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'atributosJson',
        value: '',
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      atributosJsonIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'atributosJson',
        value: '',
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      bootstrapGenerationEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'bootstrapGeneration',
        value: value,
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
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

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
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

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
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

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      categoriaEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'categoria',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      categoriaGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'categoria',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      categoriaLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'categoria',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      categoriaBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'categoria',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      categoriaStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'categoria',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      categoriaEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'categoria',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      categoriaContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'categoria',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      categoriaMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'categoria',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      categoriaIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'categoria',
        value: '',
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      categoriaIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'categoria',
        value: '',
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      codigoBarrasIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'codigoBarras',
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      codigoBarrasIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'codigoBarras',
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      codigoBarrasEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'codigoBarras',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      codigoBarrasGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'codigoBarras',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      codigoBarrasLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'codigoBarras',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      codigoBarrasBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'codigoBarras',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      codigoBarrasStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'codigoBarras',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      codigoBarrasEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'codigoBarras',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      codigoBarrasContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'codigoBarras',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      codigoBarrasMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'codigoBarras',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      codigoBarrasIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'codigoBarras',
        value: '',
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      codigoBarrasIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'codigoBarras',
        value: '',
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition> corIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'cor',
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      corIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'cor',
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition> corEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'cor',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      corGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'cor',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition> corLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'cor',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition> corBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'cor',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition> corStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'cor',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition> corEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'cor',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition> corContains(
      String value,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'cor',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition> corMatches(
      String pattern,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'cor',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition> corIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'cor',
        value: '',
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      corIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'cor',
        value: '',
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      descricaoIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'descricao',
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      descricaoIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'descricao',
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      descricaoEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'descricao',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      descricaoGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'descricao',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      descricaoLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'descricao',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      descricaoBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'descricao',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      descricaoStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'descricao',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      descricaoEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'descricao',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      descricaoContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'descricao',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      descricaoMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'descricao',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      descricaoIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'descricao',
        value: '',
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      descricaoIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'descricao',
        value: '',
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      empresaIdIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'empresaId',
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      empresaIdIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'empresaId',
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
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

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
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

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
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

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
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

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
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

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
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

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      empresaIdContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'empresaId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      empresaIdMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'empresaId',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      empresaIdIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'empresaId',
        value: '',
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      empresaIdIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'empresaId',
        value: '',
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      estoqueEncomendadoEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'estoqueEncomendado',
        value: value,
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      estoqueEncomendadoGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'estoqueEncomendado',
        value: value,
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      estoqueEncomendadoLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'estoqueEncomendado',
        value: value,
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      estoqueEncomendadoBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'estoqueEncomendado',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      estoqueMinimoEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'estoqueMinimo',
        value: value,
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      estoqueMinimoGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'estoqueMinimo',
        value: value,
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      estoqueMinimoLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'estoqueMinimo',
        value: value,
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      estoqueMinimoBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'estoqueMinimo',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      estoqueReservadoEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'estoqueReservado',
        value: value,
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      estoqueReservadoGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'estoqueReservado',
        value: value,
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      estoqueReservadoLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'estoqueReservado',
        value: value,
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      estoqueReservadoBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'estoqueReservado',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      excluidoEmIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'excluidoEm',
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      excluidoEmIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'excluidoEm',
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      excluidoEmEqualTo(DateTime? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'excluidoEm',
        value: value,
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      excluidoEmGreaterThan(
    DateTime? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'excluidoEm',
        value: value,
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      excluidoEmLessThan(
    DateTime? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'excluidoEm',
        value: value,
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      excluidoEmBetween(
    DateTime? lower,
    DateTime? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'excluidoEm',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      fornecedorEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'fornecedor',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      fornecedorGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'fornecedor',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      fornecedorLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'fornecedor',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      fornecedorBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'fornecedor',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      fornecedorStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'fornecedor',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      fornecedorEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'fornecedor',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      fornecedorContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'fornecedor',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      fornecedorMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'fornecedor',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      fornecedorIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'fornecedor',
        value: '',
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      fornecedorIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'fornecedor',
        value: '',
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      fotosElementEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'fotos',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      fotosElementGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'fotos',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      fotosElementLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'fotos',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      fotosElementBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'fotos',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      fotosElementStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'fotos',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      fotosElementEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'fotos',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      fotosElementContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'fotos',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      fotosElementMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'fotos',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      fotosElementIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'fotos',
        value: '',
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      fotosElementIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'fotos',
        value: '',
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      fotosLengthEqualTo(int length) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'fotos',
        length,
        true,
        length,
        true,
      );
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      fotosIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'fotos',
        0,
        true,
        0,
        true,
      );
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      fotosIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'fotos',
        0,
        false,
        999999,
        true,
      );
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      fotosLengthLessThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'fotos',
        0,
        true,
        length,
        include,
      );
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      fotosLengthGreaterThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'fotos',
        length,
        include,
        999999,
        true,
      );
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      fotosLengthBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'fotos',
        lower,
        includeLower,
        upper,
        includeUpper,
      );
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition> idEqualTo(
      Id value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition> idGreaterThan(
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

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition> idLessThan(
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

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition> idBetween(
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

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      imagemUrlIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'imagemUrl',
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      imagemUrlIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'imagemUrl',
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      imagemUrlEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'imagemUrl',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      imagemUrlGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'imagemUrl',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      imagemUrlLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'imagemUrl',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      imagemUrlBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'imagemUrl',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      imagemUrlStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'imagemUrl',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      imagemUrlEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'imagemUrl',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      imagemUrlContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'imagemUrl',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      imagemUrlMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'imagemUrl',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      imagemUrlIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'imagemUrl',
        value: '',
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      imagemUrlIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'imagemUrl',
        value: '',
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      modeloIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'modelo',
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      modeloIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'modelo',
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition> modeloEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'modelo',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      modeloGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'modelo',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      modeloLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'modelo',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition> modeloBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'modelo',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      modeloStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'modelo',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      modeloEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'modelo',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      modeloContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'modelo',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition> modeloMatches(
      String pattern,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'modelo',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      modeloIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'modelo',
        value: '',
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      modeloIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'modelo',
        value: '',
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition> nomeEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'nome',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      nomeGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'nome',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition> nomeLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'nome',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition> nomeBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'nome',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      nomeStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'nome',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition> nomeEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'nome',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition> nomeContains(
      String value,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'nome',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition> nomeMatches(
      String pattern,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'nome',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      nomeIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'nome',
        value: '',
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      nomeIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'nome',
        value: '',
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      pendingDeleteEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'pendingDelete',
        value: value,
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      precoAvistaIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'precoAvista',
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      precoAvistaIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'precoAvista',
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      precoAvistaEqualTo(
    double? value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'precoAvista',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      precoAvistaGreaterThan(
    double? value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'precoAvista',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      precoAvistaLessThan(
    double? value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'precoAvista',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      precoAvistaBetween(
    double? lower,
    double? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'precoAvista',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      precoCustoEqualTo(
    double value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'precoCusto',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      precoCustoGreaterThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'precoCusto',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      precoCustoLessThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'precoCusto',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      precoCustoBetween(
    double lower,
    double upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'precoCusto',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      precoPromocionalIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'precoPromocional',
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      precoPromocionalIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'precoPromocional',
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      precoPromocionalEqualTo(
    double? value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'precoPromocional',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      precoPromocionalGreaterThan(
    double? value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'precoPromocional',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      precoPromocionalLessThan(
    double? value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'precoPromocional',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      precoPromocionalBetween(
    double? lower,
    double? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'precoPromocional',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      previsaoEntregaEmIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'previsaoEntregaEm',
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      previsaoEntregaEmIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'previsaoEntregaEm',
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      previsaoEntregaEmEqualTo(DateTime? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'previsaoEntregaEm',
        value: value,
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      previsaoEntregaEmGreaterThan(
    DateTime? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'previsaoEntregaEm',
        value: value,
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      previsaoEntregaEmLessThan(
    DateTime? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'previsaoEntregaEm',
        value: value,
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      previsaoEntregaEmBetween(
    DateTime? lower,
    DateTime? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'previsaoEntregaEm',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      produtoPaiIdIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'produtoPaiId',
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      produtoPaiIdIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'produtoPaiId',
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      produtoPaiIdEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'produtoPaiId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      produtoPaiIdGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'produtoPaiId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      produtoPaiIdLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'produtoPaiId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      produtoPaiIdBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'produtoPaiId',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      produtoPaiIdStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'produtoPaiId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      produtoPaiIdEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'produtoPaiId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      produtoPaiIdContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'produtoPaiId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      produtoPaiIdMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'produtoPaiId',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      produtoPaiIdIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'produtoPaiId',
        value: '',
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      produtoPaiIdIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'produtoPaiId',
        value: '',
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      promocaoAteIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'promocaoAte',
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      promocaoAteIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'promocaoAte',
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      promocaoAteEqualTo(DateTime? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'promocaoAte',
        value: value,
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      promocaoAteGreaterThan(
    DateTime? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'promocaoAte',
        value: value,
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      promocaoAteLessThan(
    DateTime? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'promocaoAte',
        value: value,
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      promocaoAteBetween(
    DateTime? lower,
    DateTime? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'promocaoAte',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      quantidadeEstoqueEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'quantidadeEstoque',
        value: value,
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      quantidadeEstoqueGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'quantidadeEstoque',
        value: value,
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      quantidadeEstoqueLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'quantidadeEstoque',
        value: value,
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      quantidadeEstoqueBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'quantidadeEstoque',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      rowVersionEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'rowVersion',
        value: value,
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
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

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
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

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      rowVersionBetween(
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

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition> skuIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'sku',
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      skuIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'sku',
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition> skuEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'sku',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      skuGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'sku',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition> skuLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'sku',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition> skuBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'sku',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition> skuStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'sku',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition> skuEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'sku',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition> skuContains(
      String value,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'sku',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition> skuMatches(
      String pattern,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'sku',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition> skuIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'sku',
        value: '',
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      skuIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'sku',
        value: '',
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition> slugIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'slug',
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      slugIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'slug',
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition> slugEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'slug',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      slugGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'slug',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition> slugLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'slug',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition> slugBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'slug',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      slugStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'slug',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition> slugEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'slug',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition> slugContains(
      String value,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'slug',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition> slugMatches(
      String pattern,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'slug',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      slugIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'slug',
        value: '',
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      slugIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'slug',
        value: '',
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      supabaseIdIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'supabaseId',
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      supabaseIdIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'supabaseId',
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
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

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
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

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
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

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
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

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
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

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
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

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      supabaseIdContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'supabaseId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      supabaseIdMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'supabaseId',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      supabaseIdIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'supabaseId',
        value: '',
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      supabaseIdIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'supabaseId',
        value: '',
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      syncPendingEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'syncPending',
        value: value,
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      syncRevisionEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'syncRevision',
        value: value,
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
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

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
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

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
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

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      valorVendaEqualTo(
    double value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'valorVenda',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      valorVendaGreaterThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'valorVenda',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      valorVendaLessThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'valorVenda',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterFilterCondition>
      valorVendaBetween(
    double lower,
    double upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'valorVenda',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        epsilon: epsilon,
      ));
    });
  }
}

extension ProdutoLocalQueryObject
    on QueryBuilder<ProdutoLocal, ProdutoLocal, QFilterCondition> {}

extension ProdutoLocalQueryLinks
    on QueryBuilder<ProdutoLocal, ProdutoLocal, QFilterCondition> {}

extension ProdutoLocalQuerySortBy
    on QueryBuilder<ProdutoLocal, ProdutoLocal, QSortBy> {
  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterSortBy> sortByAnunciadoFb() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'anunciadoFb', Sort.asc);
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterSortBy>
      sortByAnunciadoFbDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'anunciadoFb', Sort.desc);
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterSortBy> sortByAnunciadoFbEm() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'anunciadoFbEm', Sort.asc);
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterSortBy>
      sortByAnunciadoFbEmDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'anunciadoFbEm', Sort.desc);
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterSortBy> sortByAnunciadoOlx() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'anunciadoOlx', Sort.asc);
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterSortBy>
      sortByAnunciadoOlxDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'anunciadoOlx', Sort.desc);
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterSortBy>
      sortByAnunciadoOlxEm() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'anunciadoOlxEm', Sort.asc);
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterSortBy>
      sortByAnunciadoOlxEmDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'anunciadoOlxEm', Sort.desc);
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterSortBy> sortByAtivo() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'ativo', Sort.asc);
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterSortBy> sortByAtivoDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'ativo', Sort.desc);
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterSortBy> sortByAtributosJson() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'atributosJson', Sort.asc);
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterSortBy>
      sortByAtributosJsonDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'atributosJson', Sort.desc);
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterSortBy>
      sortByBootstrapGeneration() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'bootstrapGeneration', Sort.asc);
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterSortBy>
      sortByBootstrapGenerationDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'bootstrapGeneration', Sort.desc);
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterSortBy> sortByCategoria() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'categoria', Sort.asc);
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterSortBy> sortByCategoriaDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'categoria', Sort.desc);
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterSortBy> sortByCodigoBarras() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'codigoBarras', Sort.asc);
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterSortBy>
      sortByCodigoBarrasDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'codigoBarras', Sort.desc);
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterSortBy> sortByCor() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'cor', Sort.asc);
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterSortBy> sortByCorDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'cor', Sort.desc);
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterSortBy> sortByDescricao() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'descricao', Sort.asc);
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterSortBy> sortByDescricaoDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'descricao', Sort.desc);
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterSortBy> sortByEmpresaId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'empresaId', Sort.asc);
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterSortBy> sortByEmpresaIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'empresaId', Sort.desc);
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterSortBy>
      sortByEstoqueEncomendado() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'estoqueEncomendado', Sort.asc);
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterSortBy>
      sortByEstoqueEncomendadoDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'estoqueEncomendado', Sort.desc);
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterSortBy> sortByEstoqueMinimo() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'estoqueMinimo', Sort.asc);
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterSortBy>
      sortByEstoqueMinimoDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'estoqueMinimo', Sort.desc);
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterSortBy>
      sortByEstoqueReservado() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'estoqueReservado', Sort.asc);
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterSortBy>
      sortByEstoqueReservadoDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'estoqueReservado', Sort.desc);
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterSortBy> sortByExcluidoEm() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'excluidoEm', Sort.asc);
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterSortBy>
      sortByExcluidoEmDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'excluidoEm', Sort.desc);
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterSortBy> sortByFornecedor() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'fornecedor', Sort.asc);
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterSortBy>
      sortByFornecedorDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'fornecedor', Sort.desc);
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterSortBy> sortByImagemUrl() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'imagemUrl', Sort.asc);
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterSortBy> sortByImagemUrlDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'imagemUrl', Sort.desc);
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterSortBy> sortByModelo() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'modelo', Sort.asc);
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterSortBy> sortByModeloDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'modelo', Sort.desc);
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterSortBy> sortByNome() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'nome', Sort.asc);
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterSortBy> sortByNomeDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'nome', Sort.desc);
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterSortBy> sortByPendingDelete() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'pendingDelete', Sort.asc);
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterSortBy>
      sortByPendingDeleteDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'pendingDelete', Sort.desc);
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterSortBy> sortByPrecoAvista() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'precoAvista', Sort.asc);
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterSortBy>
      sortByPrecoAvistaDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'precoAvista', Sort.desc);
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterSortBy> sortByPrecoCusto() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'precoCusto', Sort.asc);
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterSortBy>
      sortByPrecoCustoDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'precoCusto', Sort.desc);
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterSortBy>
      sortByPrecoPromocional() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'precoPromocional', Sort.asc);
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterSortBy>
      sortByPrecoPromocionalDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'precoPromocional', Sort.desc);
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterSortBy>
      sortByPrevisaoEntregaEm() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'previsaoEntregaEm', Sort.asc);
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterSortBy>
      sortByPrevisaoEntregaEmDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'previsaoEntregaEm', Sort.desc);
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterSortBy> sortByProdutoPaiId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'produtoPaiId', Sort.asc);
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterSortBy>
      sortByProdutoPaiIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'produtoPaiId', Sort.desc);
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterSortBy> sortByPromocaoAte() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'promocaoAte', Sort.asc);
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterSortBy>
      sortByPromocaoAteDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'promocaoAte', Sort.desc);
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterSortBy>
      sortByQuantidadeEstoque() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'quantidadeEstoque', Sort.asc);
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterSortBy>
      sortByQuantidadeEstoqueDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'quantidadeEstoque', Sort.desc);
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterSortBy> sortByRowVersion() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'rowVersion', Sort.asc);
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterSortBy>
      sortByRowVersionDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'rowVersion', Sort.desc);
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterSortBy> sortBySku() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'sku', Sort.asc);
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterSortBy> sortBySkuDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'sku', Sort.desc);
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterSortBy> sortBySlug() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'slug', Sort.asc);
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterSortBy> sortBySlugDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'slug', Sort.desc);
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterSortBy> sortBySupabaseId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'supabaseId', Sort.asc);
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterSortBy>
      sortBySupabaseIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'supabaseId', Sort.desc);
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterSortBy> sortBySyncPending() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'syncPending', Sort.asc);
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterSortBy>
      sortBySyncPendingDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'syncPending', Sort.desc);
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterSortBy> sortBySyncRevision() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'syncRevision', Sort.asc);
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterSortBy>
      sortBySyncRevisionDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'syncRevision', Sort.desc);
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterSortBy> sortByValorVenda() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'valorVenda', Sort.asc);
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterSortBy>
      sortByValorVendaDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'valorVenda', Sort.desc);
    });
  }
}

extension ProdutoLocalQuerySortThenBy
    on QueryBuilder<ProdutoLocal, ProdutoLocal, QSortThenBy> {
  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterSortBy> thenByAnunciadoFb() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'anunciadoFb', Sort.asc);
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterSortBy>
      thenByAnunciadoFbDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'anunciadoFb', Sort.desc);
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterSortBy> thenByAnunciadoFbEm() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'anunciadoFbEm', Sort.asc);
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterSortBy>
      thenByAnunciadoFbEmDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'anunciadoFbEm', Sort.desc);
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterSortBy> thenByAnunciadoOlx() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'anunciadoOlx', Sort.asc);
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterSortBy>
      thenByAnunciadoOlxDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'anunciadoOlx', Sort.desc);
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterSortBy>
      thenByAnunciadoOlxEm() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'anunciadoOlxEm', Sort.asc);
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterSortBy>
      thenByAnunciadoOlxEmDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'anunciadoOlxEm', Sort.desc);
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterSortBy> thenByAtivo() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'ativo', Sort.asc);
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterSortBy> thenByAtivoDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'ativo', Sort.desc);
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterSortBy> thenByAtributosJson() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'atributosJson', Sort.asc);
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterSortBy>
      thenByAtributosJsonDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'atributosJson', Sort.desc);
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterSortBy>
      thenByBootstrapGeneration() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'bootstrapGeneration', Sort.asc);
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterSortBy>
      thenByBootstrapGenerationDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'bootstrapGeneration', Sort.desc);
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterSortBy> thenByCategoria() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'categoria', Sort.asc);
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterSortBy> thenByCategoriaDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'categoria', Sort.desc);
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterSortBy> thenByCodigoBarras() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'codigoBarras', Sort.asc);
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterSortBy>
      thenByCodigoBarrasDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'codigoBarras', Sort.desc);
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterSortBy> thenByCor() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'cor', Sort.asc);
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterSortBy> thenByCorDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'cor', Sort.desc);
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterSortBy> thenByDescricao() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'descricao', Sort.asc);
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterSortBy> thenByDescricaoDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'descricao', Sort.desc);
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterSortBy> thenByEmpresaId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'empresaId', Sort.asc);
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterSortBy> thenByEmpresaIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'empresaId', Sort.desc);
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterSortBy>
      thenByEstoqueEncomendado() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'estoqueEncomendado', Sort.asc);
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterSortBy>
      thenByEstoqueEncomendadoDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'estoqueEncomendado', Sort.desc);
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterSortBy> thenByEstoqueMinimo() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'estoqueMinimo', Sort.asc);
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterSortBy>
      thenByEstoqueMinimoDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'estoqueMinimo', Sort.desc);
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterSortBy>
      thenByEstoqueReservado() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'estoqueReservado', Sort.asc);
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterSortBy>
      thenByEstoqueReservadoDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'estoqueReservado', Sort.desc);
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterSortBy> thenByExcluidoEm() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'excluidoEm', Sort.asc);
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterSortBy>
      thenByExcluidoEmDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'excluidoEm', Sort.desc);
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterSortBy> thenByFornecedor() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'fornecedor', Sort.asc);
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterSortBy>
      thenByFornecedorDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'fornecedor', Sort.desc);
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterSortBy> thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterSortBy> thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterSortBy> thenByImagemUrl() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'imagemUrl', Sort.asc);
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterSortBy> thenByImagemUrlDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'imagemUrl', Sort.desc);
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterSortBy> thenByModelo() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'modelo', Sort.asc);
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterSortBy> thenByModeloDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'modelo', Sort.desc);
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterSortBy> thenByNome() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'nome', Sort.asc);
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterSortBy> thenByNomeDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'nome', Sort.desc);
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterSortBy> thenByPendingDelete() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'pendingDelete', Sort.asc);
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterSortBy>
      thenByPendingDeleteDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'pendingDelete', Sort.desc);
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterSortBy> thenByPrecoAvista() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'precoAvista', Sort.asc);
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterSortBy>
      thenByPrecoAvistaDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'precoAvista', Sort.desc);
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterSortBy> thenByPrecoCusto() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'precoCusto', Sort.asc);
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterSortBy>
      thenByPrecoCustoDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'precoCusto', Sort.desc);
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterSortBy>
      thenByPrecoPromocional() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'precoPromocional', Sort.asc);
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterSortBy>
      thenByPrecoPromocionalDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'precoPromocional', Sort.desc);
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterSortBy>
      thenByPrevisaoEntregaEm() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'previsaoEntregaEm', Sort.asc);
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterSortBy>
      thenByPrevisaoEntregaEmDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'previsaoEntregaEm', Sort.desc);
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterSortBy> thenByProdutoPaiId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'produtoPaiId', Sort.asc);
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterSortBy>
      thenByProdutoPaiIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'produtoPaiId', Sort.desc);
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterSortBy> thenByPromocaoAte() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'promocaoAte', Sort.asc);
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterSortBy>
      thenByPromocaoAteDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'promocaoAte', Sort.desc);
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterSortBy>
      thenByQuantidadeEstoque() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'quantidadeEstoque', Sort.asc);
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterSortBy>
      thenByQuantidadeEstoqueDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'quantidadeEstoque', Sort.desc);
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterSortBy> thenByRowVersion() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'rowVersion', Sort.asc);
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterSortBy>
      thenByRowVersionDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'rowVersion', Sort.desc);
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterSortBy> thenBySku() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'sku', Sort.asc);
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterSortBy> thenBySkuDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'sku', Sort.desc);
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterSortBy> thenBySlug() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'slug', Sort.asc);
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterSortBy> thenBySlugDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'slug', Sort.desc);
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterSortBy> thenBySupabaseId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'supabaseId', Sort.asc);
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterSortBy>
      thenBySupabaseIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'supabaseId', Sort.desc);
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterSortBy> thenBySyncPending() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'syncPending', Sort.asc);
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterSortBy>
      thenBySyncPendingDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'syncPending', Sort.desc);
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterSortBy> thenBySyncRevision() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'syncRevision', Sort.asc);
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterSortBy>
      thenBySyncRevisionDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'syncRevision', Sort.desc);
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterSortBy> thenByValorVenda() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'valorVenda', Sort.asc);
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QAfterSortBy>
      thenByValorVendaDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'valorVenda', Sort.desc);
    });
  }
}

extension ProdutoLocalQueryWhereDistinct
    on QueryBuilder<ProdutoLocal, ProdutoLocal, QDistinct> {
  QueryBuilder<ProdutoLocal, ProdutoLocal, QDistinct> distinctByAnunciadoFb() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'anunciadoFb');
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QDistinct>
      distinctByAnunciadoFbEm() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'anunciadoFbEm');
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QDistinct> distinctByAnunciadoOlx() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'anunciadoOlx');
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QDistinct>
      distinctByAnunciadoOlxEm() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'anunciadoOlxEm');
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QDistinct> distinctByAtivo() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'ativo');
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QDistinct> distinctByAtributosJson(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'atributosJson',
          caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QDistinct>
      distinctByBootstrapGeneration() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'bootstrapGeneration');
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QDistinct> distinctByCategoria(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'categoria', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QDistinct> distinctByCodigoBarras(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'codigoBarras', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QDistinct> distinctByCor(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'cor', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QDistinct> distinctByDescricao(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'descricao', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QDistinct> distinctByEmpresaId(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'empresaId', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QDistinct>
      distinctByEstoqueEncomendado() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'estoqueEncomendado');
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QDistinct>
      distinctByEstoqueMinimo() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'estoqueMinimo');
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QDistinct>
      distinctByEstoqueReservado() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'estoqueReservado');
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QDistinct> distinctByExcluidoEm() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'excluidoEm');
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QDistinct> distinctByFornecedor(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'fornecedor', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QDistinct> distinctByFotos() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'fotos');
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QDistinct> distinctByImagemUrl(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'imagemUrl', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QDistinct> distinctByModelo(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'modelo', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QDistinct> distinctByNome(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'nome', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QDistinct>
      distinctByPendingDelete() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'pendingDelete');
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QDistinct> distinctByPrecoAvista() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'precoAvista');
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QDistinct> distinctByPrecoCusto() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'precoCusto');
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QDistinct>
      distinctByPrecoPromocional() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'precoPromocional');
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QDistinct>
      distinctByPrevisaoEntregaEm() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'previsaoEntregaEm');
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QDistinct> distinctByProdutoPaiId(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'produtoPaiId', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QDistinct> distinctByPromocaoAte() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'promocaoAte');
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QDistinct>
      distinctByQuantidadeEstoque() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'quantidadeEstoque');
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QDistinct> distinctByRowVersion() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'rowVersion');
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QDistinct> distinctBySku(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'sku', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QDistinct> distinctBySlug(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'slug', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QDistinct> distinctBySupabaseId(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'supabaseId', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QDistinct> distinctBySyncPending() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'syncPending');
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QDistinct> distinctBySyncRevision() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'syncRevision');
    });
  }

  QueryBuilder<ProdutoLocal, ProdutoLocal, QDistinct> distinctByValorVenda() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'valorVenda');
    });
  }
}

extension ProdutoLocalQueryProperty
    on QueryBuilder<ProdutoLocal, ProdutoLocal, QQueryProperty> {
  QueryBuilder<ProdutoLocal, int, QQueryOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'id');
    });
  }

  QueryBuilder<ProdutoLocal, bool, QQueryOperations> anunciadoFbProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'anunciadoFb');
    });
  }

  QueryBuilder<ProdutoLocal, DateTime?, QQueryOperations>
      anunciadoFbEmProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'anunciadoFbEm');
    });
  }

  QueryBuilder<ProdutoLocal, bool, QQueryOperations> anunciadoOlxProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'anunciadoOlx');
    });
  }

  QueryBuilder<ProdutoLocal, DateTime?, QQueryOperations>
      anunciadoOlxEmProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'anunciadoOlxEm');
    });
  }

  QueryBuilder<ProdutoLocal, bool, QQueryOperations> ativoProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'ativo');
    });
  }

  QueryBuilder<ProdutoLocal, String?, QQueryOperations>
      atributosJsonProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'atributosJson');
    });
  }

  QueryBuilder<ProdutoLocal, int, QQueryOperations>
      bootstrapGenerationProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'bootstrapGeneration');
    });
  }

  QueryBuilder<ProdutoLocal, String, QQueryOperations> categoriaProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'categoria');
    });
  }

  QueryBuilder<ProdutoLocal, String?, QQueryOperations> codigoBarrasProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'codigoBarras');
    });
  }

  QueryBuilder<ProdutoLocal, String?, QQueryOperations> corProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'cor');
    });
  }

  QueryBuilder<ProdutoLocal, String?, QQueryOperations> descricaoProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'descricao');
    });
  }

  QueryBuilder<ProdutoLocal, String?, QQueryOperations> empresaIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'empresaId');
    });
  }

  QueryBuilder<ProdutoLocal, int, QQueryOperations>
      estoqueEncomendadoProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'estoqueEncomendado');
    });
  }

  QueryBuilder<ProdutoLocal, int, QQueryOperations> estoqueMinimoProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'estoqueMinimo');
    });
  }

  QueryBuilder<ProdutoLocal, int, QQueryOperations> estoqueReservadoProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'estoqueReservado');
    });
  }

  QueryBuilder<ProdutoLocal, DateTime?, QQueryOperations> excluidoEmProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'excluidoEm');
    });
  }

  QueryBuilder<ProdutoLocal, String, QQueryOperations> fornecedorProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'fornecedor');
    });
  }

  QueryBuilder<ProdutoLocal, List<String>, QQueryOperations> fotosProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'fotos');
    });
  }

  QueryBuilder<ProdutoLocal, String?, QQueryOperations> imagemUrlProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'imagemUrl');
    });
  }

  QueryBuilder<ProdutoLocal, String?, QQueryOperations> modeloProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'modelo');
    });
  }

  QueryBuilder<ProdutoLocal, String, QQueryOperations> nomeProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'nome');
    });
  }

  QueryBuilder<ProdutoLocal, bool, QQueryOperations> pendingDeleteProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'pendingDelete');
    });
  }

  QueryBuilder<ProdutoLocal, double?, QQueryOperations> precoAvistaProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'precoAvista');
    });
  }

  QueryBuilder<ProdutoLocal, double, QQueryOperations> precoCustoProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'precoCusto');
    });
  }

  QueryBuilder<ProdutoLocal, double?, QQueryOperations>
      precoPromocionalProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'precoPromocional');
    });
  }

  QueryBuilder<ProdutoLocal, DateTime?, QQueryOperations>
      previsaoEntregaEmProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'previsaoEntregaEm');
    });
  }

  QueryBuilder<ProdutoLocal, String?, QQueryOperations> produtoPaiIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'produtoPaiId');
    });
  }

  QueryBuilder<ProdutoLocal, DateTime?, QQueryOperations>
      promocaoAteProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'promocaoAte');
    });
  }

  QueryBuilder<ProdutoLocal, int, QQueryOperations>
      quantidadeEstoqueProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'quantidadeEstoque');
    });
  }

  QueryBuilder<ProdutoLocal, int, QQueryOperations> rowVersionProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'rowVersion');
    });
  }

  QueryBuilder<ProdutoLocal, String?, QQueryOperations> skuProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'sku');
    });
  }

  QueryBuilder<ProdutoLocal, String?, QQueryOperations> slugProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'slug');
    });
  }

  QueryBuilder<ProdutoLocal, String?, QQueryOperations> supabaseIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'supabaseId');
    });
  }

  QueryBuilder<ProdutoLocal, bool, QQueryOperations> syncPendingProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'syncPending');
    });
  }

  QueryBuilder<ProdutoLocal, int, QQueryOperations> syncRevisionProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'syncRevision');
    });
  }

  QueryBuilder<ProdutoLocal, double, QQueryOperations> valorVendaProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'valorVenda');
    });
  }
}
