# Corte do app legado para o Venstoque — Design

Data: 2026-11-03. Status: seções 1 e 2 aprovadas em conversa; seções 3, 4 e 5
derivadas das decisões da conversa e pendentes de revisão nesta spec.

## Entendimento

- O Venstoque substituirá o app antigo usado pelo pai do usuário para vendas,
  clientes e contas a receber.
- **Corte único**: em uma data combinada o pai para de lançar no app antigo,
  é feito o export final, a importação e a conferência; depois disso o app
  antigo não é mais usado.
- **Estoque começa do zero** após o corte. O histórico legado serve só como
  histórico: produtos legados permanecem `ativo = false`, categoria
  `Histórico legado`, e não aparecem no estoque nem na nova venda (já
  garantido por `StockProvider` e `SaleProvider`).
- **Destino**: projeto Supabase de produção já existente, **Venstoque App**.
  O projeto **Venstoque Dev** (`lztaijxiywgsgazyhtiq`) e o Supabase local servem
  para ensaios e podem ser zerados.
- **Conferência**: totais gerais automáticos e, em seguida, conferência manual
  pelo pai da lista de clientes com saldo em aberto.
- **Válvula de escape**: capacidade de sair do Supabase no futuro (portabilidade
  dos dados para outro Postgres ou serviço).

Fora de escopo: convivência entre os dois apps, voltar ao app antigo, RPC de
importação atômica, unificação do catálogo legado, KPIs do dashboard e remoção
de `StockService`/`SaleService` mortos (tarefa separada).

## 1. Pré-requisitos

1. Privacidade no Git: tirar do índice `lib/data/audit/REVISAO_MANUAL.md` e
   `lib/data/audit/legacy_llm_annotations.json` (mantendo-os no disco);
   ignorar `db*.json` em qualquer pasta. Se o repositório no GitHub for público,
   o usuário decide entre reescrever o histórico (`git filter-repo` +
   force-push) ou torná-lo privado. Nenhuma ação destrutiva sem autorização
   explícita.
2. Venstoque App em modo somente leitura: migrations aplicadas iguais às 4
   locais; empresa existente; usuário do pai com `app_metadata.empresa_id`;
   tenant vazio; advisors sem alertas críticos. Migration faltante só é
   aplicada com autorização explícita.
3. Credenciais separadas por ambiente: `.env.migration` (Dev) e
   `.env.migration.prod` (produção), ambos ignorados pelo Git.
4. O diff não commitado de `tool/legacy_migration_core.dart` que remove as
   checagens de conflito é revertido. As mudanças de custo médio em
   `StockProvider` e no teste permanecem.

## 2. Ensaio repetível e endurecimento do script

- Ensaio principal no Supabase local (`supabase db reset --local` com seed de
  empresa de teste); ensaio geral no Dev.
- `tool/reset_legacy_tenant.dart` apaga parcelas → itens → vendas → produtos →
  clientes de um `empresa_id` e recusa rodar se o ref do projeto não estiver na
  lista de refs de ensaio (`lztaijxiywgsgazyhtiq`, `local`).
- `tool/migrate_legacy.dart`:
  - checagens estritas restauradas; registro existente divergente gera erro com
    `legacy_id` e tabela;
  - venda remota existente cujo cliente não é resolvido gera erro;
  - `--require-empty`: aborta se o tenant tiver qualquer cliente, produto ou
    venda;
  - `--confirm-project <ref>`: obrigatório com `--apply`; o ref é extraído de
    `SUPABASE_URL` (ou `local` para `127.0.0.1`/`localhost`) e deve coincidir;
  - `--confirm-sha256 <hash>`: obrigatório com `--apply`; o SHA-256 do arquivo de
    entrada deve coincidir e é gravado no relatório.
- Anotações de auditoria passam a valer por registro: `record_sha256` deve
  coincidir; `source_sha256` divergente deixa de invalidar a anotação. Vendas
  cujo registro mudou entre exports perdem a anotação e voltam para revisão.

## 3. Relatório de conferência

- `tool/cutover_report.dart` (CLI) + `tool/cutover_report_core.dart` (lógica
  pura e testável), somente leitura.
- Esperado (do export via `buildLegacyMigrationPlan`) × remoto (tenant):
  quantidade de clientes, vendas, itens e parcelas; soma de `valor_total` em
  centavos; total a receber = soma das parcelas `pendente` em centavos.
  Registros remotos com `deleted_at` não nulo são ignorados.
- Saldo por cliente: para cada cliente com saldo esperado ou remoto maior que
  zero, uma linha com `legacy_id`, nome, saldo esperado, saldo no Venstoque e
  `confere` (`sim`/`nao`).
- Saídas privadas em `build/cutover/`: `totais.json` e
  `saldos_clientes.csv` (separador `;`, valores `1234,56`, UTF-8 com BOM para
  abrir no Excel/LibreOffice). Códigos de saída: 0 se tudo confere, 1 se houver
  divergência (relatório gravado), 2 para erro de uso (argumentos/ambiente) e
  3 quando o relatório não é gerado (falha ao ler o Supabase ou dado remoto
  inválido). Saídas antigas (`totais.json` e `saldos_clientes.csv`) são
  apagadas no início, antes de qualquer chamada remota, e cada arquivo é
  gravado em `.tmp` e renomeado.

## 4. Roteiro do dia do corte

`docs/runbooks/corte-legado.md` com: checklist pré-corte (seções 1–2 concluídas,
ensaio geral no Dev aprovado), congelamento do app antigo, export final,
`sha256sum`, auditoria e revisão das novas ambiguidades, backup do Venstoque App
(seção 5), `--dry-run`, `--apply --require-empty --confirm-project
--confirm-sha256`, relatório de conferência, conferência manual pelo pai,
liberação do login. Plano de falha: falha no `--apply` → `reset_legacy_tenant`
não é permitido em produção; usa-se retomada (rodar de novo, reconciliação
estrita) ou, se houver divergência, restauração do backup pré-corte.

## 5. Válvula de escape (portabilidade)

- `tool/backup_supabase.sh <env-file> <destino>` executa `supabase db dump`
  três vezes (roles, schema, data, incluindo o schema `auth`) para um diretório
  datado **fora do repositório**, e grava `SHA256SUMS`.
- `docs/runbooks/portabilidade.md`: o que é Postgres puro (tabelas de domínio,
  constraints, `app_private` de change log); o que é específico do Supabase
  (`auth.users` e hashes bcrypt, `auth.jwt()`/`auth.uid()` nas policies,
  PostgREST/RPCs chamados pelo app, Supabase Auth no Flutter); e o passo a passo
  para restaurar o dump num Postgres comum e exportar CSV por tabela com
  `\copy`.
- Backup é executado antes do corte e é recomendado semanalmente depois.
