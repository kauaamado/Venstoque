-- Categorias dinâmicas e vínculo de produtos com os catálogos.
--
-- 1) Catálogo `categorias`, no mesmo molde de `fornecedores` (RLS, RPCs de
--    bootstrap e de lote, seed a partir de `produtos`).
-- 2) `produtos.fornecedor_id` e `produtos.categoria_id` (FK). O texto
--    `fornecedor`/`categoria` continua sendo o que os clientes enviam; um
--    trigger resolve o ID pelo nome e outro propaga renomeações do catálogo
--    para o texto dos produtos, sem alterar `sync_apply_batch`.

create table public.categorias (
  id uuid primary key default gen_random_uuid(),
  empresa_id uuid not null references public.empresas(id),
  nome varchar not null check (btrim(nome) <> ''),
  created_at timestamptz not null default now(),
  row_version bigint not null default 1,
  updated_at timestamptz not null default now(),
  deleted_at timestamptz
);

alter table public.categorias enable row level security;
revoke all on public.categorias from anon;

create policy "Isolar categorias por empresa"
on public.categorias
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

create unique index categorias_empresa_nome_ativo_idx
  on public.categorias (empresa_id, lower(btrim(nome)))
  where deleted_at is null;
create index categorias_empresa_id_id_idx
  on public.categorias (empresa_id, id);

create trigger categorias_sync_metadata
before update on public.categorias
for each row execute function app_private.set_sync_metadata();

-- Seed: uma categoria por empresa e nome equivalente, a partir dos produtos.
insert into public.categorias (empresa_id, nome)
select p.empresa_id, min(btrim(p.categoria) collate "C")
from public.produtos p
where nullif(btrim(p.categoria), '') is not null
  and p.deleted_at is null
group by p.empresa_id, lower(btrim(p.categoria));

-- Bootstrap paginado (keyset por id), no mesmo formato de sync_bootstrap_page.
create function public.sync_categorias_page(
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
  from public.categorias f
  where f.empresa_id = p_empresa_id
    and f.deleted_at is null
    and f.id > coalesce(p_after_id, '00000000-0000-0000-0000-000000000000'::uuid)
  order by f.id
  limit page_limit;
end
$$;

-- Lote idempotente de comandos de categorias, no formato de
-- sync_apply_stock_batch. Cada comando roda em subtransação própria.
create function public.sync_apply_categorias_batch(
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
    raise exception 'Lote de categorias inválido ou maior que 200 comandos.'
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
        p_empresa_id, current_operation_id, 'sync_categorias_batch', command_item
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
          raise exception 'Nome da categoria obrigatório.' using errcode = '22023';
        end if;

        -- `on conflict` evita a corrida entre dois aparelhos enviando o mesmo
        -- nome: quem perde o índice único não recebe erro e adota o existente.
        insert into public.categorias (id, empresa_id, nome)
        values (coalesce(target_id, gen_random_uuid()), p_empresa_id, new_name)
        on conflict (empresa_id, (lower(btrim(nome)))) where deleted_at is null
        do nothing
        returning id, row_version into existing;

        if not found then
          select f.id, f.row_version
          into existing
          from public.categorias f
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
          raise exception 'Nome da categoria obrigatório.' using errcode = '22023';
        end if;
        if exists (
          select 1 from public.categorias f
          where f.empresa_id = p_empresa_id
            and f.deleted_at is null
            and f.id <> target_id
            and lower(btrim(f.nome)) = lower(new_name)
        ) then
          raise exception 'Já existe uma categoria com este nome.'
            using errcode = '23505';
        end if;

        update public.categorias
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
          raise exception 'ID da categoria obrigatório.' using errcode = '22023';
        end if;

        select f.row_version, f.deleted_at
        into existing
        from public.categorias f
        where f.id = target_id and f.empresa_id = p_empresa_id
        for update;

        if not found then
          resulting_version := null;
        elsif existing.deleted_at is not null then
          resulting_version := existing.row_version;
        else
          -- Em um catálogo de nomes, a exclusão vence: a versão base é ignorada.
          update public.categorias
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
          when '23505' then 'Já existe uma categoria com este nome.'
          when '40001' then 'Registro ausente ou versão conflitante.'
          when '55P03' then 'Operação ainda em processamento.'
          when 'P0409' then 'operation_id já utilizado por outro comando.'
          else 'Comando de categoria rejeitado pelo banco.'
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

revoke execute on function public.sync_categorias_page(uuid, uuid, integer)
from public, anon;
revoke execute on function public.sync_apply_categorias_batch(uuid, jsonb)
from public, anon;
grant execute on function public.sync_categorias_page(uuid, uuid, integer)
to authenticated;
grant execute on function public.sync_apply_categorias_batch(uuid, jsonb)
to authenticated;


-- Vínculos (FK) de produtos com os catálogos.
alter table public.produtos
  add column fornecedor_id uuid references public.fornecedores(id) on delete set null,
  add column categoria_id uuid references public.categorias(id) on delete set null;

create index produtos_fornecedor_id_idx on public.produtos (fornecedor_id);
create index produtos_categoria_id_idx on public.produtos (categoria_id);

-- Backfill sem disparar versão/change log: nada mudou para os clientes.
alter table public.produtos disable trigger produtos_sync_metadata;
alter table public.produtos disable trigger produtos_sync_change;

update public.produtos p
set fornecedor_id = f.id
from public.fornecedores f
where f.empresa_id = p.empresa_id
  and f.deleted_at is null
  and lower(btrim(f.nome)) = lower(btrim(p.fornecedor));

update public.produtos p
set categoria_id = c.id
from public.categorias c
where c.empresa_id = p.empresa_id
  and c.deleted_at is null
  and lower(btrim(c.nome)) = lower(btrim(p.categoria));

alter table public.produtos enable trigger produtos_sync_metadata;
alter table public.produtos enable trigger produtos_sync_change;

-- Resolve os IDs pelo texto sempre que o texto muda (ou na criação). Roda
-- antes de `produtos_sync_metadata` (ordem alfabética dos triggers BEFORE).
create function app_private.resolve_produto_catalogos()
returns trigger
language plpgsql
security invoker
set search_path = pg_catalog
as $$
begin
  if tg_op = 'INSERT'
      or new.fornecedor_id is null
      or new.fornecedor is distinct from old.fornecedor then
    new.fornecedor_id := (
      select f.id
      from public.fornecedores f
      where f.empresa_id = new.empresa_id
        and f.deleted_at is null
        and lower(btrim(f.nome)) = lower(btrim(new.fornecedor))
      limit 1
    );
  end if;
  if tg_op = 'INSERT'
      or new.categoria_id is null
      or new.categoria is distinct from old.categoria then
    new.categoria_id := (
      select c.id
      from public.categorias c
      where c.empresa_id = new.empresa_id
        and c.deleted_at is null
        and lower(btrim(c.nome)) = lower(btrim(new.categoria))
      limit 1
    );
  end if;
  return new;
end
$$;

revoke all on function app_private.resolve_produto_catalogos()
from public, anon, authenticated;

create trigger produtos_a_resolve_catalogos
before insert or update of fornecedor, categoria on public.produtos
for each row execute function app_private.resolve_produto_catalogos();

-- Renomear um item do catálogo propaga o novo nome ao texto dos produtos
-- vinculados (o que, pelo trigger de metadata, gera nova versão para sync).
-- Criar o item religa produtos que já usavam o nome; excluí-lo desfaz o vínculo.
create function app_private.propagate_fornecedor_rename()
returns trigger
language plpgsql
security invoker
set search_path = pg_catalog
as $$
begin
  update public.produtos
  set fornecedor = new.nome
  where fornecedor_id = new.id
    and empresa_id = new.empresa_id
    and fornecedor is distinct from new.nome;

  -- Produtos enviados antes do item existir passam a apontar para ele.
  update public.produtos
  set fornecedor_id = new.id
  where empresa_id = new.empresa_id
    and fornecedor_id is null
    and lower(btrim(fornecedor)) = lower(btrim(new.nome));
  return null;
end
$$;

create function app_private.link_fornecedor_products()
returns trigger
language plpgsql
security invoker
set search_path = pg_catalog
as $$
begin
  update public.produtos
  set fornecedor_id = new.id
  where empresa_id = new.empresa_id
    and fornecedor_id is null
    and lower(btrim(fornecedor)) = lower(btrim(new.nome));
  return null;
end
$$;

create function app_private.unlink_fornecedor_products()
returns trigger
language plpgsql
security invoker
set search_path = pg_catalog
as $$
begin
  update public.produtos
  set fornecedor_id = null
  where fornecedor_id = new.id;
  return null;
end
$$;

revoke all on function app_private.propagate_fornecedor_rename()
from public, anon, authenticated;
revoke all on function app_private.link_fornecedor_products()
from public, anon, authenticated;
revoke all on function app_private.unlink_fornecedor_products()
from public, anon, authenticated;

create trigger fornecedores_link_products
after insert on public.fornecedores
for each row
when (new.deleted_at is null)
execute function app_private.link_fornecedor_products();

create trigger fornecedores_propagate_rename
after update of nome on public.fornecedores
for each row
when (old.nome is distinct from new.nome and new.deleted_at is null)
execute function app_private.propagate_fornecedor_rename();

create trigger fornecedores_unlink_products
after update of deleted_at on public.fornecedores
for each row
when (old.deleted_at is null and new.deleted_at is not null)
execute function app_private.unlink_fornecedor_products();

create function app_private.propagate_categoria_rename()
returns trigger
language plpgsql
security invoker
set search_path = pg_catalog
as $$
begin
  update public.produtos
  set categoria = new.nome
  where categoria_id = new.id
    and empresa_id = new.empresa_id
    and categoria is distinct from new.nome;

  -- Produtos enviados antes do item existir passam a apontar para ele.
  update public.produtos
  set categoria_id = new.id
  where empresa_id = new.empresa_id
    and categoria_id is null
    and lower(btrim(categoria)) = lower(btrim(new.nome));
  return null;
end
$$;

create function app_private.link_categoria_products()
returns trigger
language plpgsql
security invoker
set search_path = pg_catalog
as $$
begin
  update public.produtos
  set categoria_id = new.id
  where empresa_id = new.empresa_id
    and categoria_id is null
    and lower(btrim(categoria)) = lower(btrim(new.nome));
  return null;
end
$$;

create function app_private.unlink_categoria_products()
returns trigger
language plpgsql
security invoker
set search_path = pg_catalog
as $$
begin
  update public.produtos
  set categoria_id = null
  where categoria_id = new.id;
  return null;
end
$$;

revoke all on function app_private.propagate_categoria_rename()
from public, anon, authenticated;
revoke all on function app_private.link_categoria_products()
from public, anon, authenticated;
revoke all on function app_private.unlink_categoria_products()
from public, anon, authenticated;

create trigger categorias_link_products
after insert on public.categorias
for each row
when (new.deleted_at is null)
execute function app_private.link_categoria_products();

create trigger categorias_propagate_rename
after update of nome on public.categorias
for each row
when (old.nome is distinct from new.nome and new.deleted_at is null)
execute function app_private.propagate_categoria_rename();

create trigger categorias_unlink_products
after update of deleted_at on public.categorias
for each row
when (old.deleted_at is null and new.deleted_at is not null)
execute function app_private.unlink_categoria_products();

-- Mudar só o vínculo (fornecedor_id/categoria_id) não é mudança de dado para
-- o sync: não gera versão nova nem conflito. As demais tabelas não têm essas
-- chaves, então a comparação delas continua igual.
create or replace function app_private.set_sync_metadata()
returns trigger
language plpgsql
security definer
set search_path = pg_catalog
as $$
begin
  if (to_jsonb(new) - array['row_version', 'updated_at', 'fornecedor_id', 'categoria_id'])
      is distinct from
      (to_jsonb(old) - array['row_version', 'updated_at', 'fornecedor_id', 'categoria_id']) then
    new.row_version := old.row_version + 1;
    new.updated_at := statement_timestamp();
  else
    new.row_version := old.row_version;
    new.updated_at := old.updated_at;
  end if;

  return new;
end
$$;
