# Roteiro do corte do app legado

Este roteiro leva do último uso do app antigo até a liberação do login no
Venstoque novo, com a importação do export final no projeto de produção
**Venstoque App**. Use somente os placeholders abaixo; nunca registre
referências reais, chaves ou dados de clientes neste arquivo.

- `<UUID-da-empresa>`: `empresa_id` da empresa em produção.
- `<ref-producao>`: ref do projeto Venstoque App (mostrado por `Projeto:`).
- `<hash>`: SHA-256 do export final.
- Arquivos de ambiente: `.env.migration` (Dev) e `.env.migration.prod`
  (produção), ambos locais e ignorados pelo Git, com `SUPABASE_URL` e
  `SUPABASE_SERVICE_ROLE_KEY`. Nunca os imprima nem faça commit.

## 1. Pré-corte

- [ ] 1.1 Tasks 0 a 7 do plano concluídas e mescladas.
- [ ] 1.2 Ensaio geral no Dev aprovado (seção 8) e, se possível, ensaio local
      (seção 9).
- [ ] 1.3 Venstoque App verificado **somente em modo leitura**:
  - migrations aplicadas iguais às 4 locais em `supabase/migrations/`:
    `20260805110000_snapshot_existing_domain`,
    `20260805120000_add_sync_v2_backend`,
    `20260806015327_sync_v2_stock_history`,
    `20260819224334_add_legacy_sales_raw_catalog`;
  - a empresa existe;
  - o usuário do pai tem `app_metadata.empresa_id` (nunca `user_metadata`);
  - o tenant está vazio (clientes, produtos, vendas, itens, parcelas);
  - advisors sem alertas críticos.
- [ ] 1.4 Qualquer migration em produção só com autorização explícita, no
      momento, e depois de validada no Dev.
- [ ] 1.5 Dia e horário do corte combinados com o pai.

## 2. Congelamento do app antigo

- [ ] 2.1 O pai para de usar o app antigo no dia combinado.
- [ ] 2.2 Confirmar que ninguém mais lança vendas ou entradas até o fim do
      corte.

## 3. Export final e hash

- [ ] 3.1 Gerar o export final e salvá-lo como o `--input` (por exemplo
      `lib/data/db.json`; ignorado pelo Git).
- [ ] 3.2 Calcular e anotar o hash:

```sh
sha256sum lib/data/db.json
```

## 4. Auditoria

- [ ] 4.1 Rodar a auditoria:

```sh
dart run tool/audit_legacy_sales.dart --empresa-id <UUID-da-empresa> \
  --input lib/data/db.json --env .env.migration.prod
```

  No dia do corte a auditoria roda **somente leitura** contra a produção.
  **Não** use `--catalog-raw`.

- [ ] 4.2 As anotações são reaproveitadas por `record_sha256`; revisar em
      `lib/data/audit/REVISAO_MANUAL.md` apenas as vendas **novas ou
      alteradas**.
- [ ] 4.3 Não prosseguir com ambiguidades pendentes.

## 5. Backup pré-corte do Venstoque App

- [ ] 5.1 Gerar o backup em diretório fora do repositório (detalhes em
      `docs/runbooks/portabilidade.md`):

```sh
tool/backup_supabase.sh <arquivo-env-com-SUPABASE_DB_URL> <diretório-fora-do-repo>
```

- [ ] 5.2 Conferir `roles.sql`, `schema.sql`, `data.sql`, `auth_data.sql` e
      `SHA256SUMS`. Este é o ponto de restauração do corte.
- [ ] 5.3 Verificar a integridade (esperado: 4 linhas `OK`):

```sh
(cd <pasta-do-backup> && sha256sum -c SHA256SUMS)
```

## 6. Importação

- [ ] 6.1 Simulação (não escreve):

```sh
dart run tool/migrate_legacy.dart --empresa-id <UUID-da-empresa> \
  --input lib/data/db.json --env .env.migration.prod --dry-run
```

- [ ] 6.2 Aplicação. Confira que `Projeto:` e `SHA-256:` impressos antes de
      escrever batem com `<ref-producao>` e `<hash>`:

```sh
dart run tool/migrate_legacy.dart --empresa-id <UUID-da-empresa> \
  --input lib/data/db.json --env .env.migration.prod --apply \
  --require-empty --confirm-project <ref-producao> --confirm-sha256 <hash>
```

- [ ] 6.3 Guardar o relatório (`build/legacy_migration_report.json`, com
      `source_sha256` e `project_ref`). Não o publique nem faça commit.

## 7. Conferência e liberação

- [ ] 7.1 Gerar o relatório do corte:

```sh
dart run tool/cutover_report.dart --empresa-id <UUID-da-empresa> \
  --input lib/data/db.json --env .env.migration.prod --output build/cutover
```

  Gera `build/cutover/totais.json` e `build/cutover/saldos_clientes.csv`
  (separador `;`; abre no LibreOffice ou Excel). As saídas antigas são apagadas no início,
  antes de qualquer chamada remota. Códigos de saída: 0 confere, 1 divergência
  (relatório gravado), 2 erro de uso (argumentos/ambiente), 3 relatório não
  gerado (falha ao ler o Supabase ou dado remoto inválido; nenhum arquivo é
  deixado). Com 2 ou 3, não há relatório: não libere.
- [ ] 7.2 Esperado: `CONFERE`. Com `DIVERGENTE`, não libere; vá à seção 10.
- [ ] 7.3 O pai confere o CSV de saldos por cliente com o caderno/app antigo.
- [ ] 7.4 Após a aprovação do pai, liberar o login do app novo.
- [ ] 7.5 Lembretes: o estoque começa zerado (produtos legados ficam
      `ativo=false`, categoria "Histórico legado"). Se o celular já foi usado
      contra o Dev, reinstalar o app ou limpar os dados dele.

## 8. Ensaio geral no Dev (projeto Venstoque Dev)

Mesma sequência das seções 3 a 7, com `.env.migration`,
`--confirm-project lztaijxiywgsgazyhtiq` e a empresa do Dev. Para repetir o
ensaio, esvazie o tenant do Dev:

```sh
dart run tool/reset_legacy_tenant.dart --empresa-id <UUID-da-empresa> \
  --env .env.migration --confirm-project lztaijxiywgsgazyhtiq
```

Esse reset só aceita o ref do Dev e `local`; **recusa produção**. Atenção:
qualquer URL `localhost`/`127.0.0.1` é tratada como `local`; nunca rode o reset
por um túnel SSH apontando para a produção.

## 9. Ensaio local (pendente)

Pendente: exige o Supabase CLI e Docker, ainda não instalados no ambiente.
Depois de instalar:

- [ ] 9.1 `supabase start` e `supabase db reset --local` (aplica as
      migrations e `supabase/seed.sql`, que cria a empresa
      `00000000-0000-4000-8000-0000000000e1`, "Empresa de Ensaio").
      O seed está habilitado em `supabase/config.toml`; rodadas de pgTAP
      ainda podem usar `--no-seed`.
- [ ] 9.2 Criar um env local com `SUPABASE_URL=http://127.0.0.1:54321` e a
      chave de serviço local exibida por `supabase status`.
- [ ] 9.3 `migrate_legacy.dart --dry-run` e depois:

```sh
dart run tool/migrate_legacy.dart --empresa-id 00000000-0000-4000-8000-0000000000e1 \
  --input lib/data/db.json --env <env-local> --apply \
  --require-empty --confirm-project local --confirm-sha256 <hash>
```

      em seguida `cutover_report.dart`. Esperado: `CONFERE`, código 0.
- [ ] 9.4 Repetir o `--apply` **sem** `--require-empty`. Esperado: todos os
      `inserted` em zero.
- [ ] 9.5 `reset_legacy_tenant.dart --confirm-project local` e repetir 9.3.
      Esperado: mesmo resultado (ensaio repetível).

## 10. Em caso de falha

Se o corte for abortado, o app antigo continua sendo a fonte de verdade: o pai
segue usando-o até uma nova data.

a) **Importação interrompida** (rede, queda): rode o mesmo `--apply` de novo
   **sem** `--require-empty` (retomada estrita). Ele completa as linhas que
   faltam ou aborta por conflito (`Conflito em <tabela> já migrado
   (legacy_id N).`) antes de escrever qualquer coisa. O relatório de falha
   também traz `source_sha256` e `project_ref`.

b) **Conflito ou divergência após a retomada**: o tenant de produção foi
   verificado **vazio** antes do corte (seção 1 e backup), então a recuperação
   é remover as linhas importadas deste tenant. O
   `reset_legacy_tenant.dart` recusa produção por desenho. Em vez dele,
   **somente com autorização explícita do usuário naquele momento**, execute
   no SQL Editor do Venstoque App, em uma única transação, apagando por
   `empresa_id` nesta ordem:

```sql
begin;
do $$
declare v_empresa uuid := '<UUID-da-empresa>';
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
select 'parcelas' t, count(*) from public.parcelas where empresa_id = '<UUID-da-empresa>'
union all select 'itens_venda', count(*) from public.itens_venda where empresa_id = '<UUID-da-empresa>'
union all select 'vendas', count(*) from public.vendas where empresa_id = '<UUID-da-empresa>'
union all select 'produtos', count(*) from public.produtos where empresa_id = '<UUID-da-empresa>'
union all select 'clientes', count(*) from public.clientes where empresa_id = '<UUID-da-empresa>';
rollback; -- 1ª execução: pré-visualização (tudo deve ser 0, e nada é gravado)
```

   O SQL Editor executa o script inteiro de uma vez, então não há como pausar
   para conferir antes de confirmar. Por isso: rode **uma vez** como está
   (pré-visualização, termina em `rollback`) e confirme que todas as contagens
   são 0. Depois rode **de novo** trocando o `rollback;` final por `commit;`,
   somente com autorização explícita do usuário naquele momento.

   Depois, refaça a partir do passo 6.1, com `--require-empty`.

c) **Último recurso, restaurar o backup no Supabase**: isso **não foi
   ensaiado** e **não é coberto** por `docs/runbooks/portabilidade.md` (que
   trata de um Postgres comum). Exige uma decisão conjunta com o usuário; o
   ponto de partida é a pasta do backup pré-corte (seção 5).

Não libere o login enquanto o resultado não for `CONFERE` e aprovado pelo pai.
