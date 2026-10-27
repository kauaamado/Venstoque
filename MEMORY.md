# Memória do projeto Venstoque

Última atualização: 2026-10-27. Este arquivo é um ponto de retomada para agentes
de IA; os estados de Git, arquivos locais e ambiente remoto abaixo são uma
fotografia desta data e precisam ser conferidos novamente antes de agir.

## Como usar esta memória

- `AGENTS.md` contém as regras de trabalho, mas sua descrição de arquitetura
  está desatualizada: ainda diz que não existem Isar, autenticação, tenant ou
  sincronização offline. O código atual confirma que essas peças existem.
- Para comportamento implementado, priorize código em `lib/`, migrations e
  testes. `README.md` descreve a arquitetura offline-first mais recente;
  `context.md` é uma especificação inicial antiga.
- Separe sempre estado commitado, alterações no worktree, planos e estado do
  Supabase remoto. Não trate arquivos locais ainda sem commit como concluídos.
- Preserve alterações locais e dados legados. Nunca leia ou exponha valores de
  `.env`/`.env.migration`, nem inclua credenciais ou dados de `db.json` em logs,
  relatórios públicos ou Git.
- O usuário ficou cerca de dois meses sem trabalhar no projeto e voltou em
  2026-10-27. Reoriente a conversa a partir deste snapshot e confira novamente
  o estado antes de aplicar mudanças externas.

## Estado do repositório em 2026-10-27

- Diretório: `/home/kwamado/Development/Projects/Flutter/Venstoque`.
- Branch `main`, em `f9a85e43699e4e0b1a24649d4a95c0a1498fe330`, alinhada com
  `origin/main` na inspeção.
- Último commit: `feat: implementa Sync V2 e previsão mensal`, de 2026-08-06.
  O handoff anterior, que apontava `1d56e3b`, foi superado por este commit.
- Não havia mudanças staged. O worktree tinha:
  - modificados: `.gitignore`, `pubspec.yaml`, `pubspec.lock`;
  - novos: `DESIGN.md`, `DESIGN-FAV.md`, uma migration e teste SQL de catálogo
    bruto, ferramentas e testes de auditoria de vendas/pagamentos.
- Preserve esses arquivos locais. Não os descarte, sobrescreva ou formate em
  massa sem entender o trabalho que contêm.
- `pubspec.yaml` acrescenta `crypto: ^3.0.7`; o lockfile marca `crypto` como
  dependência direta de desenvolvimento. `.gitignore` passa a ignorar
  `/lib/data/audit/`.
- `DESIGN.md` e `DESIGN-FAV.md` são documentos exploratórios não commitados; não
  representam telas já implementadas.
- `.env`, `.env.migration` e `lib/data/db.json` existem localmente e são dados
  ignorados pelo Git. Sua presença foi verificada sem ler seus conteúdos.

## Arquitetura implementada

- App Flutter em português do Brasil, Material 3 escuro, package `venstoque`.
- Login por e-mail/senha via Supabase Auth. `AuthGate` resolve
  `app_metadata.empresa_id` por `TenantResolver`; cada tenant recebe providers
  e dados locais isolados.
- Fluxo principal: tela → provider → Isar local → `SyncService` → Supabase.
- Isar Community é a fonte de leitura/escrita da UI. Há collections locais
  para clientes, produtos, vendas, itens, parcelas e estado de sincronização.
- `SyncStateLocal` mantém fase/cursor do bootstrap, cutoff, geração e estado da
  última tentativa. `SyncMutationLocal` é a fila persistente (outbox), com
  `operationId`, payload, versão base, tentativas e estado. Conflitos ficam em
  `SyncConflictLocal`.
- `SyncWorker` executa migração/pruning do Isar em isolate; somente dados
  primitivos serializáveis atravessam a fronteira.
- O `SyncController.start()` é chamado no bootstrap e agenda sincronização
  depois do primeiro frame; ao voltar para foreground, sincroniza se passaram
  pelo menos 60 segundos desde a tentativa anterior. `BootstrapGate` também
  sincroniza quando ainda não há clientes ou produtos locais.
- Logout passa por `SessionCoordinator`: tenta sincronizar mutações pendentes,
  pede confirmação se ainda restarem e apaga os dados locais daquele tenant
  antes de concluir o logout.
- Vendas locais são gravadas em transação Isar. No remoto, `create_sale_graph`
  fornece o fluxo atômico do grafo venda/itens/parcelas/estoque; movimentos de
  estoque usam `sync_apply_stock_batch`.
- Histórico recente fica local. O worker pode podar vendas remotas já
  sincronizadas anteriores ao cutoff quando todas as parcelas estão pagas e
  sincronizadas; confirme o efeito sobre mutações associadas antes de mudar
  essa política. Histórico anterior é consultado paginado pela tela remota.
- A execução web não faz parte do escopo declarado para a persistência Isar.

## Backend e migrations

Migrations commitadas no `HEAD`:

- `20260805110000_snapshot_existing_domain.sql`;
- `20260805120000_add_sync_v2_backend.sql`;
- `20260806015327_sync_v2_stock_history.sql`.

Elas definem o schema de domínio, metadados `row_version`/`updated_at`/
`deleted_at`, tenant em itens, change log e mutations em `app_private`, RPCs de
bootstrap/pull/histórico, lotes idempotentes e venda atômica. A migration de
estoque/histórico acrescenta `sync_apply_stock_batch` e
`sync_history_period_page`. Autorização de tenant deve usar exclusivamente
`auth.jwt()->'app_metadata'->>'empresa_id'`, exigir `auth.uid()` e manter RLS.

O CLI local indicava vínculo com o projeto **Venstoque Dev**, ref
`lztaijxiywgsgazyhtiq`, em `supabase/.temp/linked-project.json`.
Isso só confirma o vínculo local; a tabela de migrations e o schema remoto não
foram consultados nesta inspeção. Não assuma que a migration local de catálogo
foi aplicada no remoto.

## Trabalho local de auditoria legado ainda sem commit

- `tool/audit_legacy_sales.dart` audita o export `lib/data/db.json` contra um
  snapshot remoto, gera relatórios locais e não escreve no Supabase por padrão.
- `tool/legacy_sales_audit_core.dart` compara a projeção normalizada das vendas
  antigas; `tool/legacy_payment_audit_core.dart` reconstrói pagamentos em
  centavos e registra ambiguidades para revisão humana. Anotações assistidas
  precisam ser vinculadas a hashes e evidências existentes na origem.
- `--catalog-raw` habilita uma escrita separada e exige
  `--confirm-sha256 <hash-exato>` igual ao hash do arquivo auditado. Antes disso,
  a ferramenta bloqueia divergências remotas. A credencial administrativa é
  lida de `.env.migration`, fora do app.
- `supabase/migrations/20260819224334_add_legacy_sales_raw_catalog.sql` e seu
  teste são untracked. O desenho guarda a origem e os registros brutos em
  `app_private`, valida SHA-256/tamanho/formato e concede acesso administrativo
  mínimo a `service_role`. Revisar migration, teste e ambiente antes de qualquer
  aplicação remota; a inspeção atual não confirma aplicação nem execução.
- Há testes novos em
  `test/legacy_sales_audit_core_test.dart`,
  `test/legacy_payment_audit_core_test.dart` e
  `supabase/tests/database/legacy_sales_raw_catalog.test.sql`. Eles existem no
  worktree; não foram executados durante a atualização desta memória.

## Próximos passos seguros para retomar

1. Conferir `git status`, `git diff` e os arquivos locais listados acima antes
   de editar qualquer coisa.
2. Confirmar com leitura protegida qual projeto e tenant estão configurados em
   `.env.migration`; nunca imprimir as chaves.
3. Verificar somente leitura o histórico de migrations do projeto Dev e
   comparar com os arquivos locais. A inspeção em 2026-10-27 não confirmou o
   estado remoto.
4. Revisar a migration/teste de catálogo e os relatórios da auditoria, mantendo
   qualquer correção de pagamentos sujeita à evidência e revisão humana.
5. Depois da revisão, executar as verificações do `AGENTS.md` e os testes
   Supabase locais disponíveis. Não usar produção para mutações.
6. Só então decidir se a migration do catálogo está pronta para o Dev; aplicar
   migrations remotas exige autorização explícita do usuário.

Na inspeção de 2026-10-27 não foram executados testes/análise. O executável
Supabase CLI usado numa sessão anterior já não estava em `/tmp` nem no `PATH`;
verificar disponibilidade e descobrir os comandos com `--help` ao retomar.
