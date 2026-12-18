# Memória do projeto Venstoque

Última atualização: 2026-12-18. Este arquivo é um ponto de retomada para agentes
de IA; os estados de Git, arquivos locais e ambiente remoto abaixo são uma
fotografia desta data e precisam ser conferidos novamente antes de agir.

## Como usar esta memória

- `AGENTS.md` contém as regras de trabalho operacionais do projeto.
- Para comportamento implementado, priorize código em `lib/`, migrations e
  testes. `README.md` descreve a arquitetura offline-first mais recente;
  `context.md` é uma especificação inicial antiga.
- Separe sempre estado commitado, alterações no worktree, planos e estado do
  Supabase remoto. Nunca leia ou exponha valores de `.env`/`.env.migration`, nem
  inclua credenciais ou dados de `db.json` em logs ou relatórios públicos.
- O usuário retomou o projeto em 2026-10-27 e concluiu a fase de migração dos
  dados legados e aprimoramento de estoque em 2026-10-30.

## Avanços Recentes (2026-12-18) — Paridade Main/Dev, Sync V2 de Mídia e Corte Final

- **Paridade 100% entre Main (`xssqoimebokpzfeqsrek`) e Dev (`lztaijxiywgsgazyhtiq`)**:
  - Todas as migrations sincronizadas em ambos os projetos: `add_fornecedores`, `add_categorias_and_catalog_links`, `add_product_media_and_attributes` (com `WITH CHECK` no `UPDATE` de `storage.objects`, `cor text` e constraint `produtos_fotos_is_array_chk`) e `sync_v2_product_media_fields` (`public.sync_apply_batch` preservando/gravando `cor`, `imagem_url`, `fotos`, `descricao`, `anunciado_fb`, `anunciado_olx`).
  - Bucket público `produtos-fotos` ativo em Main e Dev (leitura pública; `INSERT`/`UPDATE`/`DELETE` restritos à pasta `empresa_id` via RLS).
- **Modelos e Sync Flutter Atualizados**:
  - `ProdutoModel`, `ProdutoLocal` (+ `.g.dart`), `StockProvider`, `RegisterProductScreen`, `SyncMutationQueue` e `SyncService` preservam e sincronizam `cor`, `imagemUrl`, `fotos`, `descricao`, `anunciadoFb` e `anunciadoOlx`.
  - `flutter analyze` sem issues e suíte de testes passando.
- **Corte Final do Legado Aplicado em Produção (`xssqoimebokpzfeqsrek`)**:
  - Export de 18/12/2026 (`SHA-256: b87177eee46a1b272f9ae92333fb5ce8de85163a388261f9ed1186e551d6f968`) ensaiado no Dev e aplicado na produção (`empresa_id: 84bc2428-8ab1-4f3c-97ea-4abd681f560e`) com `cutover_report.dart` = `CONFERE` (`0` divergências): **509 clientes**, **1.867 produtos legados**, **2.028 vendas**, **2.028 itens** e **188 parcelas pendentes**.
- **Painel Web Multi-Empresa (`venstoque-panel`)**:
  - Repositório: `https://github.com/kauaamado/venstoque-panel` (local: `/home/kwamado/Work/Maison-CK/painel`).
  - Stack: Next.js 16 + TypeScript + Tailwind CSS v4 (com `ProductRepository` e `StorageAdapter` desacoplados para evitar vendor lock-in).
  - Recursos: login com as mesmas credenciais do Venstoque (Supabase Auth + `empresa_id`), tabela densa / grade, upload com compressão automática para WebP, importação/exportação CSV e JSON, API REST (`/api/produtos` e `/api/produtos/[id]`) e Kit de Anúncio (FB Marketplace & OLX) com marca d'água opcional.

## Resumo dos Avanços Recentes (2026-10-30)

### 1. Atualização do Banco Legado e Auditoria
- A exportação mais recente `db(25-10-2026).json` foi definida como `lib/data/db.json` oficial.
- Total verificado de **1.828 vendas** com o hash SHA-256 `706c96af79da59dc27d2a8945ebc8b423ac9d610a04ad9dad64ccc9758b77c9c`.
- As ambiguidades de pagamentos e divergências históricas de clientes foram tratadas com a importação de `REVISAO_PREENCHIDA.md` e a geração das anotações em `lib/data/audit/legacy_llm_annotations.json`.

### 2. Catalogação e Migração do Legado Concluídas
- **Migration Aplicada**: `supabase/migrations/20260819224334_add_legacy_sales_raw_catalog.sql` foi aplicada ao banco remoto do Supabase (criando `app_private.legacy_import_sources` e a RPC `legacy_catalog_source`).
- **Catálogo Bruto Confirmado**: O comando `tool/audit_legacy_sales.dart` com `--catalog-raw` foi executado e confirmado no Supabase.
- **Reconciliação e Migração Relacional**:
  - `tool/legacy_migration_core.dart` foi ajustado para reconciliar vendas já enviadas por `(empresa_id, legacy_id)` e desacoplar checagens estritas de parcelas quitadas.
  - `tool/migrate_legacy.dart` foi atualizado com liberação explícita de conexões (`client.dispose()`).
  - `tool/migrate_legacy.dart --apply` foi executado com sucesso e gerou `build/legacy_migration_report.json`:
    - **Clientes**: 48 novos inseridos (Total 478)
    - **Produtos**: 257 novos inseridos (Total 1.685)
    - **Vendas**: 263 novas inseridas (Total 1.828)
    - **Itens de Venda**: 263 novos inseridos (Total 1.828)
    - **Parcelas**: 147 novas inseridas (Total 176)

### 3. Evolução do Modelo de Domínio (Custo Médio Ponderado Móvel)
- Auditada a modelagem do Venstoque com base em ciências contábeis e finanças corporativas (CPC 16 / IAS 2 / Princípio do Confronto).
- Implementada a valoração de estoque por **Custo Médio Ponderado Móvel** no reposicionamento de estoque em `StockService.registerProductEntry` e `StockProvider.registerEntry`.
- Criado o teste unitário em `test/produto_provider_test.dart`.

---

## Arquitetura Implementada

- App Flutter em português do Brasil, Material 3 escuro, package `venstoque`.
- Login por e-mail/senha via Supabase Auth. `AuthGate` resolve `app_metadata.empresa_id` por `TenantResolver`; cada tenant recebe providers e dados locais isolados.
- Fluxo principal: `Screen/Widget -> Provider -> Isar local -> SyncService -> Supabase`.
- Persistência Isar Community local para clientes, produtos, vendas, itens, parcelas e outbox de sincronização (`SyncMutationLocal`).
- `SyncWorker` em isolate para migração/pruning. `SessionCoordinator` para encerramento limpo de sessão.
- Vendas locais gravadas em transação Isar; no remoto, `create_sale_graph` realiza a gravação atômica do grafo completo.

---

## Próximos Passos Recomendados ao Retomar

1. Se desejar re-testar em ambiente zerado, seguir a execução limpa de `audit_legacy_sales.dart` e `migrate_legacy.dart --apply`.
2. Continuar a evolução dos KPIs no Dashboard (como Giro de Estoque, Prazo Médio de Recebimento e Taxa de Inadimplência).
3. Manter a suíte de testes passando: `fvm flutter test`.
