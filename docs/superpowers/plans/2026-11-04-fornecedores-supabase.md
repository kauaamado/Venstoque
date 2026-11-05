# Fornecedores no Supabase — Plano de Implementação

> **Para agentes:** SUB-SKILL OBRIGATÓRIA: use superpowers:subagent-driven-development (recomendado) ou superpowers:executing-plans para executar este plano tarefa a tarefa. Os passos usam checkbox (`- [ ]`).

**Objetivo:** substituir as listas fixas de fornecedores (`register_product_screen.dart`, `register_entry_screen.dart`) por um catálogo por empresa, armazenado no Supabase e disponível offline via Isar, para o app poder ser distribuído a outros negócios.

**Arquitetura:** nova tabela `public.fornecedores` (RLS por `app_metadata.empresa_id`), com RPCs próprias de bootstrap e de lote (mesmo precedente de `sync_apply_stock_batch`, que não alterou as funções centrais do Sync V2). No app: collection Isar `FornecedorLocal`, `SupplierProvider`, mutations na outbox existente e novos estágios de push/pull no `SyncService`. `produtos.fornecedor` continua texto, sem FK.

**Tech Stack:** Flutter, `provider`, `isar_community` (+ `build_runner`), Supabase Postgres/RLS/RPC, pgTAP.

**Spec:** não há arquivo de spec. As decisões estão na seção **Decisões** abaixo.

## Decisões (confirmadas com o usuário em 2026-11-04)

- **Abordagem B:** tabela `fornecedores` com sync completo. A alternativa A (lista derivada dos produtos) foi descartada.
- **Só fornecedores.** Categorias ficam como follow-up com o mesmo molde.
- **RPCs dedicadas** (`sync_fornecedores_page`, `sync_apply_fornecedores_batch`) em vez de redefinir `sync_bootstrap_page`/`sync_apply_batch`. O corte de produção foi em 2026-11-04 e as funções centrais não devem ser reescritas.
- **Fora do change log.** Não há trigger `capture_sync_change` nem alteração do check de `app_private.sync_changes.entity`. Verificado em todo `lib/`: o pull é bootstrap paginado completo por entidade (`_fetchBootstrapRows`) e nenhum código Dart usa `sync_pull_changes` nem `sync_begin`; `changeCursor` existe só como campo em `SyncStateLocal`. Por isso instalações já inicializadas recebem `fornecedores` no próximo sync, sem reset. Se o pull incremental for adotado no futuro, a tabela precisará entrar no change log.
- **Seed por migration** a partir de `produtos`: um fornecedor por `(empresa_id, lower(btrim(fornecedor)))`. Nada de `empresa_id` fixo. Empresa nova começa vazia.
- **Renomear ou excluir fornecedor não altera `produtos.fornecedor`** (texto histórico). Propagar isso exige `fornecedor_id` e é follow-up.
- **Nomes duplicados (sem distinção de caixa) na mesma empresa** são mesclados no servidor: o insert devolve `status = 'success'` com o `record_id` e o `row_version` do registro ativo existente, em vez de erro.

## Global Constraints

- Textos de interface em pt-BR; usar `AppColors` e o tema escuro.
- Tabelas e colunas em `snake_case`; modelos Dart em `camelCase`; constante `AppTables` para a tabela, se o padrão existir para as outras.
- RLS copiada de `supabase/migrations/20261103190000_harden_domain_rls.sql`: `to authenticated`, `(select auth.uid()) is not null`, `(select auth.jwt())->'app_metadata'->>'empresa_id'`, `USING` e `WITH CHECK`. Nunca `user_metadata`.
- Funções novas: `security invoker`, `set search_path = pg_catalog`, `app_private.assert_tenant(p_empresa_id)` na primeira linha, `revoke execute ... from public, anon` e `grant execute ... to authenticated`.
- `SyncWorker` (isolate): só dados serializáveis. Este plano não o altera.
- Não aplicar migration no remoto, não criar branch e não fazer commit sem autorização do usuário. Os passos de commit abaixo só valem depois dela, e só com `git add` dos arquivos da própria tarefa. O worktree tem alterações do usuário (`CONTEXTO-CODEX.md`, `MEMORY.md`, `dashboard_screen.dart`, `test_supabase.sh`) que não podem entrar.
- Nunca imprimir `.env`, `.env.migration` ou `lib/data/db.json`.
- Verificação Dart: `dart format --output=none --set-exit-if-changed lib test tool`, `flutter analyze`, `flutter test -j 1`, `git diff --check`. `test/widget_test.dart` falha de forma preexistente. Se o projeto usa FVM, prefixar com `fvm`.
- Verificação SQL: `supabase db reset --local --no-seed`, `supabase test db`, `supabase db advisors --local`. Descobrir flags com `supabase --help`.

## Review Focus

Cada linha vira um teste na tarefa que a possui.

1. Dois aparelhos offline criam "Rasha" e "rasha " e depois sincronizam: nenhuma mutation fica travada e termina com um fornecedor ativo. (Tarefas 2 e 5)
2. Nome vazio ou só com espaços é rejeitado no servidor e no provider. (Tarefas 2 e 4)
3. Produto antigo cujo `fornecedor` não está no catálogo (ou foi excluído) continua mostrando e salvando o valor atual no dropdown de edição e na entrada de estoque. (Tarefa 6)
4. Excluir um fornecedor não altera nem remove produtos; a exclusão repetida é idempotente. (Tarefas 2 e 4)
5. Usuário da empresa B não lê, grava nem recebe fornecedores da empresa A, nem pelas RPCs. (Tarefa 2)

---

### Tarefa 1: Tabela `fornecedores` com RLS e seed

**Arquivos:**
- Criar: `supabase/migrations/20261104120000_add_fornecedores.sql`
- Teste: `supabase/tests/database/fornecedores.test.sql`

**Interfaces:**
- Produz: `public.fornecedores(id uuid pk default gen_random_uuid(), empresa_id uuid not null references public.empresas(id), nome text not null, created_at, updated_at, row_version bigint not null default 1, deleted_at timestamptz)`. Mesmas colunas de metadata e mesmo trigger `app_private.set_sync_metadata` das outras tabelas (ler o snapshot e a migration do Sync V2 para copiar tipos e defaults). A policy tem o nome `Isolar fornecedores por empresa`.
- Índices: unique `(empresa_id, lower(btrim(nome))) where deleted_at is null` e `(empresa_id, id)`.

- [ ] **Passo 1: escrever o teste pgTAP que falha.** Modelo: `supabase/tests/database/domain_rls_hardening.test.sql` (fixtures determinísticas com UUIDs fixos, duas empresas). Asserções:
  - `has_table('public','fornecedores')`.
  - Autenticado na empresa A: `select count(*)` só vê os da A.
  - Insert com `empresa_id` da B é rejeitado (`throws_ok ... '42501'`).
  - `anon` não lê.
  - Nome `'  '` viola o check (`23514`).
  - Segundo insert `'RASHA'` após `'Rasha'` ativo viola o unique (`23505`).
  - Update de `nome` incrementa `row_version` para 2.
  - **Seed:** a migration roda antes do teste, então o teste cria produtos em um bloco e re-executa o `insert ... select` do seed (copiado para o teste). Verifica que `'Rasha'`, `'rasha '` e `''` geram exatamente um fornecedor `'Rasha'` na empresa dona e que o `''` e o `NULL` são ignorados.
- [ ] **Passo 2: rodar e ver falhar.** `supabase db reset --local --no-seed && supabase test db`. Esperado: FAIL, `relation "public.fornecedores" does not exist`.
- [ ] **Passo 3: escrever a migration.** Ordem: `create table` com check `btrim(nome) <> ''`; `enable row level security`; policy; índices; trigger `before update` com `set_sync_metadata` (não criar trigger de change log); **seed**: `insert into public.fornecedores (empresa_id, nome) select p.empresa_id, min(btrim(p.fornecedor)) from public.produtos p where nullif(btrim(p.fornecedor),'') is not null and p.deleted_at is null group by p.empresa_id, lower(btrim(p.fornecedor))`. A seed vem depois dos índices.
- [ ] **Passo 4: rodar e ver passar.** Mesmo comando. Esperado: PASS e `supabase db advisors --local` sem alerta novo para `fornecedores`.
- [ ] **Passo 5: commit (quando autorizado).** `git add supabase/migrations/20261104120000_add_fornecedores.sql supabase/tests/database/fornecedores.test.sql` com a mensagem `feat(db): adiciona tabela fornecedores com RLS`.

### Tarefa 2: RPCs de bootstrap e de lote

**Arquivos:**
- Modificar: `supabase/migrations/20261104120000_add_fornecedores.sql` (o mesmo arquivo, ao final)
- Teste: `supabase/tests/database/fornecedores_sync.test.sql`

**Interfaces:**
- Produz `public.sync_fornecedores_page(p_empresa_id uuid, p_after_id uuid default null, p_limit integer default 200) returns table(record_id uuid, row_version bigint, snapshot jsonb)`. Só linhas com `deleted_at is null`, ordenadas por `id` com keyset (`id > coalesce(p_after_id, '0000…')`), limite entre 1 e 500, `stable`. O formato é igual ao de `sync_bootstrap_page`.
- Produz `public.sync_apply_fornecedores_batch(p_empresa_id uuid, p_commands jsonb) returns jsonb`.
  - Cada comando: `{operation_id, operation: 'insert'|'update'|'delete', record_id, base_row_version, data: {nome}}`.
  - Resposta: array de `{operation_id, status: 'success'|'error', code, message, record_id, row_version}`. Mesma forma de `sync_apply_batch` e `sync_apply_stock_batch` (ler a migration `20260806015327` e usar a tabela `app_private.sync_mutations` para idempotência por `operation_id`; `command_type` não tem check constraint e a chave primária é `(empresa_id, operation_id)`, então use o valor novo `'sync_fornecedores_batch'` sem alterar a tabela).
  - Máximo de 200 comandos, como o lote de estoque.

Regras:
- `insert` com nome ativo equivalente (`lower(btrim)`) devolve `success` com o `record_id` e o `row_version` do existente.
- `update` exige `base_row_version`; versão diferente ou registro ausente dá `code = '40001'`. Se o novo nome colidir com outro ativo, `code = '23505'` e mensagem em pt-BR.
- `delete` é soft delete, com a mesma semântica de `delete` de `produtos` (ausente ou já excluído devolve sucesso; `base_row_version` divergente dá `40001`).
- Nome vazio dá `22023`. Um erro em um comando não aborta os outros (subtransação por comando, como no lote de estoque).

- [ ] **Passo 1: escrever o teste que falha** (modelo: `supabase/tests/database/sync_v2_stock_history.test.sql`). Asserções:
  - insert devolve `success` com `row_version = 1` e a linha existe.
  - Reenviar o mesmo `operation_id` devolve o mesmo resultado, sem segunda linha.
  - **Review Focus 1:** dois comandos insert `'Rasha'` e `'rasha '` com `operation_id` diferentes dão duas respostas `success` com o mesmo `record_id` e `count(*) = 1`.
  - **Review Focus 2:** nome `'   '` dá `code = '22023'`.
  - update com `base_row_version` correto muda o nome e incrementa a versão; com versão velha dá `40001`.
  - **Review Focus 4:** delete é soft; delete repetido devolve `success`; os produtos da fixture permanecem intactos.
  - **Review Focus 5:** autenticado na empresa B chamando as duas RPCs com `p_empresa_id` da A falha em `app_private.assert_tenant`.
  - `sync_fornecedores_page` pagina com `p_limit = 1` sem repetir ou pular, e não devolve excluídos.
- [ ] **Passo 2: rodar e ver falhar.** Esperado: FAIL, funções inexistentes.
- [ ] **Passo 3: implementar as duas funções e os `revoke`/`grant`** conforme as Interfaces. O lote segue a estrutura de `sync_apply_stock_batch` (loop, subtransação, mensagem segura sem vazar SQL interno).
- [ ] **Passo 4: rodar e ver passar.** `supabase db reset --local --no-seed && supabase test db && supabase db advisors --local`.
- [ ] **Passo 5: commit (quando autorizado).** `feat(db): adiciona RPCs de sync de fornecedores`.

### Tarefa 3: Collection Isar `FornecedorLocal`

**Arquivos:**
- Criar: `lib/models/local/fornecedor_model.dart` e o gerado `fornecedor_model.g.dart`
- Modificar: `lib/services/local_database.dart` (lista `schemas`), `lib/services/session_coordinator.dart` (`_clearTenantData`, bloco `deleteAll`)
- Teste: `test/local_models_test.dart`, `test/local_database_test.dart` (e o teste existente do `SessionCoordinator`, se houver; caso contrário, um teste novo mínimo)

**Interfaces:**
- Produz `class FornecedorLocal` seguindo `ProdutoLocal`: `Id id; @Index() String? supabaseId; @Index() String? empresaId; int rowVersion = 0; String nome = ''; bool syncPending = false; bool pendingDelete = false;`. Acrescenta `@Index(caseSensitive: false) String nomeChave = ''`, mantido em minúsculas e sem espaços nas pontas, para detectar duplicatas locais.
- Produz `FornecedorLocalSchema` (gerado) e o acessor `isar.fornecedorLocals`. `SyncWorker` abre o Isar com `LocalDatabase.schemas` (`sync_worker.dart:61`), então não há outra lista de schemas para atualizar; conferir também os helpers em `test/support`.

- [ ] **Passo 1: escrever os testes que falham.** Persistir e reler um `FornecedorLocal`; `LocalDatabase.schemas` contém `FornecedorLocalSchema`; `_clearTenantData` apaga os fornecedores da empresa e preserva os de outra empresa.
- [ ] **Passo 2: rodar e ver falhar.** `flutter test test/local_models_test.dart test/local_database_test.dart -j 1`. Esperado: erro de compilação, símbolos inexistentes.
- [ ] **Passo 3: criar a collection e registrar.** Gerar o código com `dart run build_runner build --delete-conflicting-outputs`. Conferir no `git status` que só `fornecedor_model.g.dart` mudou entre os gerados. Registrar o schema em `LocalDatabase.schemas` e adicionar o `deleteAll` por `empresaId` em `_clearTenantData`.
- [ ] **Passo 4: rodar e ver passar** os mesmos testes, mais `flutter analyze`.
- [ ] **Passo 5: commit (quando autorizado).** `feat: adiciona collection local de fornecedores`.

### Tarefa 4: `SupplierProvider` e mutations na outbox

**Arquivos:**
- Criar: `lib/providers/supplier_provider.dart`
- Modificar: `lib/services/sync_mutation_queue.dart` (novo `queueFornecedor`)
- Teste: `test/supplier_provider_test.dart`

**Interfaces:**
- Consome: `FornecedorLocal` (Tarefa 3) e o padrão de `SyncMutationQueue.queueProduto` (entidade, `operationId`, `baseRowVersion`, `payloadJson`).
- Produz `SyncMutationQueue.queueFornecedor({required Isar isar, required String tenantId, required FornecedorLocal fornecedor, String? operation})`: entidade `'fornecedores'`, payload `{'nome': ...}`, operação inferida como em `queueProduto` (`insert`, `update` ou `delete`).
- Produz `class SupplierProvider with ChangeNotifier`:
  - construtor `SupplierProvider(Isar isar, {required String empresaId})` com o mesmo contrato de `StockProvider` (empresa vazia dá `ArgumentError`, `watchLazy`, `dispose`);
  - `List<String> get names` (nomes ativos, sem os `pendingDelete`, ordenados sem distinção de caixa);
  - `bool get isLoading`, `String? get errorMessage`;
  - `Future<String> add(String name)` devolve o nome canônico. Se já existir um equivalente (sem distinção de caixa), devolve o existente sem criar outro. Nome vazio lança `ArgumentError`;
  - `Future<void> rename(String oldName, String newName)`;
  - `Future<void> remove(String name)`.
  - Todas as escritas usam transação Isar e enfileiram a mutation na mesma transação, como `StockProvider`. As flags são restauradas em `finally`.

- [ ] **Passo 1: escrever os testes que falham** (modelo: `test/produto_provider_test.dart`, Isar em diretório temporário).
  - `add('Rasha')` cria 1 registro e 1 mutation `insert` na fila.
  - **Review Focus 1:** `add('rasha ')` depois de `add('Rasha')` devolve `'Rasha'` e mantém 1 registro e 1 mutation.
  - **Review Focus 2:** `add('   ')` lança `ArgumentError`.
  - `rename` enfileira `update` com `baseRowVersion` e rejeita colisão com outro nome.
  - `remove` de fornecedor que nunca sincronizou (`supabaseId == null`) apaga o registro local e a mutation `insert` enfileirada, sem criar `delete`. A fila fica vazia.
  - `add` seguido de `rename` antes do primeiro sync deixa uma só mutation `insert` com o nome novo (coalescência de `SyncMutationQueue._queue`), nunca dois inserts.
  - **Review Focus 4:** `remove` de fornecedor já sincronizado marca `pendingDelete` e enfileira `delete`; `names` deixa de listá-lo; um produto com aquele fornecedor segue intacto.
  - `names` não mistura empresas.
- [ ] **Passo 2: rodar e ver falhar.** `flutter test test/supplier_provider_test.dart -j 1`. Esperado: FAIL por símbolos inexistentes.
- [ ] **Passo 3: implementar** `queueFornecedor` e o `SupplierProvider` conforme as Interfaces.
- [ ] **Passo 4: rodar e ver passar**, mais `dart format` e `flutter analyze`.
- [ ] **Passo 5: commit (quando autorizado).** `feat: adiciona SupplierProvider com outbox`.

### Tarefa 5: Push e pull de fornecedores no `SyncService`

**Arquivos:**
- Modificar: `lib/services/sync_service.dart` (`_pushOutbox`, `_pushAll`, `_pullAll`, novo `_pullFornecedores`, `_reconcileFornecedores`)
- Teste: `test/sync_fornecedores_test.dart`. Se o `SyncService` não for testável com um client falso, extrair funções puras (top-level ou `@visibleForTesting`) e testar essas.

**Interfaces:**
- Consome: `FornecedorLocal`, `SyncMutationQueue.queueFornecedor` e as RPCs da Tarefa 2.
- Produz:
  - `_pushOutbox` exclui `entity == 'fornecedores'` do lote genérico `sync_apply_batch` (que não conhece a entidade) e **não** chama a nova RPC, para uma falha dela não interromper `_pushStockOutbox`, que roda no fim de `_pushOutbox`.
  - Novo `Future<void> _pushFornecedores()` num estágio próprio de `_pushAll`, `await _runStageSafely('push fornecedores', _pushFornecedores)`, logo após `push outbox` e antes de `push clientes`/`push produtos`. Ele lê as mutations `queued` de `fornecedores`, chama `sync_apply_fornecedores_batch` e trata o resultado com `_completeMutation`, `_recordConflict` (`40001`) e `_markMutationNeedsAttention` (demais códigos).
  - **`_completeMutation` ganha um ramo `mutation.entity == 'fornecedores'`**, no molde do ramo de `produtos`: para `delete`, apaga o `FornecedorLocal`; caso contrário define `supabaseId = remoteId ?? supabaseId`, `rowVersion`, `syncPending = false` e `pendingDelete = false`. Sem esse ramo o registro local nunca recebe `supabaseId` e o próximo pull cria um segundo `FornecedorLocal` para cada fornecedor.
  - `Future<Set<String>?> _pullFornecedores()`, no molde de `_pullProdutos`: usa `_fetchBootstrapRows`, que chama `sync_bootstrap_page`. Ela só aceita as entidades conhecidas, então generalizar `_fetchBootstrapRows` com um parâmetro `rpcName` ou uma entidade especial que chame `sync_fornecedores_page`. Não alterar `sync_bootstrap_page` no SQL.
  - O pull ignora registros locais com `syncPending` ou `pendingDelete`.
  - `_pullAll` inclui o estágio `pull fornecedores`, antes de produtos. `_reconcileFornecedores(Set<String> remoteIds)` remove os locais com `supabaseId` ausente do conjunto remoto e sem pendência.
  - Mutation `insert` concluída cujo `record_id` já pertence a outro `FornecedorLocal` local: apagar o duplicado e manter o mais antigo, sem deixar mutation presa.

- [ ] **Passo 1: escrever os testes que falham.**
  - Linha remota `{id, nome, row_version}` vira `FornecedorLocal` com `supabaseId`, `rowVersion` e `nomeChave` corretos.
  - Pull não sobrescreve registro com `syncPending`.
  - Reconciliação remove o que sumiu do servidor e preserva o pendente.
  - **Review Focus 1:** duas mutations `insert` ('Rasha' e 'rasha ') que o servidor responde com o mesmo `record_id` terminam `completed` e deixam 1 `FornecedorLocal`.
  - Mutations de fornecedor nunca vão no payload de `sync_apply_batch`.
  - Se a RPC de fornecedores falhar (rede ou função ainda não implantada), as mutations de estoque e as genéricas da mesma rodada ainda são enviadas, e o erro fica restrito ao estágio `push fornecedores`.
  - `_completeMutation` de um `insert` de fornecedor grava `supabaseId` e `rowVersion` no registro local, e o pull seguinte não cria duplicata.
- [ ] **Passo 2: rodar e ver falhar.** `flutter test test/sync_fornecedores_test.dart -j 1`.
- [ ] **Passo 3: implementar** conforme as Interfaces, mantendo a ordem de push (fornecedores antes de produtos) e o tratamento de erro por estágio (`_runStageSafely`, `_runPullStageSafely`).
- [ ] **Passo 4: rodar e ver passar**, mais `flutter test -j 1` completo para garantir que clientes, produtos e vendas não regrediram.
- [ ] **Passo 5: commit (quando autorizado).** `feat(sync): sincroniza fornecedores`.

### Tarefa 6: UI — dropdowns dinâmicos e cadastro inline

**Arquivos:**
- Modificar: `lib/main.dart` (registrar `ChangeNotifierProvider<SupplierProvider>` no escopo do tenant, junto de `StockProvider`), `lib/screens/stock/register_product_screen.dart` (remover `_defaultSuppliers`), `lib/screens/stock/register_entry_screen.dart` (remover `_suppliers`)
- Criar: `lib/widgets/supplier_dropdown.dart`
- Teste: `test/register_entry_screen_test.dart` (atualizar o provider falso e as asserções), `test/supplier_dropdown_test.dart`

**Interfaces:**
- Consome: `SupplierProvider.names` e `SupplierProvider.add`.
- Produz `SupplierDropdown({required String? value, required ValueChanged<String?> onChanged, String? Function(String?)? validator})`:
  - lê `context.watch<SupplierProvider>()`;
  - inclui `value` na lista quando ele não estiver no catálogo (substitui `_optionsIncluding` e corrige a perda do valor selecionado que hoje acontece em `register_entry_screen.dart:146`);
  - tem a última opção fixa **"Adicionar novo fornecedor…"**, que abre um diálogo com campo de texto, chama `add` e seleciona o nome devolvido;
  - rótulo `Fornecedor`; sem usar `BuildContext` após `await` sem `mounted`.
- Mantém a regra atual de obrigatoriedade do fornecedor, se existir na tela; lista vazia não bloqueia o formulário.

- [ ] **Passo 1: escrever os testes que falham.**
  - Com catálogo `['Alfa','Beta']` o dropdown lista as duas mais "Adicionar novo fornecedor…".
  - **Review Focus 3:** `value = 'Legado'` fora do catálogo continua selecionado e listado.
  - Escolher "Adicionar novo…" e digitar `'Gama'` chama `add` e seleciona `'Gama'`.
  - Catálogo vazio mostra só a opção de adicionar.
  - `RegisterEntryScreen` abre sem exceção usando `SupplierProvider` falso (mesmo padrão de `_FakeStockProvider`).
- [ ] **Passo 2: rodar e ver falhar.** `flutter test test/supplier_dropdown_test.dart test/register_entry_screen_test.dart -j 1`.
- [ ] **Passo 3: implementar** o widget, substituir os dois dropdowns, registrar o provider em `main.dart` e atualizar o teste existente de `RegisterEntryScreen`.
- [ ] **Passo 4: rodar e ver passar** os testes da tarefa, depois a verificação completa dos Global Constraints.
- [ ] **Passo 5: commit (quando autorizado).** `feat: usa catálogo de fornecedores do Supabase nos formulários`.

### Tarefa 7: Verificação final e entrega (sem escrita remota)

**Arquivos:** nenhum novo. Ajuste de documentação só se o usuário pedir.

- [ ] **Passo 1:** rodar a verificação SQL completa (`supabase db reset --local --no-seed`, `supabase test db`, `supabase db advisors --local`). Esperado: todos os testes pgTAP passam, incluindo os antigos, e nenhum advisor novo.
- [ ] **Passo 2:** rodar a verificação Dart completa dos Global Constraints. Esperado: tudo verde, exceto a falha preexistente de `test/widget_test.dart`. Reportar qualquer outra falha.
- [ ] **Passo 3:** `git status` e `git diff`. Confirmar que só os arquivos deste plano mudaram e que as alterações pré-existentes do usuário continuam intactas.
- [ ] **Passo 4 (ordem de implantação):** a migration precisa estar aplicada no ambiente antes de distribuir qualquer build que chame as novas RPCs. Enquanto isso não ocorrer, a função ausente deve falhar dentro do estágio `push fornecedores`/`pull fornecedores`, sem quebrar o resto do sync.
- [ ] **Passo 5 (gate manual):** pedir autorização explícita do usuário para aplicar a migration no projeto **Dev** (`lztaijxiywgsgazyhtiq`). Depois de aplicada, validar com um segundo aparelho ou usuário que o sync traz os fornecedores semeados. A aplicação em produção é uma decisão separada.

## Autoavaliação

- **Cobertura:** o objetivo (catálogo no Supabase, offline, por empresa) está nas Tarefas 1–6; seed e instalações já inicializadas, nas Decisões e na Tarefa 1; verificação e gate remoto, na Tarefa 7.
- **Consistência de tipos:** `FornecedorLocal`, `queueFornecedor`, `SupplierProvider.names/add/rename/remove` e as duas RPCs têm a mesma assinatura em todas as tarefas.
- **Follow-ups fora do escopo:** categorias dinâmicas; `fornecedor_id` com FK e propagação de renomear; tela de gestão de fornecedores; entrada no change log para pull incremental.
