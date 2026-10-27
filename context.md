# Referência técnica do Venstoque

Este arquivo é uma referência resumida para pessoas e agentes. O código real,
as migrations e os testes têm precedência. Regras operacionais ficam em
`AGENTS.md`; o contexto da retomada fica em `CONTEXTO-CODEX.md` e `MEMORY.md`.

## Produto e arquitetura

Venstoque é um app Flutter em português do Brasil para clientes, produtos,
estoque, vendas e contas a receber.

```text
Tela/Widget -> Provider -> Isar local -> SyncService -> Supabase
```

- `AuthGate` exige sessão Supabase e resolve o tenant por
  `user.appMetadata['empresa_id']`.
- A UI usa providers para ler e gravar no Isar.
- Isar Community mantém dados locais, mutations da outbox e conflitos.
- O suporte offline da camada Isar cobre Android, iOS e desktop; web fica fora
  desse escopo.
- Material 3, tema escuro, orientação retrato e locale `pt_BR` são padrões do
  produto.

## Código por responsabilidade

- `lib/main.dart`: bootstrap, dotenv, Supabase, Isar, autenticação, providers e
  navegação.
- `lib/models/local/`: collections Isar e código gerado.
- `lib/models/`: DTOs e relatórios usados pela UI e pela sincronização.
- `lib/providers/`: clientes, estoque, vendas, autenticação e sync.
- `lib/services/`: banco local, sessão, vendas, estoque, `SyncService` e
  `SyncWorker`.
- `lib/screens/`: login, dashboard, clientes, estoque, vendas, recebíveis e
  histórico remoto.
- `lib/widgets/`: componentes visuais compartilhados.
- `lib/utils/`: cores, formatadores, busca e feedback.
- `supabase/migrations/`: schema, RPCs, RLS e funções do backend.
- `supabase/tests/database/`: testes pgTAP.
- `tool/`: migração e auditoria de dados legados.

## Estado local e sincronização

`SyncStateLocal` mantém fase do bootstrap, cursor de mudanças, cutoff, geração
e timestamps. `SyncMutationLocal` guarda `operationId`, entidade, operação,
IDs locais/remotos, payload, versão base, tentativas e estado.
`SyncConflictLocal` mantém os snapshots local e remoto e a resolução.

`SyncController.start()` agenda uma execução após o primeiro frame e outra no
retorno ao foreground quando passaram pelo menos 60 segundos. `BootstrapGate`
também tenta preparar o banco quando ainda não existem clientes ou produtos.
O botão da AppBar e o pull-to-refresh continuam oferecendo sincronização
manual.

`SyncWorker` usa isolate para migrar/prunar dados do Isar. Apenas strings,
números, IDs e mapas serializáveis atravessam o isolate. `SessionCoordinator`
tenta sincronizar mutations pendentes antes de limpar o tenant no logout.

## Modelo de domínio

Tabelas principais: `empresas`, `clientes`, `produtos`, `vendas`,
`itens_venda`, `parcelas`, `estoque` e objetos históricos.

- pagamentos: `a_vista`, `parcelado`, `fiado`;
- parcelas/vendas: `pendente`, `pago`;
- timestamps usam ISO 8601;
- `parcelas.data_vencimento` é `date` civil no PostgreSQL;
- valores vindos do Supabase devem ser convertidos defensivamente de `num`;
- `ItemVendaModel.produtoNome` é somente apresentação;
- não renomear colunas/tabelas/valores persistidos sem migration coordenada.

Vendas locais usam transação Isar. O backend Sync V2 usa
`create_sale_graph` para o grafo completo da venda e
`sync_apply_stock_batch` para movimentos de estoque.

## Backend Supabase

Migrations do Sync V2 presentes no repositório:

- `20260805110000_snapshot_existing_domain.sql`;
- `20260805120000_add_sync_v2_backend.sql`;
- `20260806015327_sync_v2_stock_history.sql`.

Elas fornecem `row_version`, `updated_at`, `deleted_at`, tenant em
`itens_venda`, change log, mutations, bootstrap/pull/histórico paginados,
idempotência, RLS e RPCs de venda/estoque. A autorização usa
`app_metadata.empresa_id` e `auth.uid()`; `user_metadata` não é autoridade.

O projeto local estava vinculado ao ambiente **Venstoque Dev** pela ref
`lztaijxiywgsgazyhtiq`. O vínculo não garante que o remoto esteja sincronizado
com os arquivos locais. Consulte o estado remoto em modo somente leitura antes
de propor ou aplicar uma migration.

## Dados legados

`tool/migrate_legacy.dart` importa o export no Dev e deve começar com
`--dry-run`. `tool/audit_legacy_sales.dart` compara `lib/data/db.json` com o
snapshot remoto e gera relatórios privados sem escrita por padrão.

`tool/legacy_sales_audit_core.dart` valida a projeção normalizada.
`tool/legacy_payment_audit_core.dart` reconstrói parcelas em centavos e envia
ambiguidades para revisão humana. Anotações assistidas devem conter hashes e
evidências que existam na origem.

`20260819224334_add_legacy_sales_raw_catalog.sql` e o teste correspondente
estavam no worktree sem confirmação de aplicação remota. A catalogação bruta
exige `--catalog-raw` e `--confirm-sha256 <hash-exato>`, além de credencial
administrativa fora do aplicativo.

## Configuração e verificação

`.env` deve conter `SUPABASE_URL` e `SUPABASE_ANON_KEY`. `.env` e
`.env.migration` são locais; nunca commitá-los ou expor as chaves.

```sh
flutter pub get
dart run build_runner build --delete-conflicting-outputs
dart format --output=none --set-exit-if-changed lib test tool
flutter analyze
flutter test -j 1
```

Para migrations locais, com Supabase CLI e Docker:

```sh
supabase db reset --local --no-seed
supabase test db
supabase db advisors --local
```

Não testar mutações contra produção. Consulte `AGENTS.md` para as regras
completas de segurança, Git, dependências e entrega.
