-- Catálogo de fornecedores por empresa.
--
-- O pull do app é um bootstrap paginado completo por entidade, então a tabela
-- fica fora do change log (`app_private.sync_changes`). Se o pull incremental
-- for adotado, a tabela precisará entrar nele.

create table public.fornecedores (
  id uuid primary key default gen_random_uuid(),
  empresa_id uuid not null references public.empresas(id),
  nome varchar not null check (btrim(nome) <> ''),
  created_at timestamptz not null default now(),
  row_version bigint not null default 1,
  updated_at timestamptz not null default now(),
  deleted_at timestamptz
);

alter table public.fornecedores enable row level security;
revoke all on public.fornecedores from anon;

create policy "Isolar fornecedores por empresa"
on public.fornecedores
for all
to authenticated
using (
  (select auth.uid()) is not null
  and empresa_id = (((select auth.jwt())->'app_metadata'->>'empresa_id')::uuid)
)
with check (
  (select auth.uid()) is not null
  and empresa_id = (((select auth.jwt())->'app_metadata'->>'empresa_id')::uuid)
);

create unique index fornecedores_empresa_nome_ativo_idx
  on public.fornecedores (empresa_id, lower(btrim(nome)))
  where deleted_at is null;
create index fornecedores_empresa_id_id_idx
  on public.fornecedores (empresa_id, id);

create trigger fornecedores_sync_metadata
before update on public.fornecedores
for each row execute function app_private.set_sync_metadata();

-- Seed: um fornecedor por empresa e nome equivalente, a partir dos produtos.
insert into public.fornecedores (empresa_id, nome)
select p.empresa_id, min(btrim(p.fornecedor) collate "C")
from public.produtos p
where nullif(btrim(p.fornecedor), '') is not null
  and p.deleted_at is null
group by p.empresa_id, lower(btrim(p.fornecedor));

-- Bootstrap paginado (keyset por id), no mesmo formato de sync_bootstrap_page.
create function public.sync_fornecedores_page(
  p_empresa_id uuid,
  p_after_id uuid default null,
  p_limit integer default 200
)
returns table(record_id uuid, row_version bigint, snapshot jsonb)
language plpgsql
stable
security invoker
set search_path = pg_catalog
as $$
declare
  page_limit integer := greatest(1, least(coalesce(p_limit, 200), 500));
begin
  perform app_private.assert_tenant(p_empresa_id);

  return query
  select f.id, f.row_version, to_jsonb(f)
  from public.fornecedores f
  where f.empresa_id = p_empresa_id
    and f.deleted_at is null
    and f.id > coalesce(p_after_id, '00000000-0000-0000-0000-000000000000'::uuid)
  order by f.id
  limit page_limit;
end
$$;

-- Lote idempotente de comandos de fornecedores, no formato de
-- sync_apply_stock_batch. Cada comando roda em subtransação própria.
create function public.sync_apply_fornecedores_batch(
  p_empresa_id uuid,
  p_commands jsonb
)
returns jsonb
language plpgsql
security invoker
set search_path = pg_catalog
as $$
declare
  command_item jsonb;
  results jsonb := '[]'::jsonb;
  current_operation_id uuid;
  action_name text;
  target_id uuid;
  base_version bigint;
  new_name text;
  existing record;
  stored_command jsonb;
  stored_state text;
  stored_result jsonb;
  inserted_mutation boolean;
  resulting_version bigint;
  result_item jsonb;
  safe_message text;
begin
  perform app_private.assert_tenant(p_empresa_id);

  if jsonb_typeof(p_commands) <> 'array'
      or jsonb_array_length(p_commands) > 200 then
    raise exception 'Lote de fornecedores inválido ou maior que 200 comandos.'
      using errcode = '22023';
  end if;

  for command_item in
    select value from jsonb_array_elements(p_commands)
  loop
    begin
      inserted_mutation := false;
      current_operation_id := nullif(command_item->>'operation_id', '')::uuid;
      action_name := command_item->>'operation';
      target_id := nullif(command_item->>'record_id', '')::uuid;
      base_version := nullif(command_item->>'base_row_version', '')::bigint;
      new_name := nullif(btrim(command_item->'data'->>'nome'), '');

      if current_operation_id is null
          or action_name is null
          or action_name not in ('insert', 'update', 'delete') then
        raise exception 'Comando incompleto.' using errcode = '22023';
      end if;

      insert into app_private.sync_mutations (
        empresa_id, operation_id, command_type, command
      ) values (
        p_empresa_id, current_operation_id, 'sync_fornecedores_batch', command_item
      ) on conflict do nothing returning true into inserted_mutation;

      select sm.command, sm.state, sm.result
      into stored_command, stored_state, stored_result
      from app_private.sync_mutations sm
      where sm.empresa_id = p_empresa_id
        and sm.operation_id = current_operation_id
      for update;

      if not coalesce(inserted_mutation, false) then
        if stored_command is distinct from command_item then
          raise exception 'operation_id já utilizado por outro comando.'
            using errcode = 'P0409';
        end if;
        if stored_state = 'completed' and stored_result is not null then
          results := results || jsonb_build_array(stored_result);
          continue;
        end if;
        raise exception 'Operação idempotente ainda está em processamento.'
          using errcode = '55P03';
      end if;

      if action_name = 'insert' then
        if new_name is null then
          raise exception 'Nome do fornecedor obrigatório.' using errcode = '22023';
        end if;

        -- `on conflict` evita a corrida entre dois aparelhos enviando o mesmo
        -- nome: quem perde o índice único não recebe erro e adota o existente.
        insert into public.fornecedores (id, empresa_id, nome)
        values (coalesce(target_id, gen_random_uuid()), p_empresa_id, new_name)
        on conflict (empresa_id, (lower(btrim(nome)))) where deleted_at is null
        do nothing
        returning id, row_version into existing;

        if not found then
          select f.id, f.row_version
          into existing
          from public.fornecedores f
          where f.empresa_id = p_empresa_id
            and f.deleted_at is null
            and lower(btrim(f.nome)) = lower(new_name);
        end if;

        target_id := existing.id;
        resulting_version := existing.row_version;
      elsif action_name = 'update' then
        if target_id is null or base_version is null then
          raise exception 'ID e versão base são obrigatórios.' using errcode = '22023';
        end if;
        if new_name is null then
          raise exception 'Nome do fornecedor obrigatório.' using errcode = '22023';
        end if;
        if exists (
          select 1 from public.fornecedores f
          where f.empresa_id = p_empresa_id
            and f.deleted_at is null
            and f.id <> target_id
            and lower(btrim(f.nome)) = lower(new_name)
        ) then
          raise exception 'Já existe um fornecedor com este nome.'
            using errcode = '23505';
        end if;

        update public.fornecedores
        set nome = new_name
        where id = target_id
          and empresa_id = p_empresa_id
          and deleted_at is null
          and row_version = base_version
        returning row_version into resulting_version;

        if not found then
          raise exception 'Registro ausente ou versão conflitante.'
            using errcode = '40001';
        end if;
      else
        if target_id is null then
          raise exception 'ID do fornecedor obrigatório.' using errcode = '22023';
        end if;

        select f.row_version, f.deleted_at
        into existing
        from public.fornecedores f
        where f.id = target_id and f.empresa_id = p_empresa_id
        for update;

        if not found then
          resulting_version := null;
        elsif existing.deleted_at is not null then
          resulting_version := existing.row_version;
        else
          -- Em um catálogo de nomes, a exclusão vence: a versão base é ignorada.
          update public.fornecedores
          set deleted_at = now()
          where id = target_id and empresa_id = p_empresa_id
          returning row_version into resulting_version;
        end if;
      end if;

      result_item := jsonb_build_object(
        'operation_id', current_operation_id,
        'status', 'success',
        'record_id', target_id,
        'row_version', resulting_version
      );

      update app_private.sync_mutations sm
      set state = 'completed', result = result_item, updated_at = now()
      where sm.empresa_id = p_empresa_id and sm.operation_id = current_operation_id;

      results := results || jsonb_build_array(result_item);
    exception
      when others then
        safe_message := case sqlstate
          when '22023' then 'Dados ou comando inválidos.'
          when '22P02' then 'Dados ou identificador inválidos.'
          when '23505' then 'Já existe um fornecedor com este nome.'
          when '40001' then 'Registro ausente ou versão conflitante.'
          when '55P03' then 'Operação ainda em processamento.'
          when 'P0409' then 'operation_id já utilizado por outro comando.'
          else 'Comando de fornecedor rejeitado pelo banco.'
        end;

        results := results || jsonb_build_array(jsonb_build_object(
          'operation_id', command_item->>'operation_id',
          'status', 'error',
          'code', sqlstate,
          'message', safe_message
        ));
    end;
  end loop;

  return results;
end
$$;

revoke execute on function public.sync_fornecedores_page(uuid, uuid, integer)
from public, anon;
revoke execute on function public.sync_apply_fornecedores_batch(uuid, jsonb)
from public, anon;
grant execute on function public.sync_fornecedores_page(uuid, uuid, integer)
to authenticated;
grant execute on function public.sync_apply_fornecedores_batch(uuid, jsonb)
to authenticated;
