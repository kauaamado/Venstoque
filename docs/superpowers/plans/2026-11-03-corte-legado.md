# Corte do Legado — Plano de Implementação

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Tornar a migração do app legado um corte único, ensaiável, verificável e seguro para o projeto de produção Venstoque App, com backup portável para sair do Supabase no futuro.

**Architecture:** Os scripts Dart em `tool/` mantêm o padrão núcleo puro + CLI fina: a lógica vive em arquivos `*_core.dart`/`*_guards.dart` testados com gateways falsos; os CLIs só leem arquivos, `.env` e falam com o Supabase via `package:supabase`. Nenhuma mudança no app Flutter nem nas migrations.

**Tech Stack:** Dart 3 (`fvm`), `package:supabase`, `package:crypto` (dev), `flutter_test`, Supabase CLI + Docker, Bash.

**Spec:** `docs/superpowers/specs/2026-11-03-corte-legado-design.md`

## Global Constraints

- Comandos Flutter/Dart com prefixo `fvm` (ex.: `fvm flutter test -j 1 test/legacy_migration_core_test.dart`).
- Textos de CLI, erros e relatórios em português do Brasil.
- Nunca imprimir, copiar ou versionar conteúdo de `.env*`, `lib/data/db.json`, `db*.json`, `lib/data/audit/` ou `build/`; saídas com dados pessoais só em `build/` ou fora do repositório.
- Nenhum comando de escrita contra o Venstoque App sem autorização explícita do usuário no momento; ensaios só no Supabase local ou no Dev (`lztaijxiywgsgazyhtiq`).
- Commits só quando o usuário autorizar (regra do `AGENTS.md`); quando autorizados, Conventional Commits em português. Os passos "Commit" abaixo pressupõem essa autorização.
- Preservar alterações do usuário fora do escopo (`StockProvider`, `StockService`, `test/produto_provider_test.dart`, `CONTEXTO-CODEX.md`, `MEMORY.md`, `tool/audit_legacy_sales.dart`, `tool/migrate_legacy.dart`).
- Dinheiro sempre em centavos (`int`) na lógica; conversão para `double` só no payload.
- Verificação final: `fvm dart format --output=none --set-exit-if-changed lib test tool`, `fvm flutter analyze`, `fvm flutter test -j 1`, `git diff --check`.

## Review Focus

- Export com venda alterada entre a revisão e o export final (fiado pago no app antigo): a anotação dessa venda precisa ser descartada e a venda voltar para revisão, não importada com a decisão antiga. → teste na Task 4.
- `.env` apontando para produção durante um ensaio: `reset_legacy_tenant` deve recusar, e `--apply` sem `--confirm-project` correto deve recusar. → testes nas Tasks 3 e 5.
- Retomada após falha no meio do `--apply` em produção: rodar de novo deve completar sem duplicar e sem precisar de `--require-empty`. → teste na Task 3 (`--require-empty` só bloqueia quando há dados *e* a flag foi passada; o runbook diz quando omitir).
- Parcela remota paga (`status = 'pago'`) ou soft-deleted entrando no "a receber": o relatório deve somar só `pendente` com `deleted_at` nulo. → teste na Task 6.
- Cliente com o mesmo nome de outro: o CSV de saldos deve ser chaveado por `legacy_id`, não por nome. → teste na Task 6.

## File Structure

| Arquivo | Ação | Responsabilidade |
|---|---|---|
| `.gitignore` | Modificar | Ignorar `db*.json` em qualquer pasta e `.env.migration.*` |
| `tool/legacy_migration_core.dart` | Restaurar + modificar | Reconciliação estrita, erro de venda órfã, `requireEmpty` |
| `tool/legacy_migration_guards.dart` | Criar | Ref do projeto a partir da URL, SHA-256 do arquivo, guardas de `--apply` |
| `tool/migrate_legacy.dart` | Modificar | Novas flags e uso das guardas |
| `tool/legacy_payment_audit_core.dart` | Modificar | Anotação válida por `record_sha256` |
| `tool/audit_legacy_sales.dart` | Modificar | Não rejeitar anotações de outro `source_sha256` |
| `tool/legacy_tenant_reset_core.dart` | Criar | Ordem de exclusão e trava de ambiente |
| `tool/reset_legacy_tenant.dart` | Criar | CLI do reset |
| `tool/cutover_report_core.dart` | Criar | Totais e saldos esperado × remoto |
| `tool/cutover_report.dart` | Criar | CLI do relatório, escrita em `build/cutover/` |
| `tool/backup_supabase.sh` | Criar | Dump roles/schema/data com checksums |
| `supabase/seed.sql` | Criar | Empresa de ensaio para o banco local |
| `docs/runbooks/corte-legado.md` | Criar | Roteiro do dia do corte |
| `docs/runbooks/portabilidade.md` | Criar | Mapa de dependências do Supabase e restauração |
| `test/legacy_migration_core_test.dart` | Modificar | Testes de conflito, órfã, `requireEmpty` |
| `test/legacy_migration_guards_test.dart` | Criar | Testes das guardas |
| `test/legacy_payment_audit_core_test.dart` | Modificar | Teste de anotação entre exports |
| `test/legacy_tenant_reset_core_test.dart` | Criar | Testes do reset |
| `test/cutover_report_core_test.dart` | Criar | Testes do relatório |

---

### Task 0: Pré-requisitos de ambiente (manual, com o usuário)

**Files:** nenhum.

- [ ] **Step 1:** Confirmar Supabase CLI. Run: `supabase --version`. Se ausente (estava ausente em 2026-11-03), pedir ao usuário que instale pelo método oficial atual (consultar a documentação do Supabase CLI) e rode `! supabase --version`. Expected: versão impressa.
- [ ] **Step 2:** Confirmar Docker. Run: `docker info --format '{{.ServerVersion}}'`. Expected: versão impressa sem erro de permissão.
- [ ] **Step 3:** Perguntar ao usuário se `github.com/kauaamado/Venstoque` é público (`gh repo view kauaamado/Venstoque --json visibility`). Registrar a decisão dele (reescrever histórico, tornar privado ou aceitar) — **nenhuma ação destrutiva neste plano**.
- [ ] **Step 4:** Pedir ao usuário que crie `.env.migration.prod` com `SUPABASE_URL` e `SUPABASE_SERVICE_ROLE_KEY` do Venstoque App. Não ler o conteúdo; só checar existência com `test -f .env.migration.prod && echo ok`.

### Task 1: Privacidade no Git

**Files:**
- Modify: `.gitignore` (bloco `# Dados legados` e `# Secrets`)

- [ ] **Step 1:** No bloco `# Secrets`, adicionar `.env.migration.*`. No bloco `# Dados legados`, trocar `db.json` por `db*.json` e `db(*).json`.
- [ ] **Step 2:** Run: `git check-ignore -v db02-11-2026.json lib/data/db.json .env.migration.prod lib/data/audit/x`. Expected: as quatro linhas casam com uma regra.
- [ ] **Step 3:** Run: `git rm --cached lib/data/audit/REVISAO_MANUAL.md lib/data/audit/legacy_llm_annotations.json`. Expected: `rm '...'` duas vezes; `ls lib/data/audit/REVISAO_MANUAL.md` ainda existe no disco.
- [ ] **Step 4:** Run: `git ls-files lib/data db*.json`. Expected: vazio.
- [ ] **Step 5: Commit** — `chore(git): deixa de versionar dados da auditoria legada` (só `.gitignore` e as duas remoções do índice).

### Task 2: Reconciliação estrita

**Files:**
- Modify: `tool/legacy_migration_core.dart` (`_reconcile`, `_sameVenda`, `_sameItem`, `_sameParcela`)
- Test: `test/legacy_migration_core_test.dart`

**Interfaces:**
- Produces: `LegacyMigrationConflictException extends LegacyMigrationException` com `final String tabela; final int legacyId;` e mensagem `'Conflito em $tabela já migrado (legacy_id $legacyId).'`.

- [ ] **Step 1:** Salvar o diff atual fora do repo: `git diff tool/legacy_migration_core.dart > "$HOME/venstoque-backups/legacy_migration_core.relaxed.patch"` e restaurar o arquivo commitado: `git restore tool/legacy_migration_core.dart`. Expected: `git diff --stat tool/legacy_migration_core.dart` vazio.
- [ ] **Step 2:** Run: `fvm flutter test -j 1 test/legacy_migration_core_test.dart`. Expected: PASS (inclui `detecta conflito de filho antes de escrever novos registros`).
- [ ] **Step 3: Testes que falham** — adicionar:
  - `'conflito em venda existente informa tabela e legacy_id'`: semear clientes/produtos/vendas como no teste de conflito existente, alterar `valor_total` da venda `plan.vendas.first` para `999.99`; esperar `throwsA(isA<LegacyMigrationConflictException>().having((e) => e.tabela, 'tabela', 'vendas').having((e) => e.legacyId, 'legacyId', plan.vendas.first.legacyId))` e `gateway.totalInsertCalls == 0`.
  - `'venda remota com cliente não resolvido gera erro'`: semear só a venda `plan.vendas.first` com `cliente_id: 'cliente-inexistente'` e nenhum cliente remoto; esperar `LegacyMigrationConflictException` com `tabela == 'vendas'` e `totalInsertCalls == 0`.
- [ ] **Step 4:** Run os dois testes. Expected: FAIL (classe inexistente).
- [ ] **Step 5:** Criar `LegacyMigrationConflictException` e trocar cada `throw LegacyMigrationException('Conflito em ...')` de `_reconcile` por ela (tabelas: `clientes`, `produtos` com `legacyId: 0`, `vendas`, `itens_venda`, `parcelas`; para itens/parcelas usar o `legacy_id` da venda). Venda remota cujo `cliente_id` não está em `clienteIds` já entra no ramo `clienteId == null` → mesma exceção.
- [ ] **Step 6:** Run: `fvm flutter test -j 1 test/legacy_migration_core_test.dart`. Expected: PASS em todos.
- [ ] **Step 7: Commit** — `fix(migracao): restaura reconciliação estrita do legado`.

### Task 3: Guardas de `--apply` e `--require-empty`

**Files:**
- Create: `tool/legacy_migration_guards.dart`
- Modify: `tool/legacy_migration_core.dart` (`LegacyMigrationRunner.run`, `LegacyMigrationRunReport`)
- Modify: `tool/migrate_legacy.dart` (`_CliOptions`, `main`, `_printUsage`)
- Test: `test/legacy_migration_guards_test.dart`, `test/legacy_migration_core_test.dart`

**Interfaces:**
- Produces (`legacy_migration_guards.dart`):
  - `String projectRefFromUrl(String supabaseUrl)` — `https://<ref>.supabase.co` → `<ref>`; host `127.0.0.1`/`localhost` → `'local'`; outro formato → `LegacyMigrationException('SUPABASE_URL não identifica um projeto Supabase.')`.
  - `Future<String> sha256OfFile(String path)` — hex minúsculo do conteúdo em bytes (`package:crypto`).
  - `void assertApplyGuards({required String actualRef, required String? confirmedRef, required String actualSha256, required String? confirmedSha256})` — lança `LegacyMigrationException` com `'--apply exige --confirm-project <ref>.'`, `'O projeto do ambiente ($actualRef) não coincide com --confirm-project.'`, `'--apply exige --confirm-sha256 <hash>.'` ou `'O SHA-256 do arquivo de entrada não coincide com --confirm-sha256.'`.
- Produces (core): `run({..., bool requireEmpty = false})`; `LegacyMigrationRunReport` ganha `String? sourceSha256` e `String? projectRef`, serializados como `source_sha256` e `project_ref`.

- [ ] **Step 1: Testes que falham** em `test/legacy_migration_guards_test.dart`:
  - `projectRefFromUrl('https://abcdefghijklmnopqrst.supabase.co')` → `'abcdefghijklmnopqrst'`; `'http://127.0.0.1:54321'` → `'local'`; `'https://exemplo.com'` → throws `LegacyMigrationException`.
  - `sha256OfFile` de arquivo temporário com conteúdo `abc` → `'ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad'`.
  - `assertApplyGuards` lança para cada uma das quatro mensagens e não lança quando ref e hash coincidem.
  
  Em `test/legacy_migration_core_test.dart`:
  - `'requireEmpty aborta quando o tenant já tem dados'`: gateway com um cliente remoto; `run(..., apply: true, requireEmpty: true)` → throws `LegacyMigrationException` com mensagem contendo `'não está vazio'`; `totalInsertCalls == 0`.
  - `'requireEmpty permite tenant vazio'`: gateway vazio → `report.inserted['vendas'] == plan.vendas.length`.
- [ ] **Step 2:** Run: `fvm flutter test -j 1 test/legacy_migration_guards_test.dart test/legacy_migration_core_test.dart`. Expected: FAIL (símbolos ausentes).
- [ ] **Step 3:** Implementar as três funções em `legacy_migration_guards.dart` e, em `run`, após os fetches: se `requireEmpty` e qualquer snapshot de clientes/produtos/vendas não vazio → `LegacyMigrationException('O tenant de destino não está vazio; use retomada sem --require-empty.')`.
- [ ] **Step 4:** Run os mesmos testes. Expected: PASS.
- [ ] **Step 5:** Em `migrate_legacy.dart`: aceitar `--require-empty`, `--confirm-project <ref>` e `--confirm-sha256 <hash>` (com variantes `=`); calcular `actualRef` de `SUPABASE_URL` e `actualSha256` do `--input`; chamar `assertApplyGuards` somente quando `apply`; imprimir `Projeto: <ref>` e `SHA-256: <hash>` antes de qualquer escrita; preencher o relatório. Atualizar `_printUsage` com as novas flags.
- [ ] **Step 6:** Run: `fvm dart run tool/migrate_legacy.dart --empresa-id 00000000-0000-4000-8000-000000000001 --apply --env /dev/null`. Expected: código 2 e mensagem de variável obrigatória ou de guarda, sem stack trace.
- [ ] **Step 7: Commit** — `feat(migracao): exige confirmação de projeto e hash no apply`.

### Task 4: Anotações válidas entre exports

**Files:**
- Modify: `tool/legacy_payment_audit_core.dart:925-927` (`_validateLlmAnnotation`)
- Modify: `tool/audit_legacy_sales.dart:410-425` (`_readLlmAnnotations`)
- Test: `test/legacy_payment_audit_core_test.dart`

- [ ] **Step 1: Testes que falham**, reaproveitando a fixture que monta `LegacyLlmAnnotation` (linhas ~77 e ~120):
  - `'anotação de export anterior vale se o registro não mudou'`: anotação com `sourceSha256: 'f' * 64` e `recordSha256` correto → `classificationSource == 'llm_validated'`.
  - `'anotação é rejeitada quando o registro mudou'`: `recordSha256: 'e' * 64` → `reviewReasons` contém `'anotacao_llm_rejeitada:record_sha256_divergente'`.
- [ ] **Step 2:** Run: `fvm flutter test -j 1 test/legacy_payment_audit_core_test.dart`. Expected: o primeiro FAIL com `source_sha256_divergente`, o segundo PASS.
- [ ] **Step 3:** Remover a checagem de `source_sha256` em `_validateLlmAnnotation` (manter `record_sha256`). Em `_readLlmAnnotations`, remover o `throw` e, quando houver anotações de outro `source_sha256`, escrever em `stdout`: `'Aviso: N anotações vêm de outro export; valem só para registros inalterados.'`.
- [ ] **Step 4:** Run: `fvm flutter test -j 1 test/legacy_payment_audit_core_test.dart test/legacy_sales_audit_core_test.dart`. Expected: PASS.
- [ ] **Step 5: Commit** — `fix(auditoria): reaproveita anotações por hash do registro`.

### Task 5: Reset de tenant para ensaio + seed local

**Files:**
- Create: `tool/legacy_tenant_reset_core.dart`, `tool/reset_legacy_tenant.dart`, `supabase/seed.sql`
- Test: `test/legacy_tenant_reset_core_test.dart`

**Interfaces:**
- Consumes: `projectRefFromUrl` (Task 3).
- Produces:
  - `const Set<String> rehearsalProjectRefs = {'lztaijxiywgsgazyhtiq', 'local'};`
  - `abstract interface class LegacyTenantResetGateway { Future<int> deleteByEmpresa(String table, String empresaId); }`
  - `const List<String> legacyTenantResetOrder = ['parcelas', 'itens_venda', 'vendas', 'produtos', 'clientes'];`
  - `Future<Map<String, int>> resetLegacyTenant({required LegacyTenantResetGateway gateway, required String projectRef, required String empresaId})` — lança `LegacyMigrationException('Reset permitido só nos ambientes de ensaio; projeto atual: $projectRef.')` se `projectRef` fora de `rehearsalProjectRefs`, antes de qualquer chamada.

- [ ] **Step 1: Testes que falham**: fake registra a ordem de chamadas; (a) `projectRef: 'local'` → ordem igual a `legacyTenantResetOrder` e mapa de contagens; (b) `projectRef: 'prodref123'` → throws e zero chamadas; (c) `empresaId` não UUID → throws e zero chamadas.
- [ ] **Step 2:** Run: `fvm flutter test -j 1 test/legacy_tenant_reset_core_test.dart`. Expected: FAIL.
- [ ] **Step 3:** Implementar o core. (A tabela `estoque` não existe nas migrations e a migração legada não grava estoque; por isso não entra na ordem.)
- [ ] **Step 4:** Run o teste. Expected: PASS.
- [ ] **Step 5:** CLI `reset_legacy_tenant.dart --empresa-id <UUID> --env <arquivo> --confirm-project <ref>`: lê env como `migrate_legacy.dart`, exige `--confirm-project` igual ao ref, implementa o gateway com `client.from(table).delete().eq('empresa_id', id).select('id')` e imprime as contagens. `supabase/seed.sql`: `insert into public.empresas (id, nome_fantasia) values ('00000000-0000-4000-8000-0000000000e1', 'Empresa de Ensaio') on conflict (id) do nothing;`.
- [ ] **Step 6:** Run: `supabase start && supabase db reset --local && supabase test db`. Expected: reset aplica as 4 migrations + seed; pgTAP PASS.
- [ ] **Step 7: Commit** — `feat(migracao): adiciona reset de tenant restrito a ensaios`.

### Task 6: Relatório de conferência

**Files:**
- Create: `tool/cutover_report_core.dart`, `tool/cutover_report.dart`
- Test: `test/cutover_report_core_test.dart`

**Interfaces:**
- Consumes: `LegacyMigrationPlan`, `buildLegacyMigrationPlan`, `LegacyMigrationGateway.fetch*`, `projectRefFromUrl`, `sha256OfFile`.
- Produces:
  - `class CutoverTotals { final int clientes, vendas, itens, parcelasPendentes, valorVendidoCentavos, aReceberCentavos; Map<String, int> toJson(); }`
  - `class CutoverClientBalance { final int legacyId; final String nome; final int esperadoCentavos; final int remotoCentavos; bool get confere => esperadoCentavos == remotoCentavos; }`
  - `class CutoverReport { final CutoverTotals esperado, remoto; final List<CutoverClientBalance> saldos; bool get confere; String toCsv(); Map<String, dynamic> toJson(); }`
  - `CutoverReport buildCutoverReport({required LegacyMigrationPlan plan, required List<Map<String, dynamic>> clientes, vendas, itens, parcelas})`
- Regras: remoto ignora linhas com `deleted_at != null`; `aReceber` remoto soma `parcelas.valor` com `status == 'pendente'`; saldo remoto por cliente via `parcelas.venda_id → vendas.cliente_id → clientes.legacy_id`; esperado via `plan.parcelas.vendaLegacyId → plan.vendas.clienteLegacyId`; dinheiro remoto convertido com `moneyToCents` aceitando `int`/`double`/`String` numérica; `saldos` só contém clientes com esperado ou remoto > 0, ordenados por `nome` e depois `legacyId`; `confere` = totais iguais e todos os saldos conferem. CSV: BOM `﻿`, cabeçalho `legacy_id;cliente;saldo_legado;saldo_venstoque;confere`, valores `1234,56`, `confere` `sim`/`nao`, nomes com `;` ou `"` entre aspas duplas.

- [ ] **Step 1: Testes que falham** (com `_source()` copiado do teste da migração ou extraído para `test/support/legacy_fixture.dart` se ficar duplicado):
  - remoto espelhando o plano (payloads de `toPayload`) → `confere == true`, `esperado.toJson()` igual a `remoto.toJson()`.
  - parcela remota com `status: 'pago'` → `remoto.aReceberCentavos` menor, `confere == false`, o cliente afetado com `confere == false`.
  - venda remota com `deleted_at` preenchido → não entra em `remoto.vendas`.
  - dois clientes com o mesmo `nome` e `legacy_id` diferentes → duas linhas distintas.
  - `toCsv()` começa com `﻿legacy_id;cliente;` e formata `12345` centavos como `123,45`.
- [ ] **Step 2:** Run: `fvm flutter test -j 1 test/cutover_report_core_test.dart`. Expected: FAIL.
- [ ] **Step 3:** Implementar `buildCutoverReport` e serializações.
- [ ] **Step 4:** Run o teste. Expected: PASS.
- [ ] **Step 5:** CLI `cutover_report.dart --empresa-id <UUID> --input <export> --env <arquivo> [--output build/cutover]`: busca os snapshots com a mesma paginação de `migrate_legacy.dart` (extrair `_fetchPages`/gateway para `tool/supabase_legacy_gateway.dart` e usá-lo nos dois CLIs, sem mudar comportamento), escreve `totais.json` (com `project_ref`, `source_sha256`, `gerado_em`) e `saldos_clientes.csv`; imprime só os totais e `CONFERE`/`DIVERGENTE`, nunca nomes; sai com 0/1/2.
- [ ] **Step 6:** Run: `fvm flutter test -j 1 test/legacy_migration_core_test.dart test/cutover_report_core_test.dart`. Expected: PASS (refatoração do gateway não quebrou nada).
- [ ] **Step 7: Commit** — `feat(migracao): adiciona relatório de conferência do corte`.

### Task 7: Backup portável e runbook de portabilidade

**Files:**
- Create: `tool/backup_supabase.sh`, `docs/runbooks/portabilidade.md`

- [ ] **Step 1:** Run: `supabase db dump --help` e registrar as flags atuais para roles, data-only, schemas e conexão por `--db-url`.
- [ ] **Step 2:** `tool/backup_supabase.sh <arquivo-env-com-SUPABASE_DB_URL> <diretório-destino>`: `set -euo pipefail`; recusa destino dentro do repositório (`git rev-parse --show-toplevel` como prefixo); cria `<destino>/<AAAA-MM-DD_HHMMSS>/` com `umask 077`; gera `roles.sql`, `schema.sql` e `data.sql` (incluindo `auth` e `app_private`, conforme as flags do Step 1); grava `SHA256SUMS`; nunca ecoa a URL.
- [ ] **Step 3:** Run no banco local: `tool/backup_supabase.sh <env-local> "$HOME/venstoque-backups"` e depois `(cd <pasta> && sha256sum -c SHA256SUMS)`. Expected: três arquivos `OK`.
- [ ] **Step 4:** Prova de restauração: subir `docker run --rm -d -e POSTGRES_PASSWORD=x -p 55432:5432 postgres:17`, aplicar `roles.sql`, `schema.sql`, `data.sql` com `psql`, e conferir `select count(*) from public.vendas`. Registrar no runbook os erros esperados (extensões/roles exclusivos do Supabase) e como contorná-los.
- [ ] **Step 5:** `docs/runbooks/portabilidade.md` com as seções: *O que é Postgres puro*, *O que é específico do Supabase* (`auth.users`/bcrypt, `auth.jwt()`/`auth.uid()` nas policies, PostgREST/RPCs chamados pelo app, `supabase_flutter` no app), *Como fazer backup*, *Como restaurar num Postgres comum* (passos do Step 4), *Como exportar CSV por tabela* (`\copy (select ... where empresa_id = ...) to ... csv header`), *Frequência* (antes do corte e semanal).
- [ ] **Step 6: Commit** — `docs: adiciona backup portável e runbook de portabilidade`.

### Task 8: Runbook do corte e ensaio completo

**Files:**
- Create: `docs/runbooks/corte-legado.md`

- [ ] **Step 1:** Escrever o runbook com checklist numerado: pré-corte (Tasks 0–7 concluídas, Venstoque App verificado em modo leitura conforme spec §1.2, ensaio no Dev aprovado); congelamento do app antigo; export final; `sha256sum`; `audit_legacy_sales.dart` e revisão só das novas ambiguidades; `backup_supabase.sh` do Venstoque App; `migrate_legacy.dart --dry-run --env .env.migration.prod`; `--apply --require-empty --confirm-project <ref> --confirm-sha256 <hash>`; `cutover_report.dart`; conferência do CSV pelo pai; liberação do login. Seção de falha: interrompido → rodar de novo **sem** `--require-empty` (retomada estrita); conflito ou divergência inexplicável → restaurar o backup pré-corte; `reset_legacy_tenant` não funciona em produção.
- [ ] **Step 2: Ensaio local de ponta a ponta** com `supabase/seed.sql` e o export mais recente: `migrate_legacy.dart --dry-run`, `--apply --require-empty --confirm-project local --confirm-sha256 <hash>`, `cutover_report.dart`. Expected: relatório `CONFERE`, código 0.
- [ ] **Step 3:** Rodar o `--apply` de novo sem `--require-empty`. Expected: `inserted` todo zero.
- [ ] **Step 4:** `reset_legacy_tenant.dart --confirm-project local` e repetir o Step 2. Expected: mesmo resultado (ensaio repetível).
- [ ] **Step 5:** Verificação final: `fvm dart format --output=none --set-exit-if-changed lib test tool && fvm flutter analyze && fvm flutter test -j 1 && git diff --check`. Expected: tudo verde, exceto a falha preexistente conhecida de `test/widget_test.dart`, que deve ser reportada.
- [ ] **Step 6: Commit** — `docs: adiciona roteiro do corte do legado`.
- [ ] **Step 7:** Ensaio geral no Dev e corte em produção ficam **fora da execução automática**: executados com o usuário, seguindo o runbook, cada escrita autorizada no momento.
