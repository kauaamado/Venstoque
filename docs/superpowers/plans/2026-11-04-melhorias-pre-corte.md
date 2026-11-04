# Melhorias pré-corte — Plano de Implementação

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Deixar o app seguro, distribuível e rápido com o volume real (~1.031 vendas locais, ~480 clientes) antes de instalá-lo no celular do pai do usuário.

**Architecture:** Mudanças pontuais no app Flutter (providers, telas, build Android) e no `supabase/config.toml`, sem novas dependências nem mudanças de schema. Cada tarefa é independente e termina com testes verdes.

**Tech Stack:** Flutter 3.44.7 / Dart 3.12 (`fvm` default, comandos com `flutter`/`dart`), Isar Community, Provider, Gradle 8.14 + JDK 17, Supabase CLI 3.0.0.

**Spec:** decisões da varredura de 2026-11-04 registradas na seção "Decisões" abaixo (não há documento separado).

## Decisões

1. Credenciais de login nunca ficam no `.env` empacotado no APK; vão para `.env.dev-login` (ignorado e não empacotado).
2. Android: `applicationId` definitivo `br.com.venstoque` (confirmar com o usuário antes da Task 2); release assinado por keystore lida de `android/key.properties` (ignorado); sem `key.properties`, release cai para a chave de debug (builds de desenvolvimento continuam funcionando).
3. `SaleProvider._refreshSales` não faz mais consultas por venda: fallbacks por link só para registros sem `vendaLocalId`/`clienteLocalId`/`produtoLocalId`, carregados em lote.
4. Testes do export legado deixam de fixar números de um export específico: sempre checam invariantes; números fixos só para hashes conhecidos, num mapa `hash → valores esperados` dentro do teste (export novo = só invariantes até alguém adicionar a entrada).
5. Lucro: vendas com `legacy_id` não entram no lucro (custo desconhecido); o mês com vendas legadas mostra o aviso `Lucro não inclui vendas do sistema antigo`.
6. Código morto `lib/services/stock_service.dart` e `lib/services/sale_service.dart` é removido.
7. Versão do app no corte: `1.1.0+2`.
8. `supabase/config.toml` usa as chaves novas: `[auth.email] enabled = true`, `[auth.sms] enabled = false` (sem `enable_signup` nessas seções); `auth.enable_signup = false` permanece.

## Global Constraints

- Textos de interface em pt-BR; nada de `!` onde validação explícita for possível.
- Nunca imprimir, copiar ou versionar conteúdo de `.env*`, `android/key.properties`, keystores, `lib/data/db.json`, `db*.json`.
- Não alterar `CONTEXTO-CODEX.md` nem `MEMORY.md` (anotações do usuário).
- Commits em Conventional Commits pt-BR, sem linhas de atribuição; antes de cada commit, `git config user.email` deve ser `kauaamado5@gmail.com`. Sem push.
- Verificação final: `dart format --output=none --set-exit-if-changed lib test tool`, `flutter analyze`, `flutter test -j 1`, `git diff --check` — todos verdes.

## Review Focus

- Venda antiga cujo item/parcela só tem o link Isar (sem `vendaLocalId`) precisa continuar aparecendo com itens e parcelas após a Task 3. → teste na Task 3.
- Venda à vista sem parcelas não pode gerar consulta extra (era o gargalo). → teste de volume na Task 3.
- `.env` com linha comentada contendo `=` também é segredo (comentário não impede empacotamento). → teste na Task 1.
- Mês só com vendas legadas: lucro 0 com aviso, não "lucro = total". → teste na Task 5.
- Build de desenvolvimento sem `key.properties` não pode quebrar. → verificação na Task 2.

---

### Task 1: Credenciais fora do `.env` empacotado

**Files:**
- Modify: `.env` (remover as linhas `#DEV_LOGIN_EMAIL=` e `#DEV_LOGIN_PASSWORD=` e a linha `#CREDENCIAIS`), Create: `.env.dev-login` (recebe essas linhas, sem `#`)
- Modify: `.gitignore` (adicionar `.env.*` no bloco `# Secrets`, mantendo `!.env.migration.example` depois dele)
- Test: `test/env_asset_test.dart`

- [ ] **Step 1:** Mover as linhas sem exibir conteúdo: `grep -E '^#(DEV_LOGIN_EMAIL|DEV_LOGIN_PASSWORD)=' .env | sed 's/^#//' > .env.dev-login && chmod 600 .env.dev-login && sed -i -E '/^#(CREDENCIAIS|DEV_LOGIN_EMAIL|DEV_LOGIN_PASSWORD)/d' .env`. Expected: `grep -c DEV_LOGIN .env` → `0`; `wc -l < .env.dev-login` → `2`.
- [ ] **Step 2: Teste** `test/env_asset_test.dart`, `test('o .env empacotado só contém as chaves públicas do app')`: se `File('.env')` não existir, retorna; senão, para cada linha não vazia: `expect(line.startsWith('#') && line.contains('='), isFalse)` e, se não começar com `#`, a chave (antes de `=`) deve estar em `{'SUPABASE_URL', 'SUPABASE_ANON_KEY'}`. As mensagens de falha citam só o nome da chave, nunca o valor.
- [ ] **Step 3:** Run `flutter test -j 1 test/env_asset_test.dart` → PASS. `git check-ignore -v .env.dev-login .env.migration.prod` → ambos ignorados; `git check-ignore .env.migration.example` → sem saída.
- [ ] **Step 4: Commit** `.gitignore` e `test/env_asset_test.dart`: `fix(seguranca): impede credenciais no .env empacotado`.
- [ ] **Step 5 (usuário):** trocar a senha do usuário de login do Dev no painel e atualizar `.env.dev-login`.

### Task 2: Assinatura de release e `applicationId` definitivo

**Files:**
- Modify: `android/app/build.gradle.kts` (bloco `defaultConfig.applicationId`, `signingConfigs`, `buildTypes.release`)
- Modify: `.gitignore` (adicionar `android/key.properties`, `*.jks`, `*.keystore`)
- Create: `docs/runbooks/release-android.md`

**Interfaces:**
- Produces: `android/key.properties` (fora do Git) com `storeFile`, `storePassword`, `keyAlias`, `keyPassword`.

- [ ] **Step 1:** `applicationId = "br.com.venstoque"` (manter `namespace` atual). Ler `rootProject.file("key.properties")` com `java.util.Properties`; se existir, criar `signingConfigs.create("release")` com os 4 campos e usá-lo em `release`; senão, `release` usa `signingConfigs.getByName("debug")`.
- [ ] **Step 2:** `docs/runbooks/release-android.md` (pt-BR): comando `keytool -genkeypair -v -keystore ~/venstoque-backups/venstoque-release.jks -keyalg RSA -keysize 2048 -validity 10000 -alias venstoque`; modelo de `android/key.properties` com valores fictícios; aviso de que perder a keystore impede atualizar o app (backup em 2 lugares); comando de build `flutter build apk --release`; conferência `apksigner verify --print-certs build/app/outputs/flutter-apk/app-release.apk`.
- [ ] **Step 3:** Sem `key.properties`, run `flutter build apk --release` → `✓ Built ...app-release.apk`. Run `git check-ignore -v android/key.properties` → ignorado.
- [ ] **Step 4: Commit** `build(android): define id do app e assinatura de release`.
- [ ] **Step 5 (usuário):** gerar a keystore e o `android/key.properties` seguindo o runbook.

### Task 3: `SaleProvider` sem consultas por venda

**Files:**
- Modify: `lib/providers/sale_provider.dart:426-512` (`_refreshSales`) e `:525-528` (`_loadCustomerFallback`)
- Test: `test/sale_provider_test.dart`

- [ ] **Step 1: Testes que falham** em `test/sale_provider_test.dart`, reaproveitando o setup Isar do arquivo:
  - `'mantém itens e parcelas ligados só por link Isar'`: grava venda + item + parcela com `vendaLocalId = null`, só com `item.venda`/`parcela.venda` salvos; após refresh, a venda tem 1 item e 1 parcela.
  - `'carrega 1000 vendas à vista sem consultas por venda'`: grava 1000 vendas à vista com 1 item cada (`vendaLocalId` preenchido) e nenhuma parcela; mede `Stopwatch` do primeiro refresh completo; `expect(provider.sales, hasLength(1000))` e `expect(elapsed.inMilliseconds, lessThan(3000))`.
- [ ] **Step 2:** Run `flutter test -j 1 test/sale_provider_test.dart`. Expected: o teste de volume falha por tempo (ou fica lento); o de link passa (comportamento atual) — registrar os tempos.
- [ ] **Step 3:** Em `_refreshSales`: remover as consultas dentro do loop (`itemVendaLocals...venda(...)`, `parcelaLocals...venda(...)`). Antes do loop, carregar em lote os órfãos: `itemVendaLocals.filter().empresaIdEqualTo(_empresaId).vendaLocalIdIsNull().findAll()` e o mesmo para parcelas; para cada órfão, `await x.venda.load()` e indexar por `x.venda.value?.id`. Cliente: usar `_loadCustomerFallback` só quando `sale.clienteLocalId == null`. Produto: `item.produto.load()` só quando `item.produtoLocalId == null`.
- [ ] **Step 4:** Run `flutter test -j 1 test/sale_provider_test.dart test/sale_history_screen_test.dart test/sync_worker_test.dart` → PASS; registrar o novo tempo do teste de volume.
- [ ] **Step 5: Commit** `perf(vendas): recarrega vendas sem consultas por venda`.

### Task 4: Suíte verde (custo médio + testes do export)

**Files:**
- Modify: `test/produto_provider_test.dart:138` (expectativa), commit junto `lib/providers/stock_provider.dart` (custo médio já feito pelo usuário)
- Modify: `test/legacy_migration_core_test.dart:366-380`, `test/legacy_sales_audit_core_test.dart:133-160`

- [ ] **Step 1:** Em `'registra entrada atualizando estoque e preços localmente'`, trocar `expect(updated.precoCusto, 12)` pelo custo médio ponderado dos valores do próprio teste (`closeTo(11.25, 0.0001)`), com comentário mostrando a conta.
- [ ] **Step 2:** Teste do export em `legacy_migration_core_test`: manter o `return` quando o arquivo não existe; calcular o SHA-256 do arquivo (`package:crypto`); sempre checar os invariantes `plan.itens.length == plan.vendas.length`, `plan.parcelas.length <= plan.vendas.length`, `plan.clientes.isNotEmpty`, `plan.produtos.isNotEmpty`; se o hash estiver em `const _expectedByHash = {'706c96af79da59dc27d2a8945ebc8b423ac9d610a04ad9dad64ccc9758b77c9c': {...}}`, checar também as contagens dessa entrada (obtidas rodando o plano uma vez sobre o arquivo atual).
- [ ] **Step 3:** Mesmo padrão em `legacy_sales_audit_core_test` `'confirma a assinatura e os totais do arquivo legado local'`: invariantes `legacy_id_unique_count == sales_count`, `total_cents == received_cents + balance_cents`; mesmo mapa `hash → valores` (entrada do hash `706c96af…77c9c` com os totais atuais).
- [ ] **Step 4:** Run `flutter test -j 1` → todos passam (anotar total).
- [ ] **Step 5: Commit** `test: fixa custo médio e desacopla testes do export legado` (inclui `lib/providers/stock_provider.dart` e `test/produto_provider_test.dart`).

### Task 5: Lucro sem vendas legadas

**Files:**
- Modify: `lib/providers/sale_provider.dart:~550-560` (mapa de histórico: adicionar `'legacy_id': snapshot.sale.legacyId`)
- Modify: `lib/screens/sales/sale_history_screen.dart:150-240` (`profit` 0 para venda com `legacy_id`; `totals[mes]['legado'] = 1` quando houver)
- Test: `test/sale_history_screen_test.dart`

- [ ] **Step 1: Teste que falha** `'não calcula lucro de vendas do sistema antigo'`: um mês com uma venda à vista de R$ 100,00 com `legacy_id: 7` e custo 0 → o card do mês mostra lucro `R$ 0,00` e o texto `Lucro não inclui vendas do sistema antigo`; outro mês só com venda nova continua igual ao teste existente.
- [ ] **Step 2:** Run → FAIL. **Step 3:** implementar. **Step 4:** Run `flutter test -j 1 test/sale_history_screen_test.dart test/sale_provider_test.dart` → PASS.
- [ ] **Step 5: Commit** `fix(historico): não calcula lucro de vendas legadas`.

### Task 6: Limpeza, versão e config do Supabase

**Files:**
- Delete: `lib/services/stock_service.dart`, `lib/services/sale_service.dart`
- Modify: `pubspec.yaml` (`version: 1.1.0+2`)
- Modify: `supabase/config.toml` (`[auth.email]`: trocar `enable_signup = true` por `enabled = true`; `[auth.sms]`: trocar `enable_signup = false` por `enabled = false`)

- [ ] **Step 1:** `grep -rn "StockService\|SaleService" lib test` → só as definições; apagar os dois arquivos; `flutter analyze` → sem erros.
- [ ] **Step 2:** Versão `1.1.0+2`.
- [ ] **Step 3:** Config: aplicar a troca; run `supabase config diff --remote` (Dev) e `supabase config diff --remote=xssqoimebokpzfeqsrek` (produção) → `total: 0` nos dois e nenhum aviso `deprecated`. Se o diff não for 0, desfazer a troca e registrar no relatório.
- [ ] **Step 4:** Verificação final completa (Global Constraints) → tudo verde.
- [ ] **Step 5: Commit** `chore: remove serviços mortos, versão 1.1.0 e chaves novas do Supabase`.
- [ ] **Step 6 (usuário):** com o celular no 4G, desinstalar o app, instalar o APK novo apontando para o Dev, fazer login e cronometrar a primeira sincronização; relatar o tempo.
