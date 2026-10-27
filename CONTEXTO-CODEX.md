# Contexto do Codex — Venstoque

Última atualização: 2026-10-27.

Este arquivo preserva o contexto operacional deste chat para uma futura sessão
do Codex. O conteúdo foi consolidado em `AGENTS.md`, que é a referência
operacional principal; mantenha este arquivo como snapshot histórico separado.
As informações de estado são uma fotografia e devem ser conferidas novamente
antes de alterações ou operações externas.

## Situação do usuário e do trabalho

- O usuário ficou aproximadamente dois meses sem mexer no projeto e retomou o
  trabalho em 27/10/2026.
- O pedido desta retomada foi verificar o estado do projeto e preservar o
  contexto para evitar perda após compactação do modelo.
- `MEMORY.md` também existe na raiz com uma memória operacional mais detalhada.
  Este arquivo é a versão separada do contexto desta conversa.

## Repositório no último levantamento

- Caminho: `/home/kwamado/Development/Projects/Flutter/Venstoque`.
- Branch: `main`.
- HEAD: `f9a85e43699e4e0b1a24649d4a95c0a1498fe330`.
- HEAD e `origin/main` estavam alinhados no levantamento.
- Último commit: `feat: implementa Sync V2 e previsão mensal` (06/08/2026).
- O handoff antigo apontava `1d56e3b`; ele foi superado pelo commit acima.

### Worktree observado

Existiam alterações locais que pertencem ao trabalho do usuário e devem ser
preservadas:

- modificados: `.gitignore`, `pubspec.yaml`, `pubspec.lock`;
- novos: `DESIGN.md`, `DESIGN-FAV.md`;
- nova migration e teste SQL de catálogo bruto;
- ferramentas e testes de auditoria de vendas e pagamentos;
- `MEMORY.md` criado nesta retomada.

Não havia alterações staged. Não descartar, resetar ou formatar em massa esses
arquivos sem revisar seu conteúdo e sua finalidade.

O worktree também possui, localmente e ignorados pelo Git, `.env`,
`.env.migration` e `lib/data/db.json`. Seus conteúdos não devem ser expostos,
impressos, commitados ou incluídos em relatórios.

## Arquitetura confirmada pelo código atual

- Aplicativo Flutter em português do Brasil, Material 3, tema escuro.
- Supabase Auth com login por e-mail e senha.
- `AuthGate` resolve `app_metadata.empresa_id` por `TenantResolver`.
- Isar Community é a persistência local usada pela UI.
- Fluxo principal: tela → provider → Isar → `SyncService` → Supabase.
- Providers principais: clientes, estoque, vendas, autenticação e sincronização.
- Collections locais incluem clientes, produtos, vendas, itens, parcelas,
  estado de sincronização, mutations da outbox e conflitos.
- `SyncMutationLocal` guarda `operationId`, entidade, operação, payload,
  versão base, tentativas e estado.
- `SyncWorker` usa isolate para migração/pruning; somente strings, números e
  mapas serializáveis atravessam o isolate.
- `SessionCoordinator` tenta esvaziar mutations pendentes antes do logout,
  solicita confirmação quando necessário e limpa os dados locais do tenant.
- Vendas locais são gravadas em transação Isar.
- O bootstrap atual chama `SyncController.start()`, que agenda sincronização
  após o primeiro frame e no retorno ao foreground após intervalo de 60 segundos.
- `BootstrapGate` também inicia sincronização quando ainda não existem clientes
  ou produtos locais.
- Histórico recente fica local; o histórico remoto é consultado por página.
- A camada Isar não tem suporte web no escopo atual.

## Backend confirmado no código e nas migrations commitadas

Migrations presentes no HEAD:

- `supabase/migrations/20260805110000_snapshot_existing_domain.sql`;
- `supabase/migrations/20260805120000_add_sync_v2_backend.sql`;
- `supabase/migrations/20260806015327_sync_v2_stock_history.sql`.

O backend Sync V2 contém, entre outros elementos:

- `row_version`, `updated_at` e `deleted_at` nas entidades principais;
- `empresa_id` derivado e validado para `itens_venda`;
- change log e mutations no schema privado `app_private`;
- bootstrap e pull paginados por cursor;
- histórico remoto paginado;
- `sync_apply_batch` com idempotência por `operation_id`;
- `create_sale_graph` para venda, itens, parcelas e baixa atômica de estoque;
- `sync_apply_stock_batch` para movimentos de estoque;
- RLS e autorização por `auth.jwt()->'app_metadata'->>'empresa_id'`;
- exigência de `auth.uid()` nas RPCs de tenant.

O app chama, entre outras, as RPCs `sync_apply_batch`,
`sync_apply_stock_batch`, `create_sale_graph`, `sync_history_period_page` e
`sync_history_page`.

## Projeto Supabase

- O vínculo local apontava para o projeto **Venstoque Dev**.
- Ref observada em `supabase/.temp/linked-project.json`:
  `lztaijxiywgsgazyhtiq`.
- Esse vínculo local não confirma o estado atual do banco remoto.
- A migration de catálogo legado ainda não foi confirmada como aplicada no
  remoto.
- Não aplicar DDL ou migrations remotas sem autorização explícita do usuário.
- Para qualquer tarefa Supabase, ler e seguir a skill oficial do Supabase e
  verificar os comandos do CLI com `--help` antes de usá-los.
- Não usar produção para testes de mutação. Usar o ambiente Dev ou banco local.

## Trabalho local ainda não consolidado

Arquivos relacionados à auditoria do legado:

- `tool/audit_legacy_sales.dart`;
- `tool/legacy_sales_audit_core.dart`;
- `tool/legacy_payment_audit_core.dart`;
- `test/legacy_sales_audit_core_test.dart`;
- `test/legacy_payment_audit_core_test.dart`;
- `supabase/migrations/20260819224334_add_legacy_sales_raw_catalog.sql`;
- `supabase/tests/database/legacy_sales_raw_catalog.test.sql`.

Esse trabalho:

- audita `lib/data/db.json` contra um snapshot remoto;
- preserva hashes, campos brutos e evidências para revisão;
- reconstrói pagamentos em centavos;
- bloqueia ambiguidades sem evidência suficiente;
- não escreve no Supabase por padrão;
- só permite catalogação bruta com `--catalog-raw` e
  `--confirm-sha256 <hash-exato>`;
- usa credencial administrativa em `.env.migration`, fora do app.

`DESIGN.md` e `DESIGN-FAV.md` são documentos exploratórios locais e não
representam telas já implementadas.

## Verificações anteriores

Em uma sessão anterior, antes da atualização deste arquivo, foram registrados:

- `flutter analyze`: sem problemas;
- suíte Flutter: 53 testes aprovados;
- pgTAP Sync V2: 35 testes aprovados;
- advisor local de segurança: nenhum problema novo;
- `git diff --check`: aprovado.

Esses resultados são históricos. Após alterações locais de auditoria e design,
executar novamente as verificações relevantes antes de concluir qualquer nova
mudança.

## Regras para a próxima sessão

1. Ler `AGENTS.md`, este arquivo e `MEMORY.md` antes de editar.
2. Conferir `git status`, `git diff` e os arquivos untracked.
3. Tratar o código real como fonte de verdade; `AGENTS.md` e `context.md` ainda
   contêm partes antigas da arquitetura.
4. Preservar todo trabalho local que não pertença claramente à tarefa atual.
5. Nunca imprimir ou copiar credenciais, chaves, URLs sensíveis ou dados de
   clientes/vendas do export legado.
6. Não criar commit, branch, push ou PR sem solicitação do usuário.
7. Para Supabase, validar schema remoto somente em leitura antes de propor DDL.
8. Qualquer migration remota precisa de autorização explícita e deve ser feita
   primeiro no ambiente Dev.
9. Ao mexer em Flutter/Dart, usar formatação, analyzer e testes proporcionais
   ao escopo; avisar sobre limitações do SDK ou do ambiente.

## Próximo passo recomendado

Revisar o worktree de auditoria legado, validar localmente a migration e os
testes de `legacy_sales_raw_catalog`, consultar em modo somente leitura o
histórico de migrations do projeto Venstoque Dev e só depois decidir se esse
trabalho deve ser commitado ou aplicado no Dev.

Nenhuma migration remota foi aplicada como parte da criação deste arquivo.
