# Catálogo Estruturado (Opção A) & Pré-cadastro 2026 Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Estruturar `public.produtos` com atributos variáveis por categoria (`atributos jsonb`), implementar regra de exibição automática `[Produto] [Marca] [Modelo] [Cor] [Capacidade/Tamanho] [Estampa]` no App + Supabase/Painel, ampliar os filtros de estoque e finalizar a varredura curada de 2026 com cruzamento completo de perfumes.

**Architecture:** Adicionar `atributos jsonb` em `public.produtos` e a função imutável `public.format_product_display_name(...)` exposta também em `get_public_catalog`. No Flutter, criar `ProductDisplayFormatter`, atualizar `ProdutoModel`/`ProdutoLocal` (Isar + `.g.dart`), `RegisterProductScreen` (campos dinâmicos por categoria + prévia ao vivo do nome exibido) e `StockManagementScreen` (filtros por categoria, cor e marca/modelo). No extrator (`tool/legacy_catalog_2026_core.dart`), separar `nome` base dos atributos e cruzar perfumes por tokens/subcadeia antes de qualquer escrita no banco.

**Tech Stack:** Flutter (Dart `>=3.0.0 <4.0.0`, Isar Community, Provider), Supabase PostgreSQL (`public.produtos`, `get_public_catalog`), `flutter_test`.

**Spec:** `docs/superpowers/specs/2026-12-22-catalogo-legado-2026-design.md`

---

### Task 1: Refinar extrator 2026 com `nome` base limpo, `atributos`, novas categorias e cruzamento de perfumes

**Files:**
- Modify: `tool/legacy_catalog_2026_core.dart`
- Modify: `tool/extract_legacy_catalog_2026.dart`
- Modify: `test/legacy_catalog_2026_test.dart`

- [ ] **Step 1:** Atualizar `test/legacy_catalog_2026_test.dart` cobrindo:
  - Separação de `nome` base limpo + `cor` + `modelo` + `atributos` (`marca`, `capacidade`, `estampa`) + geração de `nomeExibicao`.
  - Cruzamento inteligente com perfumes ativos (ex.: `"Club de Nuit"` ou `"Perfume Asad Black"` é descartado quando já existe `"Club de Nuit Intense Man"` / `"Asad"` na lista ativa).
  - Classificação em `Casa e Banho`, `Barbearia e Higiene`, `Eletrônicos` (cabos/fontes) e `Roupas` (bonés/toucas), além de remoção de ruído residual (`Data`, `Todo`, `Dia`, `Na`, `Paga`, `Cliente`, `De`).
- [ ] **Step 2:** Rodar `fvm flutter test test/legacy_catalog_2026_test.dart` (RED).
- [ ] **Step 3:** Implementar em `tool/legacy_catalog_2026_core.dart` e atualizar `tool/extract_legacy_catalog_2026.dart` para gerar `build/catalogo_2026_revisao.md` e `.csv` com `Nome Exibido`, `nome` (base), `categoria`, `cor`, `modelo`, `atributos (json)` e exemplos.
- [ ] **Step 4:** Rodar `fvm flutter test test/legacy_catalog_2026_test.dart` (GREEN) e executar a varredura para revisão do usuário.

### Task 2: Migration Supabase (`atributos jsonb` + `format_product_display_name` + `get_public_catalog`)

**Files:**
- Create: `supabase/migrations/20261222120000_product_attributes_and_display_rule.sql`

- [ ] **Step 1:** Criar migration idempotente adicionando `atributos jsonb not null default '{}'::jsonb` em `public.produtos`, função `public.format_product_display_name(...)` (`IMMUTABLE`), atualização da `get_public_catalog(p_slug)` retornando `atributos` e `nome_exibicao`, e atualização da `sync_apply_batch` para persistir `atributos`.
- [ ] **Step 2:** Aplicar e validar primeiro no Dev (`lztaijxiywgsgazyhtiq`) e somente em Produção (`xssqoimebokpzfeqsrek`) após autorização explícita.

### Task 3: Flutter (`ProductDisplayFormatter`, `ProdutoModel`/`ProdutoLocal`, `RegisterProductScreen` e filtros em `StockManagementScreen`)

**Files:**
- Create: `lib/utils/product_display_formatter.dart`
- Modify: `lib/models/produto_model.dart`, `lib/models/local/produto_model.dart` (+ `.g.dart`), `lib/services/sync_service.dart`, `lib/services/catalogo_sync.dart`
- Modify: `lib/screens/stock/register_product_screen.dart`
- Modify: `lib/screens/stock/stock_management_screen.dart`
- Create/Update tests: `test/product_display_formatter_test.dart`, `test/stock_management_screen_test.dart`

- [ ] **Step 1:** Criar `ProductDisplayFormatter` com regras por categoria e testes unitários (TDD).
- [ ] **Step 2:** Adicionar `atributosJson` / `Map<String, String> atributos` em `ProdutoModel` e `ProdutoLocal` e regerar `.g.dart`.
- [ ] **Step 3:** Atualizar `RegisterProductScreen` para mostrar campos dinâmicos por categoria + prévia em tempo real do **Nome exibido no catálogo**.
- [ ] **Step 4:** Atualizar `StockManagementScreen` e `NewSaleScreen` para exibir `ProductDisplayFormatter.format(product)` e adicionar filtros por **Cor** e **Marca/Modelo** além de Categoria.
- [ ] **Step 5:** Rodar `fvm dart format --output=none --set-exit-if-changed lib test tool`, `fvm flutter analyze` e `fvm flutter test -j 1`.

### Task 4: Carga SQL do catálogo curado 2026 (somente após aprovação final da lista)

- [ ] **Step 1:** Gerar `build/insert_catalogo_2026_dev.sql` e `build/insert_catalogo_2026_prod.sql` com `nome` base limpo, `categoria`, `cor`, `modelo`, `atributos` JSONB e `WHERE NOT EXISTS` anti-duplicata.
- [ ] **Step 2:** Aplicar no Dev, validar, e após autorização explícita aplicar em Produção.
