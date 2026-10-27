# Venstoque

Aplicativo Flutter, em português do Brasil, para gestão de clientes, produtos,
estoque, vendas e contas a receber. A aplicação segue uma arquitetura
offline-first: a interface trabalha com o banco local Isar e o `SyncService`
sincroniza os dados com o Supabase.

## Funcionalidades

- Dashboard com resumo mensal, contas a receber e distribuição do estoque.
- Cadastro e gerenciamento local de clientes e produtos.
- Registro offline de vendas, itens e parcelas em uma transação atômica.
- Atualização de estoque durante vendas e entradas de produtos.
- Histórico de vendas e visão financeira por cliente.
- Controle de parcelas, pagamentos parciais e quitação de compras.
- Abertura de conversas e envio de recibos pelo WhatsApp.
- Autenticação por e-mail e senha com restauração da sessão.
- Isolamento dos dados por empresa.
- Sincronização automática no início, ao retornar ao aplicativo e sob demanda.
- Indicador visual de sincronização e pull-to-refresh nas telas principais.
- Outbox local durável, cursores de sincronização e reconciliação de conflitos.
- Histórico remoto paginado para períodos anteriores ao histórico local.

## Arquitetura

O fluxo principal é:

```text
Screen/Widget -> Provider -> Isar -> SyncService -> Supabase
```

- A UI lê e grava exclusivamente no Isar por meio dos providers.
- O Isar mantém IDs locais autoincrementais e os UUIDs remotos em
  `supabaseId`.
- Alterações pendentes são preservadas localmente quando a rede falha.
- O push respeita a ordem clientes, produtos, vendas, itens e parcelas.
- O pull considera o Supabase a fonte da verdade para registros sem alterações
  locais pendentes.
- O tenant é obtido de `currentUser.appMetadata['empresa_id']`.
- `SyncStateLocal` guarda o cursor, o cutoff e a fase do bootstrap.
- `SyncMutationLocal` funciona como outbox persistente com `operationId`,
  payload, versão base e tentativas.
- `SyncWorker` executa migração e pruning do Isar em isolate usando apenas dados
  serializáveis.
- `SessionCoordinator` tenta sincronizar pendências antes de limpar o tenant no
  logout.

O suporte offline atual é destinado a Android, iOS e desktop. A execução web
não faz parte do escopo da camada Isar nesta versão.

O bootstrap prepara o banco local quando ainda não há clientes ou produtos. O
`SyncController` também agenda uma sincronização após o primeiro frame e no
retorno ao foreground depois de 60 segundos desde a última tentativa. O botão
de sincronização e o pull-to-refresh continuam disponíveis para execução manual.

## Backend Sync V2

As migrations em `supabase/migrations/` definem o backend do Sync V2:

- `20260805110000_snapshot_existing_domain.sql` documenta o schema de domínio;
- `20260805120000_add_sync_v2_backend.sql` adiciona versionamento, change log,
  outbox remota, RLS, cursores e RPCs de sincronização;
- `20260806015327_sync_v2_stock_history.sql` adiciona operações de estoque e
  histórico remoto por período.

O fluxo de venda usa `create_sale_graph` para inserir venda, itens e parcelas e
baixar estoque na mesma transação PostgreSQL. Movimentos de estoque usam
`sync_apply_stock_batch`. As RPCs validam o tenant em
`auth.jwt()->'app_metadata'->>'empresa_id'`; não use `user_metadata` para
autorização.

Para validar as migrations em um banco local com Supabase CLI e Docker:

```sh
supabase db reset --local --no-seed
supabase test db
supabase db advisors --local
```

Não aplique migrations ou mutações contra produção. O ambiente Dev deve ser
validado antes de qualquer promoção.

## Tecnologias principais

- Flutter e Dart.
- Provider com `ChangeNotifier`.
- Isar Community 3.3.2.
- Supabase Auth e PostgREST.
- Material 3, `intl`, `fl_chart`, `google_fonts` e `url_launcher`.

## Pré-requisitos

- Flutter compatível com Dart `>=3.0.0 <4.0.0`.
- Projeto Supabase de desenvolvimento configurado.
- Usuário cadastrado no Supabase Auth.
- Android, iOS ou desktop para testar a persistência local.

## Configuração do Supabase

O banco remoto deve possuir as seguintes tabelas:

- `empresas`: `id`, `nome_fantasia`.
- `clientes`: `id`, `empresa_id`, `nome`, `celular`, `referencia`,
  `observacoes`, `ativo`, `legacy_id`.
- `produtos`: `id`, `empresa_id`, `nome`, `categoria`, `fornecedor`,
  `preco_custo`, `valor_venda`, `quantidade_estoque`, `ativo`.
- `vendas`: `id`, `empresa_id`, `cliente_id`, `data_venda`, `valor_total`,
  `valor_entrada`, `desconto`, `tipo_pagamento`, `observacoes`, `legacy_id`.
- `itens_venda`: `id`, `venda_id`, `produto_id`, `quantidade`,
  `preco_unitario`, `custo_unitario`.
- `parcelas`: `id`, `empresa_id`, `venda_id`, `numero_parcela`, `valor`,
  `data_vencimento`, `data_pagamento`, `status`.

As políticas RLS devem permitir somente o acesso aos registros da empresa do
usuário autenticado. Configure o UUID da empresa em `app_metadata`, usando uma
operação administrativa do Supabase:

```json
{
  "empresa_id": "00000000-0000-4000-8000-000000000000"
}
```

Não use `user_metadata` para autorizar o tenant, pois esse conteúdo pode ser
alterado pelo próprio usuário. A chave anônima no aplicativo também não
substitui políticas RLS adequadas.

## Migração de dados legados

O importador em `tool/migrate_legacy.dart` serve apenas para trazer o export
legado ao ambiente de desenvolvimento. Ele usa uma chave `service_role` fora do
aplicativo, valida os dados antes de escrever e pode ser retomado após falhas.

1. Copie `.env.migration.example` para `.env.migration` e preencha as
   credenciais do projeto de desenvolvimento. Nunca use a chave de produção.
2. Execute a validação, sem escrita:

```sh
dart run tool/migrate_legacy.dart \
  --empresa-id 00000000-0000-4000-8000-000000000000 \
  --dry-run
```

3. Revise `build/legacy_migration_report.json`. Somente então execute o mesmo
   comando com `--apply` no lugar de `--dry-run`.

O arquivo de dados e a chave de migração são ignorados pelo Git. Não execute a
migração enquanto o aplicativo estiver sincronizando o mesmo tenant.

Para auditar o export antes de qualquer correção, use
`tool/audit_legacy_sales.dart`. A auditoria compara a projeção normalizada com o
snapshot remoto, reconstrói pagamentos em centavos e grava relatórios privados
sem escrever no Supabase por padrão. Ambiguidades sem evidência ficam para
revisão humana.

O catálogo bruto só pode ser enviado com `--catalog-raw` e
`--confirm-sha256 <hash-exato>`. A migration correspondente mantém os dados no
schema privado `app_private` e exige credencial administrativa fora do app.

## Variáveis de ambiente

Crie um arquivo `.env` na raiz do projeto:

```dotenv
SUPABASE_URL=https://SEU-PROJETO.supabase.co
SUPABASE_ANON_KEY=SUA_CHAVE_ANONIMA
```

O `.env` é ignorado pelo Git. Nunca adicione ao repositório a URL real, a chave
anônima, a chave `service_role`, senhas ou outras credenciais.

## Instalação e execução

```sh
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter run
```

Se o projeto estiver sendo executado com FVM, prefixe os comandos Flutter com
`fvm`, por exemplo: `fvm flutter run`.

O comando do `build_runner` deve ser repetido sempre que uma collection do Isar
for alterada.

## Verificação

```sh
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test -j 1
```

Para alterações que envolvam `tool/` ou migrations, inclua também:

```sh
dart format --output=none --set-exit-if-changed lib test tool
supabase test db
supabase db advisors --local
git diff --check
```

Para uma prova manual completa:

1. Entre com um usuário que tenha `app_metadata.empresa_id` válido.
2. Crie clientes, produtos e uma venda com a internet desligada.
3. Confirme que os dados aparecem imediatamente nas telas.
4. Restabeleça a internet e execute a sincronização pelo indicador da AppBar.
5. Confira os UUIDs e relacionamentos no Supabase e no Isar Inspector.
6. Reinicie o aplicativo e confirme a restauração da sessão e dos dados.

Não execute testes de mutação ou reconciliação contra produção.

## Documentação de agentes

- `AGENTS.md`: regras de trabalho e arquitetura confirmada pelo código.
- `CONTEXTO-CODEX.md`: contexto operacional desta retomada.
- `MEMORY.md`: memória de longo prazo e estado observado em 27/10/2026.
- `context.md`: referência técnica resumida; partes antigas devem ser
  confirmadas no código antes de serem usadas.

## Estrutura do projeto

- `lib/models/local/`: collections e schemas do Isar.
- `lib/models/`: DTOs utilizados pela UI e relatórios de sincronização.
- `lib/providers/`: estado, regras de negócio locais, autenticação e
  sincronização.
- `lib/services/`: abertura do Isar, autenticação e comunicação com Supabase.
- `lib/screens/`: telas agrupadas por domínio.
- `lib/widgets/`: componentes visuais reutilizáveis.
- `lib/utils/`: cores, formatadores, busca e feedback de sincronização.
- `test/`: testes de models, providers, autenticação, navegação e widgets.

## Segurança e dados

- Não faça commit do `.env` ou de credenciais.
- Não use uma chave `service_role` dentro do aplicativo.
- Mantenha o RLS habilitado e validado em todas as tabelas remotas.
- Dados locais pendentes não devem ser apagados durante uma falha de sync.
- Migrações e testes de carga devem usar o ambiente Supabase de desenvolvimento.
