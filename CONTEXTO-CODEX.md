# Contexto do Codex — Venstoque

Última atualização: 2026-12-18.

Este arquivo preserva o contexto operacional e histórico para sessões futuras. `AGENTS.md` e `MEMORY.md` são as referências operacionais principais.

## Resumo dos Marcos Concluídos (2026-12-18)

1. **Atributos de Mídia, Cor, Anúncios e Paridade Main/Dev (`public.produtos` + Storage + Sync V2)**:
   - Migrations sincronizadas e idênticas entre **Venstoque App / Main** (`xssqoimebokpzfeqsrek`) e **Venstoque Dev** (`lztaijxiywgsgazyhtiq`): `add_fornecedores`, `add_categorias_and_catalog_links`, `add_product_media_and_attributes` (com `WITH CHECK` no `UPDATE` de `storage.objects`, `cor text` e constraint `produtos_fotos_is_array_chk`) e `sync_v2_product_media_fields` (`sync_apply_batch` preservando/gravando `cor`, `imagem_url`, `fotos`, `descricao`, `anunciado_fb`, `anunciado_olx`).
   - Bucket público `produtos-fotos` ativo em Main e Dev com RLS por `empresa_id`.
   - `ProdutoModel`, `ProdutoLocal` (+ `.g.dart`), `StockProvider`, `RegisterProductScreen`, `SyncMutationQueue` e `SyncService` atualizados com cobertura em `test/produto_provider_test.dart`.

2. **Atualização Final da Base Legada (18/12/2026) — `CONFERE` em Dev e Produção**:
   - `lib/data/db.json` atualizado com o export de 18/12/2026 (`b87177eee46a1b272f9ae92333fb5ce8de85163a388261f9ed1186e551d6f968`).
   - Venda órfã `2017` vinculada a `Consumidor Final` em `tool/legacy_migration_core.dart` (com testes em `test/legacy_migration_core_test.dart`).
   - Ensaio no Dev (`lztaijxiywgsgazyhtiq`) e aplicação limpa na produção (`xssqoimebokpzfeqsrek`, empresa `84bc2428-8ab1-4f3c-97ea-4abd681f560e`) validados com `cutover_report.dart` (`CONFERE`, 0 divergências): 509 clientes, 1.867 produtos legados, 2.028 vendas, 2.028 itens e 188 parcelas pendentes.

3. **Painel Web Multi-Empresa (`venstoque-panel`)**:
   - Repositório: `https://github.com/kauaamado/venstoque-panel` (local: `/home/kwamado/Work/Maison-CK/painel`).
   - Next.js 16 + TypeScript + Tailwind CSS v4, com sidebar por escopo (`Visão Geral`, `Catálogo Ativo`, `Mídia & Fotos`, `Anúncios FB/OLX`, `Importar/Exportar & API`, `Histórico Legado` isolando `__migracao_legado_v1__` e `ativo = false`).
   - Camada desacoplada (`ProductRepository` / `StorageAdapter`), compressão automática WebP, import/export CSV & JSON, API REST (`/api/produtos`, `/api/produtos/[id]`) e Kit de Anúncio com marca d'água.

## Resumo dos Marcos Concluídos (2026-10-30)

1. **Migração do Legado Concluída**:
   - `lib/data/db.json` atualizado com 1.828 vendas (`706c96af79da59dc27d2a8945ebc8b423ac9d610a04ad9dad64ccc9758b77c9c`).
   - Respostas de desambiguação integradas em `lib/data/audit/legacy_llm_annotations.json` e `REVISAO_MANUAL.md`.
   - Migration `20260819224334_add_legacy_sales_raw_catalog.sql` aplicada ao remoto e catálogo bruto confirmado (`--catalog-raw`).
   - `tool/migrate_legacy.dart --apply` executado com êxito para a empresa `07039448-04c1-4ecd-94f0-65176475868c`.
   - 100% das 1.828 vendas, 1.685 produtos, 478 clientes e 176 parcelas populados no Supabase sem erros.

2. **Custo Médio Ponderado Móvel de Estoque (CPC 16 / IAS 2)**:
   - `StockService` e `StockProvider` atualizados para aplicar o Custo Médio Ponderado nas entradas de estoque.
   - Teste unitário em `test/produto_provider_test.dart` aprovado.

3. **Encerramento Limpo dos Scripts CLI**:
   - `tool/migrate_legacy.dart` e `tool/audit_legacy_sales.dart` dispostos com `client.dispose()` e `exit()`.
