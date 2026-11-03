# Runbook de portabilidade do Venstoque

Objetivo: permitir sair do Supabase no futuro sem perder dados. Este documento
explica o que já é Postgres puro, o que é específico do Supabase, como gerar
backups portáveis e como restaurá-los num Postgres comum.

Todos os valores de exemplo são fictícios.

## O que é Postgres puro

- Tabelas de domínio no schema `public`: `empresas`, `clientes`, `produtos`,
  `vendas`, `itens_venda`, `parcelas` (e `estoque`), com seus dados,
  constraints, índices e triggers.
- Schema privado `app_private`: change log do Sync V2, mutations idempotentes e
  catálogo bruto legado (origem e registros).
- Funções PL/pgSQL das RPCs (`create_sale_graph`, `sync_apply_stock_batch`,
  bootstrap/pull/histórico por cursor).
- Os dados em si (`COPY`/CSV) são totalmente portáveis.

## O que é específico do Supabase

- `auth.users` e demais tabelas do schema `auth`: o hash de senha é bcrypt
  (`encrypted_password`), portável como dado, mas o fluxo de login (GoTrue)
  precisa ser substituído por outro provedor ou pelo GoTrue auto-hospedado.
- Policies RLS usam `auth.jwt()->'app_metadata'->>'empresa_id'` e `auth.uid()`.
  Essas funções existem só no Supabase; fora dele é preciso recriá-las (por
  exemplo, lendo claims de `current_setting('request.jwt.claims', true)`) ou
  reescrever as policies para o novo mecanismo de autenticação.
- Roles `anon`, `authenticated`, `service_role` e `authenticator`, usados pelos
  grants e pelas policies.
- Extensões gerenciadas (`pgsodium`, `pg_graphql`, `supabase_vault`,
  `pg_net` etc.), que não existem num Postgres comum.
- PostgREST: o app chama tabelas e RPCs via API REST. Fora do Supabase é preciso
  PostgREST próprio ou uma API nova.
- `supabase_flutter` no app: Auth, PostgREST e RPCs passam por ele. Trocar de
  backend exige reescrever `SupabaseService`, os gateways e o `SyncService`.

## Como fazer backup

Pré-requisitos: Supabase CLI instalado e um arquivo env fora do repositório com
`SUPABASE_DB_URL` (string de conexão Postgres, diferente de `SUPABASE_URL` do
app), por exemplo `SUPABASE_DB_URL=postgresql://usuario:senha@host:5432/postgres`.

```sh
tool/backup_supabase.sh ~/venstoque-backup.env "$HOME/venstoque-backups"
(cd "$HOME/venstoque-backups/<AAAA-MM-DD_HHMMSS>" && sha256sum -c SHA256SUMS)
```

O script recusa destino dentro do repositório, usa `umask 077`, nunca exibe a
URL e gera quatro arquivos e `SHA256SUMS`: `roles.sql`, `schema.sql` (`public` e
`app_private`), `data.sql` (dados de `public` e `app_private`) e `auth_data.sql`
(dados do schema `auth`, incluindo `auth.users` com hashes bcrypt: sensível).
Os quatro arquivos devem aparecer como `OK`.

Observações:

- Confirme as flags com `supabase db dump --help` antes do primeiro uso.
- A URL é passada ao CLI por `--db-url`, portanto fica visível na lista de
  processos da máquina durante a execução; rode em máquina de confiança.
- O backup contém dados pessoais e hashes de senha: guarde em local cifrado e
  nunca o coloque no Git.
- Status: a execução real do script e a verificação dos checksums ainda não
  foram ensaiadas neste ambiente (Supabase CLI ausente).

## Como restaurar num Postgres comum

Status: **ainda não ensaiado neste ambiente**. Procedimento previsto:

```sh
docker run --rm -d --name pg-restore -e POSTGRES_PASSWORD=x -p 55432:5432 postgres:17
PSQL="psql postgresql://postgres:x@localhost:55432/postgres"
cd <pasta-do-backup>
$PSQL -f roles.sql
$PSQL -f schema.sql
$PSQL -f data.sql
# auth_data.sql somente ao restaurar no Supabase ou após recriar o schema auth:
# $PSQL -f auth_data.sql
$PSQL -c "select count(*) from public.vendas"
```

Ordem obrigatória: roles, schema, dados. O `auth_data.sql` não é aplicado num
Postgres comum, pois o schema `auth` não existe lá. Compare a contagem com a de produção
(`vendas`, `clientes`, `produtos`, `parcelas`).

Erros esperados e como contornar:

- Extensões ausentes (`pgsodium`, `pg_graphql`, `supabase_vault`, `pg_net`):
  ignore os erros de `CREATE EXTENSION`; nada do domínio depende delas.
- Roles `anon`, `authenticated`, `service_role`: crie roles vazios antes do
  schema, por exemplo `create role anon nologin;` (idem os demais).
- Funções do schema `auth` (`auth.jwt()`, `auth.uid()`) inexistentes: as
  policies RLS e algumas funções falharão. Crie versões próprias, lendo
  `request.jwt.claims`, ou reescreva as policies.
- Os dados de `auth` ficam em `auth_data.sql`, separado: num Postgres comum
  basta não aplicá-lo (restaura-se só `public` e `app_private`) e tratar
  usuários à parte. Ele contém hashes bcrypt; proteja-o como segredo.
- Use `psql -v ON_ERROR_STOP=0` (padrão) e revise os erros: apenas os acima são
  aceitáveis; qualquer erro em tabelas de domínio deve ser investigado.

## Como exportar CSV por tabela

Para um tenant específico, no `psql`:

```sql
\copy (select * from public.clientes where empresa_id = '00000000-0000-0000-0000-000000000000') to 'clientes.csv' csv header
\copy (select * from public.produtos where empresa_id = '00000000-0000-0000-0000-000000000000') to 'produtos.csv' csv header
\copy (select * from public.vendas where empresa_id = '00000000-0000-0000-0000-000000000000') to 'vendas.csv' csv header
\copy (select * from public.itens_venda where empresa_id = '00000000-0000-0000-0000-000000000000') to 'itens_venda.csv' csv header
\copy (select * from public.parcelas where empresa_id = '00000000-0000-0000-0000-000000000000') to 'parcelas.csv' csv header
```

Se alguma tabela não tiver `empresa_id` direto, filtre por join com a tabela
pai. Os CSVs contêm dados pessoais; guarde-os fora do repositório.

## Frequência

- Obrigatório antes do corte do legado.
- Depois, semanalmente, além de um backup antes de qualquer migration remota.
- A cada restauração de ensaio, registre a data e o resultado neste runbook.
