-- Complemento sobre 20261218210000_fase1_schema_vitrine_ledger_audit.sql:
-- 1. Hardening de RLS, grants append-only, checks e índices de FK.
-- 2. Tabela public.empresa_parametros_versoes (alçada/regras versionadas).
-- 3. Backfill seguro de custo_unitario_snapshot, valor_bruto e valor_liquido_repasse.
-- 4. Bloqueio de DELETE físico em produtos com vendas vinculadas (trigger).
-- 5. Atualização de create_sale_graph, sync_apply_stock_batch e sync_apply_batch
--    para gravar no stock ledger (movimentacoes_estoque), congelar
--    custo_unitario_snapshot, respeitar permitir_estoque_negativo e propagar
--    novos campos de produtos/vendas/itens.

-- 1. Hardening e índices complementares
revoke all on public.empresa_slug_historico from anon;
revoke all on public.movimentacoes_estoque from anon;
revoke update, delete, truncate on public.movimentacoes_estoque from public, anon, authenticated;
revoke all on public.audit_logs from anon;
revoke update, delete, truncate on public.audit_logs from public, anon, authenticated;

do $$
begin
  if not exists (
    select 1 from pg_constraint
    where conname = 'empresas_taxa_operacional_chk'
      and conrelid = 'public.empresas'::regclass
  ) then
    alter table public.empresas
      add constraint empresas_taxa_operacional_chk
      check (taxa_operacional_padrao >= 0 and taxa_operacional_padrao <= 1);
  end if;

  if not exists (
    select 1 from pg_constraint
    where conname = 'empresas_cota_storage_chk'
      and conrelid = 'public.empresas'::regclass
  ) then
    alter table public.empresas
      add constraint empresas_cota_storage_chk
      check (cota_storage_mb > 0);
  end if;

  if not exists (
    select 1 from pg_constraint
    where conname = 'produtos_estoques_nao_negativos_chk'
      and conrelid = 'public.produtos'::regclass
  ) then
    alter table public.produtos
      add constraint produtos_estoques_nao_negativos_chk
      check (
        estoque_minimo >= 0
        and estoque_reservado >= 0
        and estoque_encomendado >= 0
      );
  end if;

  if not exists (
    select 1 from pg_constraint
    where conname = 'produtos_precos_extra_nao_negativos_chk'
      and conrelid = 'public.produtos'::regclass
  ) then
    alter table public.produtos
      add constraint produtos_precos_extra_nao_negativos_chk
      check (
        (preco_avista is null or preco_avista >= 0)
        and (preco_promocional is null or preco_promocional >= 0)
      );
  end if;

  if not exists (
    select 1 from pg_constraint
    where conname = 'movimentacoes_delta_nonzero_chk'
      and conrelid = 'public.movimentacoes_estoque'::regclass
  ) then
    alter table public.movimentacoes_estoque
      add constraint movimentacoes_delta_nonzero_chk
      check (delta_quantidade <> 0);
  end if;

  if not exists (
    select 1 from pg_constraint
    where conname = 'movimentacoes_custo_nao_negativo_chk'
      and conrelid = 'public.movimentacoes_estoque'::regclass
  ) then
    alter table public.movimentacoes_estoque
      add constraint movimentacoes_custo_nao_negativo_chk
      check (custo_unitario_entrada is null or custo_unitario_entrada >= 0);
  end if;
end $$;

create index if not exists produtos_produto_pai_id_idx
  on public.produtos (produto_pai_id)
  where produto_pai_id is not null;

create unique index if not exists produtos_empresa_sku_ativo_idx
  on public.produtos (empresa_id, lower(btrim(sku)))
  where sku is not null and btrim(sku) <> '' and deleted_at is null;

create index if not exists empresa_slug_historico_empresa_idx
  on public.empresa_slug_historico (empresa_id);

create index if not exists movimentacoes_empresa_produto_created_idx
  on public.movimentacoes_estoque (empresa_id, produto_id, created_at desc);

create index if not exists movimentacoes_empresa_created_idx
  on public.movimentacoes_estoque (empresa_id, created_at desc);

create index if not exists audit_logs_empresa_created_idx
  on public.audit_logs (empresa_id, created_at desc);

-- 2. Parâmetros versionados por empresa (alçada de desconto, taxas, etc.)
create table if not exists public.empresa_parametros_versoes (
  id uuid primary key default gen_random_uuid(),
  empresa_id uuid not null references public.empresas(id) on delete cascade,
  versao integer not null check (versao > 0),
  vigencia_inicio timestamptz not null default now(),
  payload jsonb not null default '{}'::jsonb check (jsonb_typeof(payload) = 'object'),
  ativo boolean not null default true,
  created_at timestamptz not null default now(),
  unique (empresa_id, versao)
);

create index if not exists empresa_parametros_empresa_ativo_idx
  on public.empresa_parametros_versoes (empresa_id, ativo, vigencia_inicio desc, versao desc);

alter table public.empresa_parametros_versoes enable row level security;
revoke all on public.empresa_parametros_versoes from anon;
revoke update, delete, truncate on public.empresa_parametros_versoes from public, anon, authenticated;

drop policy if exists "Leitura parametros por empresa" on public.empresa_parametros_versoes;
create policy "Leitura parametros por empresa"
on public.empresa_parametros_versoes
for select
to authenticated
using (
  (select auth.uid()) is not null
  and empresa_id = (((select auth.jwt())->'app_metadata'->>'empresa_id')::uuid)
);

drop policy if exists "Insercao parametros por empresa" on public.empresa_parametros_versoes;
create policy "Insercao parametros por empresa"
on public.empresa_parametros_versoes
for insert
to authenticated
with check (
  (select auth.uid()) is not null
  and empresa_id = (((select auth.jwt())->'app_metadata'->>'empresa_id')::uuid)
);

-- 3. Backfill seguro sem disparar bump de row_version/change log
alter table public.itens_venda disable trigger itens_venda_sync_metadata;
alter table public.itens_venda disable trigger itens_venda_sync_change;

update public.itens_venda
set custo_unitario_snapshot = round(coalesce(custo_unitario, 0), 2)
where custo_unitario_snapshot is null;

alter table public.itens_venda enable trigger itens_venda_sync_metadata;
alter table public.itens_venda enable trigger itens_venda_sync_change;

alter table public.vendas disable trigger vendas_sync_metadata;
alter table public.vendas disable trigger vendas_sync_change;

update public.vendas
set valor_bruto = round(valor_total + coalesce(desconto, 0), 2),
    valor_liquido_repasse = round(valor_total - coalesce(taxa_meio_pagamento, 0), 2)
where valor_bruto is null or valor_liquido_repasse is null;

alter table public.vendas enable trigger vendas_sync_metadata;
alter table public.vendas enable trigger vendas_sync_change;

-- 4. Impede DELETE físico de produtos que possuam vendas em itens_venda
create or replace function app_private.prevent_delete_sold_produto()
returns trigger
language plpgsql
security invoker
set search_path = pg_catalog
as $$
begin
  if exists (
    select 1
    from public.itens_venda iv
    where iv.produto_id = old.id
      and iv.empresa_id = old.empresa_id
  ) then
    raise exception 'Não é permitido excluir fisicamente produto com vendas vinculadas. Use excluido_em.'
      using errcode = '23503';
  end if;
  return old;
end
$$;

revoke all on function app_private.prevent_delete_sold_produto()
from public, anon, authenticated;

drop trigger if exists produtos_prevent_physical_delete on public.produtos;
create trigger produtos_prevent_physical_delete
before delete on public.produtos
for each row execute function app_private.prevent_delete_sold_produto();

-- 5. RPC create_sale_graph:
--    - congela custo_unitario_snapshot com preco_custo vigente do produto
--    - registra delta em public.movimentacoes_estoque com idempotency_key
--    - respeita public.empresas.permitir_estoque_negativo
--    - aceita parâmetros financeiros opcionais com default null (retrocompatível)
drop function if exists public.create_sale_graph(
  uuid,
  uuid,
  uuid,
  timestamptz,
  numeric,
  numeric,
  numeric,
  text,
  text,
  bigint,
  jsonb,
  jsonb
);

create function public.create_sale_graph(
  p_empresa_id uuid,
  p_operation_id uuid,
  p_cliente_id uuid,
  p_data_venda timestamptz,
  p_valor_total numeric,
  p_valor_entrada numeric,
  p_desconto numeric,
  p_tipo_pagamento text,
  p_observacoes text,
  p_legacy_id bigint,
  p_itens jsonb,
  p_parcelas jsonb,
  p_valor_bruto numeric default null,
  p_taxa_meio_pagamento numeric default null,
  p_valor_liquido_repasse numeric default null,
  p_data_prevista_repasse date default null,
  p_regra_versao integer default null
)
returns jsonb
language plpgsql
security invoker
set search_path = pg_catalog
as $$
declare
  sale_id uuid := gen_random_uuid();
  item jsonb;
  installment jsonb;
  product record;
  allow_negative_stock boolean := false;
  command_payload jsonb;
  existing_command_type text;
  existing_command jsonb;
  existing_state text;
  existing_result jsonb;
  inserted_mutation boolean := false;
  item_total numeric;
  installment_total numeric;
  effective_valor_bruto numeric(14,2);
  effective_taxa numeric(14,2);
  effective_liquido numeric(14,2);
  frozen_cost numeric(14,2);
  item_id uuid;
  installment_id uuid;
  item_results jsonb := '[]'::jsonb;
  installment_results jsonb := '[]'::jsonb;
  final_result jsonb;
begin
  perform app_private.assert_tenant(p_empresa_id);

  if p_operation_id is null then
    raise exception 'operation_id obrigatório.' using errcode = '22023';
  end if;

  command_payload := jsonb_build_object(
    'cliente_id', p_cliente_id,
    'data_venda', p_data_venda,
    'valor_total', p_valor_total,
    'valor_entrada', coalesce(p_valor_entrada, 0),
    'desconto', coalesce(p_desconto, 0),
    'tipo_pagamento', p_tipo_pagamento,
    'observacoes', p_observacoes,
    'legacy_id', p_legacy_id,
    'itens', p_itens,
    'parcelas', coalesce(p_parcelas, '[]'::jsonb),
    'valor_bruto', p_valor_bruto,
    'taxa_meio_pagamento', p_taxa_meio_pagamento,
    'valor_liquido_repasse', p_valor_liquido_repasse,
    'data_prevista_repasse', p_data_prevista_repasse,
    'regra_versao', p_regra_versao
  );

  insert into app_private.sync_mutations (
    empresa_id,
    operation_id,
    command_type,
    command
  ) values (
    p_empresa_id,
    p_operation_id,
    'create_sale_graph',
    command_payload
  )
  on conflict do nothing
  returning true into inserted_mutation;

  select sm.command_type, sm.command, sm.state, sm.result
  into existing_command_type, existing_command, existing_state, existing_result
  from app_private.sync_mutations sm
  where sm.empresa_id = p_empresa_id
    and sm.operation_id = p_operation_id
  for update;

  if not coalesce(inserted_mutation, false) then
    if existing_command_type <> 'create_sale_graph'
        or existing_command is distinct from command_payload then
      raise exception 'operation_id já utilizado por outro comando.'
        using errcode = '23505';
    end if;

    if existing_state = 'completed' and existing_result is not null then
      return existing_result;
    end if;

    raise exception 'Operação idempotente ainda está em processamento.'
      using errcode = '55P03';
  end if;

  if p_cliente_id is null
      or p_data_venda is null
      or p_valor_total is null
      or p_valor_total < 0
      or coalesce(p_valor_entrada, 0) < 0
      or coalesce(p_valor_entrada, 0) > p_valor_total
      or coalesce(p_desconto, 0) < 0
      or coalesce(p_taxa_meio_pagamento, 0) < 0
      or p_tipo_pagamento not in ('a_vista', 'parcelado', 'fiado') then
    raise exception 'Dados da venda inválidos.' using errcode = '22023';
  end if;

  if jsonb_typeof(p_itens) <> 'array'
      or jsonb_array_length(p_itens) = 0
      or jsonb_typeof(coalesce(p_parcelas, '[]'::jsonb)) <> 'array' then
    raise exception 'Itens ou parcelas inválidos.' using errcode = '22023';
  end if;

  if p_tipo_pagamento = 'a_vista'
      and jsonb_array_length(coalesce(p_parcelas, '[]'::jsonb)) <> 0 then
    raise exception 'Venda à vista não pode conter parcelas.' using errcode = '22023';
  end if;

  if p_tipo_pagamento <> 'a_vista'
      and jsonb_array_length(coalesce(p_parcelas, '[]'::jsonb)) = 0 then
    raise exception 'Venda a prazo precisa de ao menos uma parcela.'
      using errcode = '22023';
  end if;

  if exists (
    select 1
    from jsonb_array_elements(p_itens) element
    group by element->>'produto_id'
    having count(*) > 1
  ) then
    raise exception 'Há produtos duplicados na venda.' using errcode = '22023';
  end if;

  if exists (
    select 1
    from jsonb_array_elements(coalesce(p_parcelas, '[]'::jsonb)) element
    group by element->>'numero_parcela'
    having count(*) > 1
  ) then
    raise exception 'Há números de parcela duplicados.' using errcode = '22023';
  end if;

  if not exists (
    select 1
    from public.clientes c
    where c.id = p_cliente_id
      and c.empresa_id = p_empresa_id
      and c.ativo is true
      and c.deleted_at is null
  ) then
    raise exception 'Cliente inválido.' using errcode = '23503';
  end if;

  if exists (
    select 1
    from jsonb_array_elements(p_itens) element
    where nullif(element->>'produto_id', '') is null
      or nullif(element->>'quantidade', '') is null
      or (element->>'quantidade')::integer <= 0
      or nullif(element->>'preco_unitario', '') is null
      or (element->>'preco_unitario')::numeric < 0
      or nullif(element->>'custo_unitario', '') is null
      or (element->>'custo_unitario')::numeric < 0
  ) then
    raise exception 'Item inválido.' using errcode = '22023';
  end if;

  select coalesce(
    sum(
      (element->>'quantidade')::integer
      * (element->>'preco_unitario')::numeric
    ),
    0
  )
  into item_total
  from jsonb_array_elements(p_itens) element;

  if round(item_total - coalesce(p_desconto, 0), 2)
      <> round(p_valor_total, 2) then
    raise exception 'O total da venda diverge dos itens e do desconto.'
      using errcode = '23514';
  end if;

  if p_tipo_pagamento = 'a_vista'
      and round(coalesce(p_valor_entrada, 0), 2) <> round(p_valor_total, 2) then
    raise exception 'Venda à vista deve estar integralmente paga.'
      using errcode = '23514';
  end if;

  if exists (
    select 1
    from jsonb_array_elements(coalesce(p_parcelas, '[]'::jsonb)) element
    where nullif(element->>'numero_parcela', '') is null
      or (element->>'numero_parcela')::integer <= 0
      or nullif(element->>'valor', '') is null
      or (element->>'valor')::numeric < 0
      or nullif(element->>'data_vencimento', '') is null
      or element->>'status' not in ('pendente', 'pago')
      or (
        element->>'status' = 'pago'
        and nullif(element->>'data_pagamento', '') is null
      )
      or (
        element->>'status' = 'pendente'
        and nullif(element->>'data_pagamento', '') is not null
      )
  ) then
    raise exception 'Parcela inválida.' using errcode = '22023';
  end if;

  select coalesce(sum((element->>'valor')::numeric), 0)
  into installment_total
  from jsonb_array_elements(coalesce(p_parcelas, '[]'::jsonb)) element;

  if p_tipo_pagamento <> 'a_vista'
      and round(installment_total, 2)
          <> round(p_valor_total - coalesce(p_valor_entrada, 0), 2) then
    raise exception 'O total das parcelas diverge do saldo da venda.'
      using errcode = '23514';
  end if;

  select coalesce(e.permitir_estoque_negativo, false)
  into allow_negative_stock
  from public.empresas e
  where e.id = p_empresa_id;

  for product in
    select
      p.id,
      p.empresa_id,
      p.ativo,
      p.deleted_at,
      p.excluido_em,
      p.quantidade_estoque,
      p.preco_custo,
      (element->>'quantidade')::integer as requested_quantity
    from jsonb_array_elements(p_itens) element
    join public.produtos p on p.id = (element->>'produto_id')::uuid
    order by p.id
    for update of p
  loop
    if product.empresa_id <> p_empresa_id
        or product.ativo is not true
        or product.deleted_at is not null
        or product.excluido_em is not null
        or (
          not allow_negative_stock
          and product.quantidade_estoque < product.requested_quantity
        ) then
      raise exception 'Produto ou estoque inválido.' using errcode = '23514';
    end if;
  end loop;

  if jsonb_array_length(p_itens) <> (
    select count(*)
    from jsonb_array_elements(p_itens) element
    join public.produtos p on p.id = (element->>'produto_id')::uuid
  ) then
    raise exception 'Produto inexistente.' using errcode = '23503';
  end if;

  effective_valor_bruto := round(coalesce(p_valor_bruto, item_total), 2);
  effective_taxa := round(coalesce(p_taxa_meio_pagamento, 0), 2);
  effective_liquido := round(
    coalesce(p_valor_liquido_repasse, p_valor_total - effective_taxa),
    2
  );

  insert into public.vendas (
    id,
    empresa_id,
    cliente_id,
    data_venda,
    valor_total,
    valor_entrada,
    desconto,
    tipo_pagamento,
    observacoes,
    legacy_id,
    valor_bruto,
    taxa_meio_pagamento,
    valor_liquido_repasse,
    data_prevista_repasse,
    regra_versao
  ) values (
    sale_id,
    p_empresa_id,
    p_cliente_id,
    p_data_venda,
    round(p_valor_total, 2),
    round(coalesce(p_valor_entrada, 0), 2),
    round(coalesce(p_desconto, 0), 2),
    p_tipo_pagamento,
    p_observacoes,
    p_legacy_id,
    effective_valor_bruto,
    effective_taxa,
    effective_liquido,
    p_data_prevista_repasse,
    p_regra_versao
  );

  for item in
    select value
    from jsonb_array_elements(p_itens)
  loop
    item_id := gen_random_uuid();

    -- Congela custo_unitario_snapshot com o preco_custo vigente do produto sob lock.
    select round(p.preco_custo, 2)
    into frozen_cost
    from public.produtos p
    where p.id = (item->>'produto_id')::uuid
      and p.empresa_id = p_empresa_id;

    insert into public.itens_venda (
      id,
      venda_id,
      produto_id,
      quantidade,
      preco_unitario,
      custo_unitario,
      custo_unitario_snapshot
    ) values (
      item_id,
      sale_id,
      (item->>'produto_id')::uuid,
      (item->>'quantidade')::integer,
      round((item->>'preco_unitario')::numeric, 2),
      round(coalesce(frozen_cost, (item->>'custo_unitario')::numeric), 2),
      round(coalesce(frozen_cost, (item->>'custo_unitario')::numeric), 2)
    );

    insert into public.movimentacoes_estoque (
      empresa_id,
      produto_id,
      tipo,
      delta_quantidade,
      custo_unitario_entrada,
      motivo,
      idempotency_key,
      usuario_id
    ) values (
      p_empresa_id,
      (item->>'produto_id')::uuid,
      'venda',
      -((item->>'quantidade')::integer),
      null,
      'Venda ' || sale_id::text,
      p_operation_id::text || ':' || (item->>'produto_id'),
      auth.uid()
    ) on conflict (empresa_id, idempotency_key) where idempotency_key is not null
      do nothing;

    update public.produtos
    set quantidade_estoque = quantidade_estoque - (item->>'quantidade')::integer
    where id = (item->>'produto_id')::uuid
      and empresa_id = p_empresa_id;

    item_results := item_results || jsonb_build_array(
      jsonb_build_object(
        'produto_id', item->>'produto_id',
        'item_id', item_id,
        'custo_unitario_snapshot', round(coalesce(frozen_cost, (item->>'custo_unitario')::numeric), 2),
        'row_version', 1
      )
    );
  end loop;

  for installment in
    select value
    from jsonb_array_elements(coalesce(p_parcelas, '[]'::jsonb))
  loop
    installment_id := gen_random_uuid();

    insert into public.parcelas (
      id,
      empresa_id,
      venda_id,
      numero_parcela,
      valor,
      data_vencimento,
      data_pagamento,
      status
    ) values (
      installment_id,
      p_empresa_id,
      sale_id,
      (installment->>'numero_parcela')::integer,
      round((installment->>'valor')::numeric, 2),
      (installment->>'data_vencimento')::date,
      nullif(installment->>'data_pagamento', '')::date,
      installment->>'status'
    );

    installment_results := installment_results || jsonb_build_array(
      jsonb_build_object(
        'numero_parcela', (installment->>'numero_parcela')::integer,
        'parcela_id', installment_id,
        'row_version', 1
      )
    );
  end loop;

  final_result := jsonb_build_object(
    'operation_id', p_operation_id,
    'venda_id', sale_id,
    'row_version', 1,
    'itens', item_results,
    'parcelas', installment_results
  );

  update app_private.sync_mutations sm
  set state = 'completed',
      result = final_result,
      updated_at = now()
  where sm.empresa_id = p_empresa_id
    and sm.operation_id = p_operation_id;

  return final_result;
end
$$;

revoke execute on function public.create_sale_graph(
  uuid, uuid, uuid, timestamptz, numeric, numeric, numeric, text, text, bigint, jsonb, jsonb,
  numeric, numeric, numeric, date, integer
) from public, anon;
grant execute on function public.create_sale_graph(
  uuid, uuid, uuid, timestamptz, numeric, numeric, numeric, text, text, bigint, jsonb, jsonb,
  numeric, numeric, numeric, date, integer
) to authenticated;

-- 6. RPC sync_apply_stock_batch:
--    - grava evento append-only em movimentacoes_estoque com idempotency_key
--    - respeita empresas.permitir_estoque_negativo
--    - aplica delta relativo em produtos.quantidade_estoque
create or replace function public.sync_apply_stock_batch(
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
  produto_id uuid;
  quantidade_delta integer;
  movement_type text;
  movement_cost numeric(14,2);
  movement_reason text;
  allow_negative_stock boolean := false;
  produto record;
  stored_command jsonb;
  stored_state text;
  stored_result jsonb;
  inserted_mutation boolean;
  new_quantity integer;
  result_item jsonb;
  safe_message text;
begin
  perform app_private.assert_tenant(p_empresa_id);

  if jsonb_typeof(p_commands) <> 'array'
      or jsonb_array_length(p_commands) > 200 then
    raise exception 'Lote de estoque inválido ou maior que 200 comandos.'
      using errcode = '22023';
  end if;

  select coalesce(e.permitir_estoque_negativo, false)
  into allow_negative_stock
  from public.empresas e
  where e.id = p_empresa_id;

  for command_item in
    select value from jsonb_array_elements(p_commands)
  loop
    begin
      current_operation_id := nullif(command_item->>'operation_id', '')::uuid;
      produto_id := nullif(command_item->>'produto_id', '')::uuid;
      quantidade_delta := nullif(command_item->>'quantidade_delta', '')::integer;
      movement_type := coalesce(
        nullif(btrim(command_item->>'tipo'), ''),
        case when quantidade_delta > 0 then 'entrada_compra' else 'ajuste_balanco' end
      );
      movement_cost := nullif(command_item->>'custo_unitario_entrada', '')::numeric;
      movement_reason := nullif(btrim(command_item->>'motivo'), '');

      if current_operation_id is null
          or produto_id is null
          or quantidade_delta is null
          or quantidade_delta = 0
          or movement_type not in (
            'entrada_compra', 'venda', 'quebra_perda', 'ajuste_balanco',
            'reserva', 'liberacao_reserva', 'encomenda', 'recebimento_encomenda'
          )
          or (movement_cost is not null and movement_cost < 0) then
        raise exception 'Movimento de estoque inválido.' using errcode = '22023';
      end if;

      insert into app_private.sync_mutations (
        empresa_id, operation_id, command_type, command
      ) values (
        p_empresa_id, current_operation_id, 'sync_stock_batch', command_item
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
            using errcode = '23505';
        end if;
        if stored_state = 'completed' and stored_result is not null then
          results := results || jsonb_build_array(stored_result);
          continue;
        end if;
        raise exception 'Operação idempotente ainda está em processamento.'
          using errcode = '55P03';
      end if;

      select p.id, p.quantidade_estoque, p.row_version, p.ativo, p.deleted_at, p.excluido_em
      into produto
      from public.produtos p
      where p.id = produto_id
        and p.empresa_id = p_empresa_id
      for update;

      if not found then
        raise exception 'Produto inexistente.' using errcode = '23503';
      end if;
      if produto.ativo is not true
          or produto.deleted_at is not null
          or produto.excluido_em is not null then
        raise exception 'Produto inativo.' using errcode = '23514';
      end if;

      if (command_item ? 'preco_custo'
          and (command_item->>'preco_custo')::numeric < 0)
          or (command_item ? 'valor_venda'
          and (command_item->>'valor_venda')::numeric < 0) then
        raise exception 'Preço de produto inválido.' using errcode = '22023';
      end if;

      new_quantity := produto.quantidade_estoque + quantidade_delta;
      if not allow_negative_stock and new_quantity < 0 then
        raise exception 'Estoque resultante inválido.' using errcode = '23514';
      end if;

      insert into public.movimentacoes_estoque (
        empresa_id,
        produto_id,
        tipo,
        delta_quantidade,
        custo_unitario_entrada,
        motivo,
        idempotency_key,
        usuario_id
      ) values (
        p_empresa_id,
        produto_id,
        movement_type,
        quantidade_delta,
        case when movement_cost is not null then round(movement_cost, 2) else null end,
        movement_reason,
        current_operation_id::text,
        auth.uid()
      ) on conflict (empresa_id, idempotency_key) where idempotency_key is not null
        do nothing;

      update public.produtos
      set quantidade_estoque = new_quantity,
          preco_custo = case
            when command_item ? 'preco_custo'
              then round((command_item->>'preco_custo')::numeric, 2)
            else preco_custo
          end,
          valor_venda = case
            when command_item ? 'valor_venda'
              then round((command_item->>'valor_venda')::numeric, 2)
            else valor_venda
          end,
          fornecedor = case
            when command_item ? 'fornecedor' then command_item->>'fornecedor'
            else fornecedor
          end
      where id = produto_id and empresa_id = p_empresa_id;

      result_item := jsonb_build_object(
        'operation_id', current_operation_id,
        'status', 'success',
        'produto_id', produto_id,
        'quantidade_estoque', new_quantity,
        'row_version', produto.row_version + 1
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
          when '23503' then 'Produto inexistente.'
          when '23505' then 'operation_id já utilizado.'
          when '23514' then 'Regra de estoque violada.'
          when '55P03' then 'Operação ainda em processamento.'
          else 'Movimento de estoque rejeitado pelo banco.'
        end;

        if current_operation_id is not null then
          update app_private.sync_mutations sm
          set state = 'failed',
              error = jsonb_build_object('code', sqlstate, 'message', safe_message),
              updated_at = now()
          where sm.empresa_id = p_empresa_id and sm.operation_id = current_operation_id;
        end if;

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

revoke execute on function public.sync_apply_stock_batch(uuid, jsonb)
from public, anon;
grant execute on function public.sync_apply_stock_batch(uuid, jsonb)
to authenticated;

-- 7. RPC sync_apply_batch: suporta novos campos de produtos e mantém
--    deleted_at e excluido_em sincronizados no soft-delete.
create or replace function public.sync_apply_batch(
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
  entity_name text;
  action_name text;
  target_id uuid;
  payload jsonb;
  base_row_version bigint;
  command_type text;
  stored_command jsonb;
  stored_state text;
  stored_result jsonb;
  inserted_mutation boolean;
  resulting_version bigint;
  current_version bigint;
  current_deleted_at timestamptz;
  parcel_status text;
  parcel_payment_date date;
  one_result jsonb;
  safe_message text;
begin
  perform app_private.assert_tenant(p_empresa_id);

  if jsonb_typeof(p_commands) <> 'array'
      or jsonb_array_length(p_commands) > 200 then
    raise exception 'Lote inválido ou maior que 200 comandos.'
      using errcode = '22023';
  end if;

  for command_item in
    select value
    from jsonb_array_elements(p_commands)
  loop
    begin
      inserted_mutation := false;
      current_operation_id := nullif(
        command_item->>'operation_id',
        ''
      )::uuid;
      entity_name := command_item->>'entity';
      action_name := command_item->>'operation';
      target_id := nullif(command_item->>'record_id', '')::uuid;
      payload := coalesce(command_item->'data', '{}'::jsonb);
      base_row_version := nullif(
        command_item->>'base_row_version',
        ''
      )::bigint;

      if current_operation_id is null
          or jsonb_typeof(payload) <> 'object'
          or entity_name is null
          or action_name is null then
        raise exception 'Comando incompleto.' using errcode = '22023';
      end if;

      insert into app_private.sync_mutations (
        empresa_id,
        operation_id,
        command_type,
        command
      ) values (
        p_empresa_id,
        current_operation_id,
        'sync_apply',
        command_item
      )
      on conflict do nothing
      returning true into inserted_mutation;

      select sm.command_type, sm.command, sm.state, sm.result
      into command_type, stored_command, stored_state, stored_result
      from app_private.sync_mutations sm
      where sm.empresa_id = p_empresa_id
        and sm.operation_id = current_operation_id
      for update;

      if not coalesce(inserted_mutation, false) then
        if command_type <> 'sync_apply'
            or stored_command is distinct from command_item then
          raise exception 'operation_id já utilizado por outro comando.'
            using errcode = '23505';
        end if;

        if stored_state = 'completed' and stored_result is not null then
          results := results || jsonb_build_array(stored_result);
          continue;
        end if;

        raise exception 'Operação idempotente ainda está em processamento.'
          using errcode = '55P03';
      end if;

      if entity_name = 'clientes' and action_name = 'insert' then
        target_id := coalesce(target_id, gen_random_uuid());

        if nullif(btrim(payload->>'nome'), '') is null then
          raise exception 'Nome do cliente obrigatório.' using errcode = '22023';
        end if;

        insert into public.clientes (
          id,
          empresa_id,
          nome,
          celular,
          referencia,
          observacoes,
          ativo,
          legacy_id
        ) values (
          target_id,
          p_empresa_id,
          btrim(payload->>'nome'),
          payload->>'celular',
          payload->>'referencia',
          payload->>'observacoes',
          coalesce((payload->>'ativo')::boolean, true),
          nullif(payload->>'legacy_id', '')::integer
        )
        returning row_version into resulting_version;
      elsif entity_name = 'clientes' and action_name = 'update' then
        if target_id is null or base_row_version is null then
          raise exception 'ID e versão base são obrigatórios.'
            using errcode = '22023';
        end if;

        if payload ? 'nome' and nullif(btrim(payload->>'nome'), '') is null then
          raise exception 'Nome do cliente obrigatório.' using errcode = '22023';
        end if;

        update public.clientes
        set nome = case when payload ? 'nome' then btrim(payload->>'nome') else nome end,
            celular = case when payload ? 'celular' then payload->>'celular' else celular end,
            referencia = case when payload ? 'referencia' then payload->>'referencia' else referencia end,
            observacoes = case when payload ? 'observacoes' then payload->>'observacoes' else observacoes end,
            ativo = case when payload ? 'ativo' then (payload->>'ativo')::boolean else ativo end
        where id = target_id
          and empresa_id = p_empresa_id
          and deleted_at is null
          and row_version = base_row_version
        returning row_version into resulting_version;

        if not found then
          raise exception 'Registro ausente ou versão conflitante.'
            using errcode = '40001';
        end if;
      elsif entity_name = 'clientes' and action_name = 'delete' then
        if target_id is null then
          raise exception 'ID do cliente obrigatório.' using errcode = '22023';
        end if;

        select c.row_version, c.deleted_at
        into current_version, current_deleted_at
        from public.clientes c
        where c.id = target_id
          and c.empresa_id = p_empresa_id
        for update;

        if not found then
          resulting_version := null;
        elsif current_deleted_at is not null then
          resulting_version := current_version;
        else
          if base_row_version is null or current_version <> base_row_version then
            raise exception 'Registro ausente ou versão conflitante.'
              using errcode = '40001';
          end if;

          update public.clientes
          set ativo = false,
              deleted_at = now()
          where id = target_id
            and empresa_id = p_empresa_id
          returning row_version into resulting_version;
        end if;
      elsif entity_name = 'produtos' and action_name = 'insert' then
        target_id := coalesce(target_id, gen_random_uuid());

        if nullif(btrim(payload->>'nome'), '') is null
            or coalesce((payload->>'preco_custo')::numeric, 0) < 0
            or coalesce((payload->>'valor_venda')::numeric, 0) < 0
            or coalesce((payload->>'quantidade_estoque')::integer, 0) < 0
            or coalesce((payload->>'estoque_minimo')::integer, 0) < 0
            or coalesce((payload->>'estoque_reservado')::integer, 0) < 0
            or coalesce((payload->>'estoque_encomendado')::integer, 0) < 0
            or (
              payload ? 'fotos'
              and payload->'fotos' is not null
              and jsonb_typeof(payload->'fotos') <> 'array'
            ) then
          raise exception 'Dados do produto inválidos.' using errcode = '22023';
        end if;

        insert into public.produtos (
          id,
          empresa_id,
          nome,
          categoria,
          fornecedor,
          cor,
          modelo,
          sku,
          codigo_barras,
          produto_pai_id,
          slug,
          preco_custo,
          valor_venda,
          preco_avista,
          preco_promocional,
          promocao_ate,
          quantidade_estoque,
          estoque_minimo,
          estoque_reservado,
          estoque_encomendado,
          previsao_entrega_em,
          ativo,
          imagem_url,
          fotos,
          descricao,
          anunciado_fb,
          anunciado_olx,
          anunciado_fb_em,
          anunciado_olx_em,
          excluido_em
        ) values (
          target_id,
          p_empresa_id,
          btrim(payload->>'nome'),
          payload->>'categoria',
          payload->>'fornecedor',
          nullif(btrim(payload->>'cor'), ''),
          nullif(btrim(payload->>'modelo'), ''),
          nullif(btrim(payload->>'sku'), ''),
          nullif(btrim(payload->>'codigo_barras'), ''),
          nullif(payload->>'produto_pai_id', '')::uuid,
          nullif(btrim(payload->>'slug'), ''),
          round(coalesce((payload->>'preco_custo')::numeric, 0), 2),
          round(coalesce((payload->>'valor_venda')::numeric, 0), 2),
          case when nullif(payload->>'preco_avista', '') is not null then round((payload->>'preco_avista')::numeric, 2) else null end,
          case when nullif(payload->>'preco_promocional', '') is not null then round((payload->>'preco_promocional')::numeric, 2) else null end,
          nullif(payload->>'promocao_ate', '')::timestamptz,
          coalesce((payload->>'quantidade_estoque')::integer, 0),
          coalesce((payload->>'estoque_minimo')::integer, 0),
          coalesce((payload->>'estoque_reservado')::integer, 0),
          coalesce((payload->>'estoque_encomendado')::integer, 0),
          nullif(payload->>'previsao_entrega_em', '')::date,
          coalesce((payload->>'ativo')::boolean, true),
          nullif(btrim(payload->>'imagem_url'), ''),
          coalesce(
            case
              when payload ? 'fotos' and jsonb_typeof(payload->'fotos') = 'array'
                then payload->'fotos'
              else null
            end,
            '[]'::jsonb
          ),
          nullif(btrim(payload->>'descricao'), ''),
          coalesce((payload->>'anunciado_fb')::boolean, false),
          coalesce((payload->>'anunciado_olx')::boolean, false),
          nullif(payload->>'anunciado_fb_em', '')::timestamptz,
          nullif(payload->>'anunciado_olx_em', '')::timestamptz,
          nullif(payload->>'excluido_em', '')::timestamptz
        )
        returning row_version into resulting_version;
      elsif entity_name = 'produtos' and action_name = 'update' then
        if target_id is null or base_row_version is null then
          raise exception 'ID e versão base são obrigatórios.'
            using errcode = '22023';
        end if;

        if (payload ? 'nome' and nullif(btrim(payload->>'nome'), '') is null)
            or (payload ? 'preco_custo' and (payload->>'preco_custo')::numeric < 0)
            or (payload ? 'valor_venda' and (payload->>'valor_venda')::numeric < 0)
            or (
              payload ? 'quantidade_estoque'
              and (payload->>'quantidade_estoque')::integer < 0
            )
            or (
              payload ? 'fotos'
              and payload->'fotos' is not null
              and jsonb_typeof(payload->'fotos') <> 'array'
            ) then
          raise exception 'Dados do produto inválidos.' using errcode = '22023';
        end if;

        update public.produtos
        set nome = case when payload ? 'nome' then btrim(payload->>'nome') else nome end,
            categoria = case when payload ? 'categoria' then payload->>'categoria' else categoria end,
            fornecedor = case when payload ? 'fornecedor' then payload->>'fornecedor' else fornecedor end,
            cor = case when payload ? 'cor' then nullif(btrim(payload->>'cor'), '') else cor end,
            modelo = case when payload ? 'modelo' then nullif(btrim(payload->>'modelo'), '') else modelo end,
            sku = case when payload ? 'sku' then nullif(btrim(payload->>'sku'), '') else sku end,
            codigo_barras = case when payload ? 'codigo_barras' then nullif(btrim(payload->>'codigo_barras'), '') else codigo_barras end,
            produto_pai_id = case when payload ? 'produto_pai_id' then nullif(payload->>'produto_pai_id', '')::uuid else produto_pai_id end,
            slug = case when payload ? 'slug' then nullif(btrim(payload->>'slug'), '') else slug end,
            preco_custo = case when payload ? 'preco_custo' then round((payload->>'preco_custo')::numeric, 2) else preco_custo end,
            valor_venda = case when payload ? 'valor_venda' then round((payload->>'valor_venda')::numeric, 2) else valor_venda end,
            preco_avista = case when payload ? 'preco_avista' then case when nullif(payload->>'preco_avista', '') is not null then round((payload->>'preco_avista')::numeric, 2) else null end else preco_avista end,
            preco_promocional = case when payload ? 'preco_promocional' then case when nullif(payload->>'preco_promocional', '') is not null then round((payload->>'preco_promocional')::numeric, 2) else null end else preco_promocional end,
            promocao_ate = case when payload ? 'promocao_ate' then nullif(payload->>'promocao_ate', '')::timestamptz else promocao_ate end,
            quantidade_estoque = case when payload ? 'quantidade_estoque' then (payload->>'quantidade_estoque')::integer else quantidade_estoque end,
            estoque_minimo = case when payload ? 'estoque_minimo' then coalesce((payload->>'estoque_minimo')::integer, 0) else estoque_minimo end,
            estoque_reservado = case when payload ? 'estoque_reservado' then coalesce((payload->>'estoque_reservado')::integer, 0) else estoque_reservado end,
            estoque_encomendado = case when payload ? 'estoque_encomendado' then coalesce((payload->>'estoque_encomendado')::integer, 0) else estoque_encomendado end,
            previsao_entrega_em = case when payload ? 'previsao_entrega_em' then nullif(payload->>'previsao_entrega_em', '')::date else previsao_entrega_em end,
            ativo = case when payload ? 'ativo' then (payload->>'ativo')::boolean else ativo end,
            imagem_url = case when payload ? 'imagem_url' then nullif(btrim(payload->>'imagem_url'), '') else imagem_url end,
            fotos = case when payload ? 'fotos' then coalesce(payload->'fotos', '[]'::jsonb) else fotos end,
            descricao = case when payload ? 'descricao' then nullif(btrim(payload->>'descricao'), '') else descricao end,
            anunciado_fb = case when payload ? 'anunciado_fb' then coalesce((payload->>'anunciado_fb')::boolean, false) else anunciado_fb end,
            anunciado_olx = case when payload ? 'anunciado_olx' then coalesce((payload->>'anunciado_olx')::boolean, false) else anunciado_olx end,
            anunciado_fb_em = case when payload ? 'anunciado_fb_em' then nullif(payload->>'anunciado_fb_em', '')::timestamptz else anunciado_fb_em end,
            anunciado_olx_em = case when payload ? 'anunciado_olx_em' then nullif(payload->>'anunciado_olx_em', '')::timestamptz else anunciado_olx_em end,
            excluido_em = case when payload ? 'excluido_em' then nullif(payload->>'excluido_em', '')::timestamptz else excluido_em end
        where id = target_id
          and empresa_id = p_empresa_id
          and deleted_at is null
          and row_version = base_row_version
        returning row_version into resulting_version;

        if not found then
          raise exception 'Registro ausente ou versão conflitante.'
            using errcode = '40001';
        end if;
      elsif entity_name = 'produtos' and action_name = 'delete' then
        if target_id is null then
          raise exception 'ID do produto obrigatório.' using errcode = '22023';
        end if;

        select p.row_version, p.deleted_at
        into current_version, current_deleted_at
        from public.produtos p
        where p.id = target_id
          and p.empresa_id = p_empresa_id
        for update;

        if not found then
          resulting_version := null;
        elsif current_deleted_at is not null then
          resulting_version := current_version;
        else
          if base_row_version is null or current_version <> base_row_version then
            raise exception 'Registro ausente ou versão conflitante.'
              using errcode = '40001';
          end if;

          update public.produtos
          set ativo = false,
              deleted_at = now(),
              excluido_em = coalesce(excluido_em, now())
          where id = target_id
            and empresa_id = p_empresa_id
          returning row_version into resulting_version;
        end if;
      elsif entity_name = 'parcelas' and action_name = 'update' then
        if target_id is null or base_row_version is null then
          raise exception 'ID e versão base são obrigatórios.'
            using errcode = '22023';
        end if;

        select
          case when payload ? 'status' then payload->>'status' else pa.status end,
          case
            when payload ? 'data_pagamento'
              then nullif(payload->>'data_pagamento', '')::date
            else pa.data_pagamento
          end
        into parcel_status, parcel_payment_date
        from public.parcelas pa
        where pa.id = target_id
          and pa.empresa_id = p_empresa_id
          and pa.deleted_at is null
          and pa.row_version = base_row_version
        for update;

        if not found then
          raise exception 'Registro ausente ou versão conflitante.'
            using errcode = '40001';
        end if;

        if parcel_status not in ('pendente', 'pago')
            or (parcel_status = 'pago' and parcel_payment_date is null)
            or (parcel_status = 'pendente' and parcel_payment_date is not null) then
          raise exception 'Estado de pagamento inválido.' using errcode = '22023';
        end if;

        update public.parcelas
        set status = parcel_status,
            data_pagamento = parcel_payment_date
        where id = target_id
          and empresa_id = p_empresa_id
          and row_version = base_row_version
        returning row_version into resulting_version;
      else
        raise exception 'Comando não suportado.' using errcode = '22023';
      end if;

      one_result := jsonb_build_object(
        'operation_id', current_operation_id,
        'status', 'success',
        'entity', entity_name,
        'operation', action_name,
        'record_id', target_id,
        'row_version', resulting_version
      );

      update app_private.sync_mutations sm
      set state = 'completed',
          result = one_result,
          updated_at = now()
      where sm.empresa_id = p_empresa_id
        and sm.operation_id = current_operation_id;

      results := results || jsonb_build_array(one_result);
    exception
      when others then
        safe_message := case sqlstate
          when '22023' then 'Dados ou comando inválidos.'
          when '22P02' then 'Dados ou identificador inválidos.'
          when '23503' then 'Dependência inexistente.'
          when '23505' then 'operation_id já utilizado.'
          when '23514' then 'Regra de integridade violada.'
          when '40001' then 'Conflito de versão.'
          when '55P03' then 'Operação ainda em processamento.'
          else 'Comando rejeitado pelo banco.'
        end;

        results := results || jsonb_build_array(
          jsonb_build_object(
            'operation_id', command_item->>'operation_id',
            'status', 'error',
            'code', sqlstate,
            'message', safe_message
          )
        );
    end;
  end loop;

  return results;
end
$$;

revoke execute on function public.sync_apply_batch(uuid, jsonb)
from public, anon;
grant execute on function public.sync_apply_batch(uuid, jsonb)
to authenticated;
