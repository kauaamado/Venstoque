# Atualização da Base de Dados do Legado (18/12/2026) — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Atualizar a base de dados de produção do Venstoque (`xssqoimebokpzfeqsrek`, empresa `84bc2428-8ab1-4f3c-97ea-4abd681f560e`) com o export legado de 18/12/2026 (`/home/kwamado/Downloads/db(1).json`, 2.028 vendas e 507 clientes), com auditoria prévia, ensaio no Dev, backup verificável e conferência `CONFERE` para liberação de uso pelo pai.

**Architecture:** Reaproveita o pipeline determinístico da branch atual (`feat/corte-legado`): `audit_legacy_sales.dart` (somente leitura) -> `migrate_legacy.dart` (com guards `--require-empty`, `--confirm-project`, `--confirm-sha256`) -> `cutover_report.dart` (validação em centavos e CSV de saldos). Como a produção já contém o corte anterior de 03/11/2026 (1.846 vendas, 0 registros não-legados) e 146 dessas vendas sofreram baixa/alteração no app antigo desde então, a atualização substitui o lote legado anterior de forma limpa (após backup e autorização explícita) em vez de aplicar incremento parcial.

**Tech Stack:** Dart/Flutter (`fvm`), Supabase PostgREST (`supabase` package), Supabase CLI (`tool/backup_supabase.sh`), PostgreSQL (SQL Editor para limpeza controlada em produção), `package:test`.

**Spec:** [2026-11-03-corte-legado-design.md](file:///home/kwamado/Development/Projects/Flutter/Venstoque/docs/superpowers/specs/2026-11-03-corte-legado-design.md) e [corte-legado.md](file:///home/kwamado/Development/Projects/Flutter/Venstoque/docs/runbooks/corte-legado.md)

## Global Constraints

- Branch de trabalho: `feat/corte-legado` (condizente com a tarefa; contém todas as ferramentas de corte). Preservar intactas as alterações locais pré-existentes no worktree (`CONTEXTO-CODEX.md`, `MEMORY.md`, `lib/models/produto_model.dart`, `lib/models/local/produto_model.dart`, `lib/models/local/produto_model.g.dart`, `lib/screens/dashboard/dashboard_screen.dart`, `supabase/migrations/20261218153000_add_product_media_and_attributes.sql`, `test_supabase.sh`).
- Nunca imprimir, copiar ou commitar conteúdos de `.env*`, chaves, dados pessoais de clientes/vendas ou relatórios em `lib/data/audit/` e `build/cutover/`.
- Hash exato do export de 18/12/2026 (`/home/kwamado/Downloads/db(1).json`): `b87177eee46a1b272f9ae92333fb5ce8de85163a388261f9ed1186e551d6f968` (2.028 vendas, 507 clientes, 0 valores negativos, 0 pagamentos acima do total).
- Projeto de produção: `xssqoimebokpzfeqsrek`, `empresa_id`: `84bc2428-8ab1-4f3c-97ea-4abd681f560e`.
- Projeto de ensaio (Dev): `lztaijxiywgsgazyhtiq` (configurado em `.env.migration`).
- Nenhuma operação destrutiva ou de escrita em produção (limpeza do lote de 03/11, `--apply`, ou aplicação de migrations faltantes) pode ocorrer sem autorização explícita do usuário no momento da execução.
- `tool/reset_legacy_tenant.dart` recusa produção por desenho; não alterar essa trava.
- Atenção de schema pré-liberação do app: leitura em 18/12/2026 mostrou que `public.fornecedores` e `public.categorias` ainda retornam `404` em produção (`20261104120000_add_fornecedores.sql` e `20261105100000_add_categorias_and_catalog_links.sql` não aplicadas em produção). Isso não bloqueia `migrate_legacy.dart`, mas precisa ser decidido com o usuário antes de instalar o APK atual de `feat/corte-legado` no celular do pai.

## Review Focus

1. **Nova venda órfã sem identidade (`legacy_id = 2017`, `clienteLegacyId = 0`)**: `buildLegacyMigrationPlan` hoje só aceita `{180, 464, 793, 1726}` e falha para `2017`; deve aceitar `2017` em `Consumidor Final` e continuar rejeitando qualquer outro ID órfão desconhecido — coberto pelo teste em Task 1.
2. **Conflito por alteração de vendas já importadas em 03/11 (146 vendas modificadas)**: tentar `--apply` diretamente sobre a produção atual falha por reconciliação estrita; exige limpeza controlada do lote de 03/11 após confirmação de `0` registros não-legados — coberto por Task 5.
3. **Preservação de dados não-legados em produção antes da limpeza**: se algum produto ativo, cliente novo ou venda nova tiver sido criado entre o planejamento e a execução, a limpeza total apagaria esses dados; a checagem somente leitura de `0` registros não-legados imediatamente antes do SQL de limpeza é obrigatória — coberto por Task 5.
4. **Ambiguidades semânticas nas 200 vendas novas ou 146 alteradas**: `audit_legacy_sales.dart` reaproveita anotações por `record_sha256`, mas qualquer venda nova ou alterada com bloqueio de pagamento deve ser revisada antes da importação — coberto por Task 2.
5. **Dados antigos em cache Isar no celular do pai**: após trocar a base remota, o app instalado no celular que já sincronizou antes precisa ter seus dados limpos ou ser reinstalado para não ressincronizar estado antigo — coberto no checklist de liberação em Task 6.

---

### Task 1: Incorporar `db(1).json` localmente e suportar a venda órfã `2017`

**Files:**
- Copy (gitignored): `/home/kwamado/Downloads/db(1).json` -> `lib/data/db.json`
- Modify: `tool/legacy_migration_core.dart:248-260`
- Test: `test/legacy_migration_core_test.dart`

**Interfaces:**
- Consumes: `buildLegacyMigrationPlan(Map<String, dynamic> source)` em `tool/legacy_migration_core.dart`
- Produces: suporte determinístico ao `legacy_id = 2017` em `Consumidor Final`, mantendo exceção `LegacyMigrationException` para qualquer outro ID órfão sem nome/telefone.

- [ ] **Step 1: Copiar o export de hoje para `lib/data/db.json` e validar o SHA-256**

Run:
```sh
cp "/home/kwamado/Downloads/db(1).json" lib/data/db.json
sha256sum lib/data/db.json
```
Expected: `b87177eee46a1b272f9ae92333fb5ce8de85163a388261f9ed1186e551d6f968  lib/data/db.json`

- [ ] **Step 2: Escrever o teste que falha para a venda órfã `2017` (e confirmar rejeição de ID desconhecido)**

Em `test/legacy_migration_core_test.dart`, adicionar dois testes usando o fixture sintético local (sem dados reais):
```dart
  test('vincula venda órfã 2017 sem identidade ao Consumidor Final', () {
    final source = legacySourceFixture();
    (source['sales'] as List<dynamic>).add({
      'q': 2017,
      'u': 2026,
      'v': 1766000000000,
      'w': 100.0,
      'x': 100.0,
      'y': 'Item teste 2017',
      'z': 1766000000000,
      'A': 0,
      'B': '',
      'C': '',
      'D': 0.0,
      'E': '',
    });

    final plan = buildLegacyMigrationPlan(source);
    final sale2017 = plan.vendas.singleWhere((v) => v.legacyId == 2017);
    expect(sale2017.clienteLegacyId, 0);
  });

  test('rejeita venda órfã sem identidade fora da lista permitida', () {
    final source = legacySourceFixture();
    (source['sales'] as List<dynamic>).add({
      'q': 99999,
      'u': 2026,
      'v': 1766000000000,
      'w': 50.0,
      'x': 50.0,
      'y': 'Item órfão desconhecido',
      'z': 1766000000000,
      'A': 0,
      'B': '',
      'C': '',
      'D': 0.0,
      'E': '',
    });

    expect(
      () => buildLegacyMigrationPlan(source),
      throwsA(isA<LegacyMigrationException>()),
    );
  });
```

- [ ] **Step 3: Rodar o teste para confirmar que falha no `2017`**

Run: `fvm flutter test -j 1 test/legacy_migration_core_test.dart`
Expected: FAIL no teste `vincula venda órfã 2017 sem identidade ao Consumidor Final` com `LegacyMigrationException: Há uma venda órfã sem identificação recuperável do cliente.`

- [ ] **Step 4: Atualizar a lista permitida de vendas sem identidade em `tool/legacy_migration_core.dart:248-255`**

Adicionar `sale.legacyId == 2017` junto a `180`, `464`, `793` e `1726` (usando um `const Set<int> _consumerFinalSaleIds = {180, 464, 793, 1726, 2017};` para clareza).

- [ ] **Step 5: Rodar formatação, análise e testes das ferramentas de migração**

Run:
```sh
fvm dart format --output=none --set-exit-if-changed tool/legacy_migration_core.dart test/legacy_migration_core_test.dart
fvm flutter analyze tool/legacy_migration_core.dart test/legacy_migration_core_test.dart
fvm flutter test -j 1 test/legacy_migration_core_test.dart test/legacy_migration_guards_test.dart test/cutover_report_core_test.dart
```
Expected: todos os testes PASS e `No issues found!`.

- [ ] **Step 6: Commitar apenas os dois arquivos da tarefa (preservando o restante do worktree)**

Run:
```sh
git add tool/legacy_migration_core.dart test/legacy_migration_core_test.dart
git commit -m "fix(migracao): vincula venda órfã 2017 ao Consumidor Final"
```
Expected: commit limpo contendo apenas esses 2 arquivos; `git status -sb` confirma que `lib/data/db.json` continua ignorado e as demais alterações do usuário permanecem intactas.

---

### Task 2: Auditoria somente leitura do export de 18/12/2026 e revisão de novas ambiguidades

**Files:**
- Read: `lib/data/db.json`, `.env.migration.prod`
- Output (gitignored): `lib/data/audit/*`

**Interfaces:**
- Consumes: `lib/data/db.json` (SHA-256 `b87177eee46a1b272f9ae92333fb5ce8de85163a388261f9ed1186e551d6f968`)
- Produces: relatórios atualizados em `lib/data/audit/` e confirmação de `blocking_sales_count == 0` e `globalBlockers == 0` (ou lista objetiva de novas vendas que precisam de decisão do usuário antes de prosseguir).

- [ ] **Step 1: Rodar a auditoria em modo somente leitura contra produção (sem `--catalog-raw`)**

Run:
```sh
fvm dart run tool/audit_legacy_sales.dart \
  --empresa-id 84bc2428-8ab1-4f3c-97ea-4abd681f560e \
  --input lib/data/db.json \
  --env .env.migration.prod
```
Expected: saída com `SHA-256: b87177eee46a1b272f9ae92333fb5ce8de85163a388261f9ed1186e551d6f968`, `Vendas verificadas: 2028` e `Nenhuma escrita foi enviada ao Supabase.` (Nota: `Projeções remotas divergentes` será > 0 porque a produção ainda tem o corte de 03/11; o foco aqui é `Vendas bloqueadas`, `Bloqueios globais` e `Revisões semânticas pendentes`).

- [ ] **Step 2: Conferir o resumo sem expor dados pessoais**

Ler `lib/data/audit/legacy_audit_summary.json` e `lib/data/audit/legacy_payment_integrity_summary.json` (apenas contadores numéricos).
Expected: verificar se existem novos bloqueios ou revisões semânticas pendentes nas 200 vendas novas ou 146 vendas alteradas.

- [ ] **Step 3: Resolver ambiguidades pendentes (se houver)**

Se `blocking_sales_count > 0`, `globalBlockers > 0` ou `llm_review_count > 0`, revisar `lib/data/audit/REVISAO_MANUAL.md` com o usuário apenas para os registros novos/alterados, incorporar as decisões em `lib/data/audit/legacy_llm_annotations.json` e repetir o Step 1 até zerar bloqueios. **Gate:** não avançar para produção com ambiguidades bloqueantes pendentes.

---

### Task 3: Ensaio completo em Venstoque Dev (`lztaijxiywgsgazyhtiq`)

**Files:**
- Read: `lib/data/db.json`, `.env.migration`
- Output (gitignored): `build/legacy_migration_report.json`, `build/cutover/totais.json`, `build/cutover/saldos_clientes.csv`

**Interfaces:**
- Consumes: `tool/reset_legacy_tenant.dart`, `tool/migrate_legacy.dart`, `tool/cutover_report.dart`
- Produces: prova executada de que o export de 18/12/2026 importa do zero, passa em `CONFERE` (código 0) e é idempotente na reexecução.

- [ ] **Step 1: Identificar o `<UUID-empresa-dev>` em `.env.migration` (somente leitura) e limpar o tenant de ensaio**

Confirmar o `empresa_id` do Dev (em `CONTEXTO-CODEX.md`: `07039448-04c1-4ecd-94f0-65176475868c`; validar via leitura antes) e executar:
```sh
fvm dart run tool/reset_legacy_tenant.dart \
  --empresa-id 07039448-04c1-4ecd-94f0-65176475868c \
  --env .env.migration \
  --confirm-project lztaijxiywgsgazyhtiq
```
Expected: `Projeto: lztaijxiywgsgazyhtiq` e `Reset concluído.`

- [ ] **Step 2: Executar `--dry-run` no Dev**

Run:
```sh
fvm dart run tool/migrate_legacy.dart \
  --empresa-id 07039448-04c1-4ecd-94f0-65176475868c \
  --input lib/data/db.json \
  --env .env.migration \
  --dry-run
```
Expected: `Projeto: lztaijxiywgsgazyhtiq`, `SHA-256: b87177eee46a1b272f9ae92333fb5ce8de85163a388261f9ed1186e551d6f968` e `Validação concluída sem escrita.`

- [ ] **Step 3: Executar `--apply --require-empty` no Dev**

Run:
```sh
fvm dart run tool/migrate_legacy.dart \
  --empresa-id 07039448-04c1-4ecd-94f0-65176475868c \
  --input lib/data/db.json \
  --env .env.migration \
  --apply \
  --require-empty \
  --confirm-project lztaijxiywgsgazyhtiq \
  --confirm-sha256 b87177eee46a1b272f9ae92333fb5ce8de85163a388261f9ed1186e551d6f968
```
Expected: `Migração concluída.` com `vendas: 2028` inseridas em `build/legacy_migration_report.json`.

- [ ] **Step 4: Validar `cutover_report.dart` no Dev e testar idempotência**

Run:
```sh
fvm dart run tool/cutover_report.dart \
  --empresa-id 07039448-04c1-4ecd-94f0-65176475868c \
  --input lib/data/db.json \
  --env .env.migration \
  --output build/cutover
```
Expected: saída `CONFERE`, código de saída `0`, `clientes_divergentes: 0` em `build/cutover/totais.json`.

Em seguida, repetir `--apply` **sem** `--require-empty`:
```sh
fvm dart run tool/migrate_legacy.dart \
  --empresa-id 07039448-04c1-4ecd-94f0-65176475868c \
  --input lib/data/db.json \
  --env .env.migration \
  --apply \
  --confirm-project lztaijxiywgsgazyhtiq \
  --confirm-sha256 b87177eee46a1b272f9ae92333fb5ce8de85163a388261f9ed1186e551d6f968
```
Expected: todos os contadores `inserted` em `0` em `build/legacy_migration_report.json`.

---

### Task 4: Backup pré-corte da produção (`xssqoimebokpzfeqsrek`)

**Files:**
- Run: `tool/backup_supabase.sh`
- Output (fora do repositório): `~/Backups/venstoque-prod/<timestamp>/`

**Interfaces:**
- Consumes: arquivo env local (fora do Git) contendo `SUPABASE_DB_URL` da produção `xssqoimebokpzfeqsrek`
- Produces: ponto de restauração verificado (`roles.sql`, `schema.sql`, `data.sql`, `auth_data.sql`, `SHA256SUMS`).

- [ ] **Step 1: Confirmar que `SUPABASE_DB_URL` está disponível e rodar `tool/backup_supabase.sh`**

Run (sem imprimir o arquivo env):
```sh
mkdir -p "$HOME/Backups/venstoque-prod"
tool/backup_supabase.sh <arquivo-env-com-SUPABASE_DB_URL-prod> "$HOME/Backups/venstoque-prod"
```
Expected: criação de subdiretório datado contendo `roles.sql`, `schema.sql`, `data.sql`, `auth_data.sql` e `SHA256SUMS`. (Se `SUPABASE_DB_URL` ainda não estiver em `.env.migration.prod` ou env separado, solicitar ao usuário a string de conexão do dashboard Supabase antes de prosseguir.)

- [ ] **Step 2: Verificar a integridade do backup**

Run:
```sh
(cd "$HOME/Backups/venstoque-prod/<pasta-gerada>" && sha256sum -c SHA256SUMS)
```
Expected: 4 linhas terminando em `OK`.

---

### Task 5: Limpeza controlada do corte anterior (03/11) em produção

**Files:**
- Read-only check: `.env.migration.prod` (produção `xssqoimebokpzfeqsrek`)
- Manual SQL (Supabase SQL Editor, com autorização explícita): transação do runbook `docs/runbooks/corte-legado.md:187-207`

**Interfaces:**
- Consumes: backup verificado da Task 4 e autorização explícita do usuário
- Produces: tenant `84bc2428-8ab1-4f3c-97ea-4abd681f560e` vazio (`0` registros em `parcelas`, `itens_venda`, `vendas`, `produtos`, `clientes`) pronto para `--require-empty`.

- [ ] **Step 1: Reconfirmar em modo somente leitura que não há registros não-legados em produção**

Consultar via PostgREST (sem expor chaves/PII) que para `empresa_id = 84bc2428-8ab1-4f3c-97ea-4abd681f560e`:
- `clientes` com `legacy_id IS NULL`: `0`
- `produtos` com `ativo = true` ou `fornecedor <> '__migracao_legado_v1__'`: `0`
- `vendas` com `legacy_id IS NULL`: `0`

**Gate:** se qualquer uma dessas contagens for `> 0`, **PARAR** e ajustar a estratégia com o usuário para não apagar dados reais cadastrados no Venstoque/Painel Web.

- [ ] **Step 2: Pré-visualização (`rollback;`) no SQL Editor do Venstoque App**

Executar exatamente o bloco abaixo no SQL Editor do projeto `xssqoimebokpzfeqsrek` (terminando em `rollback;` — nada é gravado):
```sql
begin;
do $$
declare v_empresa uuid := '84bc2428-8ab1-4f3c-97ea-4abd681f560e';
begin
  if (select count(*) from public.empresas where id = v_empresa) <> 1 then
    raise exception 'Empresa % não encontrada; nada foi apagado.', v_empresa;
  end if;
  delete from public.parcelas    where empresa_id = v_empresa;
  delete from public.itens_venda where empresa_id = v_empresa;
  delete from public.vendas      where empresa_id = v_empresa;
  delete from public.produtos    where empresa_id = v_empresa;
  delete from public.clientes    where empresa_id = v_empresa;
end $$;
select 'parcelas' t, count(*) from public.parcelas where empresa_id = '84bc2428-8ab1-4f3c-97ea-4abd681f560e'
union all select 'itens_venda', count(*) from public.itens_venda where empresa_id = '84bc2428-8ab1-4f3c-97ea-4abd681f560e'
union all select 'vendas', count(*) from public.vendas where empresa_id = '84bc2428-8ab1-4f3c-97ea-4abd681f560e'
union all select 'produtos', count(*) from public.produtos where empresa_id = '84bc2428-8ab1-4f3c-97ea-4abd681f560e'
union all select 'clientes', count(*) from public.clientes where empresa_id = '84bc2428-8ab1-4f3c-97ea-4abd681f560e';
rollback;
```
Expected: 5 linhas retornadas, todas com contagem `0`.

- [ ] **Step 3: Executar com `commit;` somente após autorização explícita do usuário**

Trocar o `rollback;` final por `commit;` e executar no SQL Editor do projeto `xssqoimebokpzfeqsrek`.
Expected: todas as 5 contagens iguais a `0` após o commit (reconfirmado via leitura PostgREST).

---

### Task 6: Importação final, conferência e liberação em produção (`xssqoimebokpzfeqsrek`)

**Files:**
- Read: `lib/data/db.json`, `.env.migration.prod`
- Output (gitignored): `build/legacy_migration_report.json`, `build/cutover/totais.json`, `build/cutover/saldos_clientes.csv`

**Interfaces:**
- Consumes: tenant vazio da Task 5 e `lib/data/db.json` validado nas Tasks 1–3
- Produces: produção populada com as 2.028 vendas e 507 clientes de 18/12/2026 + relatório `CONFERE` + CSV para conferência do pai.

- [ ] **Step 1: Executar `--dry-run` contra produção**

Run:
```sh
fvm dart run tool/migrate_legacy.dart \
  --empresa-id 84bc2428-8ab1-4f3c-97ea-4abd681f560e \
  --input lib/data/db.json \
  --env .env.migration.prod \
  --dry-run
```
Expected: `Projeto: xssqoimebokpzfeqsrek`, `SHA-256: b87177eee46a1b272f9ae92333fb5ce8de85163a388261f9ed1186e551d6f968` e `Validação concluída sem escrita.`

- [ ] **Step 2: Executar `--apply --require-empty` contra produção (após autorização explícita)**

Run:
```sh
fvm dart run tool/migrate_legacy.dart \
  --empresa-id 84bc2428-8ab1-4f3c-97ea-4abd681f560e \
  --input lib/data/db.json \
  --env .env.migration.prod \
  --apply \
  --require-empty \
  --confirm-project xssqoimebokpzfeqsrek \
  --confirm-sha256 b87177eee46a1b272f9ae92333fb5ce8de85163a388261f9ed1186e551d6f968
```
Expected: `Migração concluída. Relatório: build/legacy_migration_report.json`, com `vendas: 2028` inseridas e `existing` todo zerado. (Se houver queda de rede, retomar rodando o mesmo comando **sem** `--require-empty`, conforme seção 10a do runbook.)

- [ ] **Step 3: Gerar e validar o relatório de conferência do corte**

Run:
```sh
fvm dart run tool/cutover_report.dart \
  --empresa-id 84bc2428-8ab1-4f3c-97ea-4abd681f560e \
  --input lib/data/db.json \
  --env .env.migration.prod \
  --output build/cutover
```
Expected: saída `CONFERE`, código de saída `0`, `build/cutover/totais.json` com `"confere": true` e `"clientes_divergentes": 0`, e `build/cutover/saldos_clientes.csv` gerado.

- [ ] **Step 4: Checklist de liberação para o pai**

- Entregar `build/cutover/saldos_clientes.csv` para o pai conferir os saldos em aberto com o app antigo/caderno.
- Confirmar se o celular do pai já tinha dados sincronizados antes; em caso positivo, limpar os dados do app ou reinstalar antes do login.
- Alinhar com o usuário se as migrations pendentes de produção (`20261104120000_add_fornecedores.sql` e `20261105100000_add_categorias_and_catalog_links.sql`) devem ser aplicadas agora (com autorização explícita) antes de distribuir o APK compilado da branch `feat/corte-legado`.
- Atualizar `MEMORY.md` / `CONTEXTO-CODEX.md` apenas após conclusão bem-sucedida, sem incluir PII ou segredos.
