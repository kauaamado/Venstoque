import 'dart:convert';
import 'dart:io';

import 'legacy_catalog_2026_core.dart';

String _sqlLiteral(String value) {
  return "'${value.replaceAll("'", "''")}'";
}

String _nullableSql(String? value) {
  return value == null ? 'NULL::text' : '${_sqlLiteral(value)}::text';
}

String _csvCell(String value) {
  final escaped = value.replaceAll('"', '""');
  return '"$escaped"';
}

String _buildIdempotentSql({
  required String empresaId,
  required List<CuratedProductCandidate> items,
}) {
  final buffer = StringBuffer()
    ..writeln('BEGIN;')
    ..writeln()
    ..writeln(
        '-- Pré-cadastro curado de produtos vendidos em 2026 (${items.length} itens)')
    ..writeln(
        '-- Idempotente: ignora qualquer produto já ativo com o mesmo nome normalizado.')
    ..writeln()
    ..writeln(
        'WITH candidates (nome, categoria, cor, modelo, descricao, valor_venda) AS (')
    ..writeln('  VALUES');

  for (var i = 0; i < items.length; i++) {
    final item = items[i];
    final price = (item.valorVendaCentavos / 100).toStringAsFixed(2);
    final comma = i == items.length - 1 ? '' : ',';
    buffer.writeln(
      '    (${_sqlLiteral(item.nomeExibicao)}, ${_sqlLiteral(item.categoria)}, ${_nullableSql(item.cor)}, ${_nullableSql(item.modelo)}, ${_nullableSql(item.descricao)}, $price::numeric(14,2))$comma',
    );
  }

  buffer
    ..writeln(')')
    ..writeln('INSERT INTO public.produtos (')
    ..writeln('  empresa_id,')
    ..writeln('  nome,')
    ..writeln('  categoria,')
    ..writeln('  cor,')
    ..writeln('  modelo,')
    ..writeln('  descricao,')
    ..writeln('  preco_custo,')
    ..writeln('  valor_venda,')
    ..writeln('  quantidade_estoque,')
    ..writeln('  ativo')
    ..writeln(')')
    ..writeln('SELECT')
    ..writeln("  '$empresaId'::uuid,")
    ..writeln('  c.nome,')
    ..writeln('  c.categoria,')
    ..writeln('  c.cor,')
    ..writeln('  c.modelo,')
    ..writeln('  c.descricao,')
    ..writeln('  0.00,')
    ..writeln('  c.valor_venda,')
    ..writeln('  0,')
    ..writeln('  true')
    ..writeln('FROM candidates c')
    ..writeln('WHERE NOT EXISTS (')
    ..writeln('  SELECT 1')
    ..writeln('  FROM public.produtos p')
    ..writeln("  WHERE p.empresa_id = '$empresaId'::uuid")
    ..writeln('    AND p.deleted_at IS NULL')
    ..writeln('    AND p.ativo = true')
    ..writeln('    AND lower(trim(p.nome)) = lower(trim(c.nome))')
    ..writeln(');')
    ..writeln()
    ..writeln('COMMIT;');

  return buffer.toString();
}

Future<void> main() async {
  final dbFile = File('lib/data/db.json');
  if (!dbFile.existsSync()) {
    stderr.writeln('Arquivo lib/data/db.json não encontrado.');
    exitCode = 1;
    return;
  }

  final activeFile = File('build/existing_active_products.json');
  final existingNames = <String>{};
  if (activeFile.existsSync()) {
    final decoded =
        jsonDecode(await activeFile.readAsString()) as List<dynamic>;
    for (final name in decoded) {
      existingNames.add(name.toString());
    }
  }

  final dbJson =
      jsonDecode(await dbFile.readAsString()) as Map<String, dynamic>;
  final rawSales = (dbJson['sales'] as List<dynamic>)
      .map((e) => Map<String, dynamic>.from(e as Map))
      .toList();

  final candidates = extractCuratedCatalog2026(
    sales: rawSales,
    existingActiveProductNamesNormalized: existingNames,
  );

  Directory('build').createSync(recursive: true);

  final md = StringBuffer()
    ..writeln('# Catálogo Curado 2026 — Prévia Estruturada (Opção A)')
    ..writeln()
    ..writeln(
        '- **Total de itens extraídos (após cruzamento com os ${existingNames.length} perfumes ativos):** ${candidates.length}')
    ..writeln(
        '- **Como fica no banco:** `nome` (base limpo), `categoria`, `cor`, `modelo`, `atributos` (`jsonb`: `marca`, `capacidade`, `estampa`)')
    ..writeln(
        '- **Como é exibido no App/Painel:** `[nome] [marca] [modelo] [cor] [capacidade] [estampa]`')
    ..writeln();

  final countsByGroup = <CatalogPriorityGroup, int>{};
  final countsByCategory = <String, int>{};
  for (final item in candidates) {
    countsByCategory[item.categoria] =
        (countsByCategory[item.categoria] ?? 0) + 1;
  }

  for (final group in CatalogPriorityGroup.values) {
    final groupItems = candidates.where((c) => c.grupo == group).toList();
    countsByGroup[group] = groupItems.length;
    md
      ..writeln(
          '## ${group.order + 1}. ${group.label} (${groupItems.length} itens)')
      ..writeln()
      ..writeln(
          '| Nome Exibido (Regra) | `nome` (Banco) | Categoria | `cor` | `modelo` | `atributos` | Último Preço | Ocorr. |')
      ..writeln('| :--- | :--- | :--- | :--- | :--- | :--- | ---: | ---: |');
    for (final item in groupItems) {
      final priceStr = item.valorVendaCentavos > 0
          ? 'R\$ ${(item.valorVendaCentavos / 100).toStringAsFixed(2)}'
          : '-';
      final attrsStr =
          item.atributos.isEmpty ? '-' : jsonEncode(item.atributos);
      md.writeln(
        '| **${item.nomeExibicao}** | ${item.nome} | ${item.categoria} | ${item.cor ?? '-'} | ${item.modelo ?? '-'} | `$attrsStr` | $priceStr | ${item.ocorrencias} |',
      );
    }
    md.writeln();
  }
  await File('build/catalogo_2026_revisao.md').writeAsString(md.toString());

  final csv = StringBuffer()
    ..writeln(
        'grupo,nome_exibido,nome_base,categoria,cor,modelo,atributos_json,ultimo_preco,ocorrencias,requer_revisao,motivo_revisao,exemplos_originais');
  for (final item in candidates) {
    final price = (item.valorVendaCentavos / 100).toStringAsFixed(2);
    csv.writeln([
      _csvCell(item.grupo.label),
      _csvCell(item.nomeExibicao),
      _csvCell(item.nome),
      _csvCell(item.categoria),
      _csvCell(item.cor ?? ''),
      _csvCell(item.modelo ?? ''),
      _csvCell(item.atributos.isEmpty ? '{}' : jsonEncode(item.atributos)),
      _csvCell(price),
      item.ocorrencias.toString(),
      item.requerRevisao ? 'SIM' : 'NAO',
      _csvCell(item.motivoRevisao ?? ''),
      _csvCell(item.exemplosOriginais.join(' | ')),
    ].join(','));
  }
  await File('build/catalogo_2026_revisao.csv').writeAsString(csv.toString());

  await File('build/insert_catalogo_2026_dev.sql').writeAsString(
    _buildIdempotentSql(
      empresaId: '07039448-04c1-4ecd-94f0-65176475868c',
      items: candidates,
    ),
  );
  await File('build/insert_catalogo_2026_prod.sql').writeAsString(
    _buildIdempotentSql(
      empresaId: '84bc2428-8ab1-4f3c-97ea-4abd681f560e',
      items: candidates,
    ),
  );

  stdout.writeln('Extraídos ${candidates.length} produtos únicos de 2026:');
  for (final group in CatalogPriorityGroup.values) {
    stdout.writeln('  - ${group.label}: ${countsByGroup[group]}');
  }
  stdout.writeln('Por categoria: $countsByCategory');
}
