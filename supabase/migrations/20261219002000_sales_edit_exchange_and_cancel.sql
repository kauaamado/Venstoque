-- Evolucao: Edicao de vendas, trocas vinculadas, credito de cliente e cancelamento idempotente

alter table public.vendas
  add column if not exists status varchar not null default 'concluida'
    check (status in ('concluida', 'com_troca', 'cancelada')),
  add column if not exists editada_em timestamptz,
  add column if not exists cancelada_em timestamptz,
  add column if not exists motivo_cancelamento text;

alter table public.movimentacoes_estoque
  drop constraint if exists movimentacoes_estoque_tipo_check;

alter table public.movimentacoes_estoque
  add constraint movimentacoes_estoque_tipo_check
    check (
      tipo in (
        'entrada_compra',
        'venda',
        'quebra_perda',
        'ajuste_balanco',
        'reserva',
        'liberacao_reserva',
        'encomenda',
        'recebimento_encomenda',
        'entrada_troca',
        'saida_troca',
        'estorno_cancelamento'
      )
    );

create table if not exists public.trocas_venda (
  id uuid primary key default gen_random_uuid(),
  empresa_id uuid not null references public.empresas(id) on delete cascade,
  venda_id uuid not null references public.vendas(id) on delete cascade,
  usuario_id uuid default auth.uid(),
  valor_devolvido numeric(14,2) not null check (valor_devolvido >= 0),
  valor_novo numeric(14,2) not null check (valor_novo >= 0),
  diferenca numeric(14,2) not null,
  tipo_acerto varchar not null check (
    tipo_acerto in (
      'sem_diferenca',
      'pagamento_avista',
      'nova_parcela',
      'abatimento_parcelas',
      'credito_loja',
      'estorno_dinheiro'
    )
  ),
  forma_pagamento_acerto varchar,
  motivo text not null,
  idempotency_key varchar not null unique,
  created_at timestamptz not null default now()
);

create table if not exists public.troca_itens (
  id uuid primary key default gen_random_uuid(),
  empresa_id uuid not null references public.empresas(id) on delete cascade,
  troca_id uuid not null references public.trocas_venda(id) on delete cascade,
  tipo varchar not null check (tipo in ('devolvido', 'novo')),
  produto_id uuid not null references public.produtos(id) on delete restrict,
  quantidade integer not null check (quantidade > 0),
  valor_unitario numeric(14,2) not null check (valor_unitario >= 0),
  custo_unitario_snapshot numeric(14,2) not null check (custo_unitario_snapshot >= 0),
  condicao varchar not null default 'bom_estado' check (condicao in ('bom_estado', 'avaria')),
  created_at timestamptz not null default now()
);

create table if not exists public.clientes_credito (
  id uuid primary key default gen_random_uuid(),
  empresa_id uuid not null references public.empresas(id) on delete cascade,
  cliente_id uuid not null references public.clientes(id) on delete cascade,
  troca_id uuid references public.trocas_venda(id) on delete set null,
  saldo_inicial numeric(14,2) not null check (saldo_inicial >= 0),
  saldo_disponivel numeric(14,2) not null check (saldo_disponivel >= 0),
  created_at timestamptz not null default now()
);

create index if not exists trocas_venda_empresa_venda_idx
  on public.trocas_venda (empresa_id, venda_id, created_at desc);

create index if not exists troca_itens_troca_idx
  on public.troca_itens (troca_id, tipo);

create index if not exists troca_itens_empresa_produto_idx
  on public.troca_itens (empresa_id, produto_id);

create index if not exists clientes_credito_empresa_cliente_idx
  on public.clientes_credito (empresa_id, cliente_id);

alter table public.trocas_venda enable row level security;
alter table public.troca_itens enable row level security;
alter table public.clientes_credito enable row level security;

revoke all on public.trocas_venda from public, anon;
revoke all on public.troca_itens from public, anon;
revoke all on public.clientes_credito from public, anon;

grant select, insert on public.trocas_venda to authenticated;
grant select, insert on public.troca_itens to authenticated;
grant select, insert, update on public.clientes_credito to authenticated;

drop policy if exists trocas_venda_select_policy on public.trocas_venda;
create policy trocas_venda_select_policy on public.trocas_venda
  for select to authenticated
  using (
    (select auth.uid()) is not null
    and empresa_id = (((select auth.jwt())->'app_metadata'->>'empresa_id')::uuid)
  );

drop policy if exists trocas_venda_insert_policy on public.trocas_venda;
create policy trocas_venda_insert_policy on public.trocas_venda
  for insert to authenticated
  with check (
    (select auth.uid()) is not null
    and empresa_id = (((select auth.jwt())->'app_metadata'->>'empresa_id')::uuid)
  );

drop policy if exists troca_itens_select_policy on public.troca_itens;
create policy troca_itens_select_policy on public.troca_itens
  for select to authenticated
  using (
    (select auth.uid()) is not null
    and empresa_id = (((select auth.jwt())->'app_metadata'->>'empresa_id')::uuid)
  );

drop policy if exists troca_itens_insert_policy on public.troca_itens;
create policy troca_itens_insert_policy on public.troca_itens
  for insert to authenticated
  with check (
    (select auth.uid()) is not null
    and empresa_id = (((select auth.jwt())->'app_metadata'->>'empresa_id')::uuid)
  );

drop policy if exists clientes_credito_select_policy on public.clientes_credito;
create policy clientes_credito_select_policy on public.clientes_credito
  for select to authenticated
  using (
    (select auth.uid()) is not null
    and empresa_id = (((select auth.jwt())->'app_metadata'->>'empresa_id')::uuid)
  );

drop policy if exists clientes_credito_insert_policy on public.clientes_credito;
create policy clientes_credito_insert_policy on public.clientes_credito
  for insert to authenticated
  with check (
    (select auth.uid()) is not null
    and empresa_id = (((select auth.jwt())->'app_metadata'->>'empresa_id')::uuid)
  );

drop policy if exists clientes_credito_update_policy on public.clientes_credito;
create policy clientes_credito_update_policy on public.clientes_credito
  for update to authenticated
  using (
    (select auth.uid()) is not null
    and empresa_id = (((select auth.jwt())->'app_metadata'->>'empresa_id')::uuid)
  )
  with check (
    (select auth.uid()) is not null
    and empresa_id = (((select auth.jwt())->'app_metadata'->>'empresa_id')::uuid)
  );

create or replace function public._assert_sale_action_permission(p_empresa_id uuid)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := auth.uid();
  v_jwt_empresa uuid := ((auth.jwt()->'app_metadata'->>'empresa_id')::uuid);
  v_has_members boolean;
  v_papel varchar;
  v_vendedor_pode boolean := false;
begin
  if v_uid is null or v_jwt_empresa is distinct from p_empresa_id then
    raise exception 'Acesso negado para esta empresa.';
  end if;

  select exists(
    select 1 from public.empresa_membros m
    where m.empresa_id = p_empresa_id and m.ativo = true
  ) into v_has_members;

  if not v_has_members then
    return;
  end if;

  select m.papel into v_papel
  from public.empresa_membros m
  where m.empresa_id = p_empresa_id
    and m.user_id = v_uid
    and m.ativo = true
  limit 1;

  if v_papel in ('proprietario', 'gerente', 'super_admin') then
    return;
  end if;

  if v_papel = 'vendedor' then
    select coalesce((p.payload->>'vendedor_pode_trocar')::boolean, false)
    into v_vendedor_pode
    from public.empresa_parametros_versoes p
    where p.empresa_id = p_empresa_id and p.ativo = true
    order by p.vigencia_inicio desc, p.versao desc
    limit 1;

    if v_vendedor_pode then
      return;
    end if;
  end if;

  raise exception 'Seu perfil não tem permissão para editar ou trocar vendas.';
end;
$$;

create or replace function public.process_sale_exchange(
  p_empresa_id uuid,
  p_venda_id uuid,
  p_operation_id varchar,
  p_returned_items jsonb,
  p_new_items jsonb,
  p_tipo_acerto varchar,
  p_forma_pagamento_acerto varchar default null,
  p_motivo text default ''
)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_existing_troca uuid;
  v_venda record;
  v_permitir_negativo boolean := false;
  v_troca_id uuid;
  v_valor_devolvido numeric(14,2) := 0;
  v_valor_novo numeric(14,2) := 0;
  v_diferenca numeric(14,2) := 0;
  v_item jsonb;
  v_prod record;
  v_iv record;
  v_already_returned integer;
  v_qty integer;
  v_condicao varchar;
  v_unit_price numeric(14,2);
  v_unit_cost numeric(14,2);
  v_remaining numeric(14,2);
  v_parcela record;
  v_abate numeric(14,2);
  v_next_parcela integer;
begin
  perform public._assert_sale_action_permission(p_empresa_id);

  if coalesce(trim(p_motivo), '') = '' then
    raise exception 'Motivo da troca é obrigatório.';
  end if;

  select id into v_existing_troca
  from public.trocas_venda
  where idempotency_key = p_operation_id
  limit 1;

  if v_existing_troca is not null then
    return jsonb_build_object('ok', true, 'idempotent_replay', true, 'troca_id', v_existing_troca);
  end if;

  select * into v_venda
  from public.vendas
  where id = p_venda_id and empresa_id = p_empresa_id and deleted_at is null
  for update;

  if not found then
    raise exception 'Venda não encontrada.';
  end if;

  if v_venda.status = 'cancelada' then
    raise exception 'Não é possível trocar itens de uma venda cancelada.';
  end if;

  select coalesce(permitir_estoque_negativo, false)
  into v_permitir_negativo
  from public.empresas
  where id = p_empresa_id;

  insert into public.trocas_venda (
    empresa_id, venda_id, usuario_id, valor_devolvido, valor_novo, diferenca,
    tipo_acerto, forma_pagamento_acerto, motivo, idempotency_key
  ) values (
    p_empresa_id, p_venda_id, auth.uid(), 0, 0, 0,
    p_tipo_acerto, p_forma_pagamento_acerto, trim(p_motivo), p_operation_id
  )
  returning id into v_troca_id;

  for v_item in select * from jsonb_array_elements(coalesce(p_returned_items, '[]'::jsonb))
  loop
    v_qty := (v_item->>'quantidade')::integer;
    v_condicao := coalesce(v_item->>'condicao', 'bom_estado');

    if v_qty <= 0 then
      raise exception 'Quantidade devolvida deve ser maior que zero.';
    end if;

    select iv.preco_unitario, coalesce(iv.custo_unitario_snapshot, iv.custo_unitario) as custo_snap, iv.quantidade
    into v_iv
    from public.itens_venda iv
    where iv.venda_id = p_venda_id
      and iv.empresa_id = p_empresa_id
      and iv.produto_id = (v_item->>'produto_id')::uuid
      and iv.deleted_at is null
    limit 1;

    if not found then
      raise exception 'Item devolvido não pertence à venda.';
    end if;

    select coalesce(sum(ti.quantidade), 0)
    into v_already_returned
    from public.troca_itens ti
    join public.trocas_venda tv on tv.id = ti.troca_id
    where tv.venda_id = p_venda_id
      and tv.id <> v_troca_id
      and ti.tipo = 'devolvido'
      and ti.produto_id = (v_item->>'produto_id')::uuid;

    if v_already_returned + v_qty > v_iv.quantidade then
      raise exception 'Quantidade devolvida excede o saldo disponível na venda.';
    end if;

    v_unit_price := round(v_iv.preco_unitario, 2);
    v_unit_cost := round(v_iv.custo_snap, 2);
    v_valor_devolvido := v_valor_devolvido + round(v_unit_price * v_qty, 2);

    insert into public.troca_itens (
      empresa_id, troca_id, tipo, produto_id, quantidade, valor_unitario, custo_unitario_snapshot, condicao
    ) values (
      p_empresa_id, v_troca_id, 'devolvido', (v_item->>'produto_id')::uuid, v_qty, v_unit_price, v_unit_cost, v_condicao
    );

    if v_condicao = 'bom_estado' then
      update public.produtos
      set quantidade_estoque = quantidade_estoque + v_qty,
          updated_at = now(),
          row_version = row_version + 1
      where id = (v_item->>'produto_id')::uuid and empresa_id = p_empresa_id;

      insert into public.movimentacoes_estoque (
        empresa_id, produto_id, tipo, delta_quantidade, custo_unitario_entrada, motivo, idempotency_key, usuario_id
      ) values (
        p_empresa_id, (v_item->>'produto_id')::uuid, 'entrada_troca', v_qty, v_unit_cost,
        'Troca venda ' || p_venda_id::text || ': ' || trim(p_motivo),
        p_operation_id || ':ret:' || (v_item->>'produto_id'),
        auth.uid()
      );
    else
      insert into public.movimentacoes_estoque (
        empresa_id, produto_id, tipo, delta_quantidade, custo_unitario_entrada, motivo, idempotency_key, usuario_id
      ) values (
        p_empresa_id, (v_item->>'produto_id')::uuid, 'quebra_perda', -v_qty, v_unit_cost,
        'Avaria em troca venda ' || p_venda_id::text || ': ' || trim(p_motivo),
        p_operation_id || ':avaria:' || (v_item->>'produto_id'),
        auth.uid()
      );
    end if;
  end loop;

  for v_item in select * from jsonb_array_elements(coalesce(p_new_items, '[]'::jsonb))
  loop
    v_qty := (v_item->>'quantidade')::integer;
    if v_qty <= 0 then
      raise exception 'Quantidade do novo item deve ser maior que zero.';
    end if;

    select id, quantidade_estoque, preco_custo, valor_venda
    into v_prod
    from public.produtos
    where id = (v_item->>'produto_id')::uuid and empresa_id = p_empresa_id and deleted_at is null
    for update;

    if not found then
      raise exception 'Produto substituto não encontrado.';
    end if;

    if not v_permitir_negativo and (v_prod.quantidade_estoque - v_qty) < 0 then
      raise exception 'Estoque insuficiente para o produto substituto.';
    end if;

    v_unit_price := round(coalesce((v_item->>'preco_unitario')::numeric, v_prod.valor_venda), 2);
    v_unit_cost := round(v_prod.preco_custo, 2);
    v_valor_novo := v_valor_novo + round(v_unit_price * v_qty, 2);

    insert into public.troca_itens (
      empresa_id, troca_id, tipo, produto_id, quantidade, valor_unitario, custo_unitario_snapshot, condicao
    ) values (
      p_empresa_id, v_troca_id, 'novo', v_prod.id, v_qty, v_unit_price, v_unit_cost, 'bom_estado'
    );

    update public.produtos
    set quantidade_estoque = quantidade_estoque - v_qty,
        updated_at = now(),
        row_version = row_version + 1
    where id = v_prod.id and empresa_id = p_empresa_id;

    insert into public.movimentacoes_estoque (
      empresa_id, produto_id, tipo, delta_quantidade, motivo, idempotency_key, usuario_id
    ) values (
      p_empresa_id, v_prod.id, 'saida_troca', -v_qty,
      'Saida em troca venda ' || p_venda_id::text || ': ' || trim(p_motivo),
      p_operation_id || ':new:' || v_prod.id::text,
      auth.uid()
    );
  end loop;

  v_diferenca := round(v_valor_novo - v_valor_devolvido, 2);

  update public.trocas_venda
  set valor_devolvido = v_valor_devolvido,
      valor_novo = v_valor_novo,
      diferenca = v_diferenca
  where id = v_troca_id;

  if v_diferenca > 0 and p_tipo_acerto = 'nova_parcela' then
    select coalesce(max(numero_parcela), 0) + 1
    into v_next_parcela
    from public.parcelas
    where venda_id = p_venda_id and empresa_id = p_empresa_id;

    insert into public.parcelas (
      empresa_id, venda_id, numero_parcela, valor, data_vencimento, status
    ) values (
      p_empresa_id, p_venda_id, v_next_parcela, v_diferenca, (current_date + 30), 'pendente'
    );
  elsif v_diferenca < 0 then
    v_remaining := abs(v_diferenca);
    if p_tipo_acerto = 'abatimento_parcelas' then
      for v_parcela in
        select id, valor
        from public.parcelas
        where venda_id = p_venda_id
          and empresa_id = p_empresa_id
          and deleted_at is null
          and coalesce(status, 'pendente') = 'pendente'
        order by numero_parcela desc
        for update
      loop
        exit when v_remaining <= 0;
        v_abate := least(v_parcela.valor, v_remaining);
        if v_abate >= v_parcela.valor then
          update public.parcelas
          set valor = 0,
              status = 'pago',
              data_pagamento = current_date,
              updated_at = now(),
              row_version = row_version + 1
          where id = v_parcela.id;
        else
          update public.parcelas
          set valor = round(v_parcela.valor - v_abate, 2),
              updated_at = now(),
              row_version = row_version + 1
          where id = v_parcela.id;
        end if;
        v_remaining := round(v_remaining - v_abate, 2);
      end loop;
    end if;

    if v_remaining > 0 and p_tipo_acerto in ('abatimento_parcelas', 'credito_loja') then
      insert into public.clientes_credito (
        empresa_id, cliente_id, troca_id, saldo_inicial, saldo_disponivel
      ) values (
        p_empresa_id, v_venda.cliente_id, v_troca_id, v_remaining, v_remaining
      );
    end if;
  end if;

  update public.vendas
  set status = 'com_troca',
      editada_em = now(),
      updated_at = now(),
      row_version = row_version + 1
  where id = p_venda_id and empresa_id = p_empresa_id;

  insert into public.audit_logs (
    empresa_id, usuario_id, entidade, acao, valor_anterior, valor_novo, motivo
  ) values (
    p_empresa_id, auth.uid(), 'vendas', 'troca_item',
    jsonb_build_object('venda_id', p_venda_id, 'status', v_venda.status, 'returned', p_returned_items),
    jsonb_build_object('troca_id', v_troca_id, 'new_items', p_new_items, 'diferenca', v_diferenca, 'tipo_acerto', p_tipo_acerto),
    trim(p_motivo)
  );

  return jsonb_build_object(
    'ok', true,
    'troca_id', v_troca_id,
    'valor_devolvido', v_valor_devolvido,
    'valor_novo', v_valor_novo,
    'diferenca', v_diferenca
  );
end;
$$;

create or replace function public.edit_sale_metadata(
  p_empresa_id uuid,
  p_venda_id uuid,
  p_operation_id varchar,
  p_cliente_id uuid default null,
  p_tipo_pagamento varchar default null,
  p_observacoes text default null,
  p_motivo text default ''
)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_venda record;
begin
  perform public._assert_sale_action_permission(p_empresa_id);

  if coalesce(trim(p_motivo), '') = '' then
    raise exception 'Motivo da edição é obrigatório.';
  end if;

  select * into v_venda
  from public.vendas
  where id = p_venda_id and empresa_id = p_empresa_id and deleted_at is null
  for update;

  if not found then
    raise exception 'Venda não encontrada.';
  end if;

  if v_venda.status = 'cancelada' then
    raise exception 'Não é possível editar uma venda cancelada.';
  end if;

  update public.vendas
  set cliente_id = coalesce(p_cliente_id, cliente_id),
      tipo_pagamento = coalesce(p_tipo_pagamento, tipo_pagamento),
      observacoes = coalesce(p_observacoes, observacoes),
      editada_em = now(),
      updated_at = now(),
      row_version = row_version + 1
  where id = p_venda_id and empresa_id = p_empresa_id;

  insert into public.audit_logs (
    empresa_id, usuario_id, entidade, acao, valor_anterior, valor_novo, motivo
  ) values (
    p_empresa_id, auth.uid(), 'vendas', 'editar_metadados',
    jsonb_build_object(
      'venda_id', p_venda_id,
      'cliente_id', v_venda.cliente_id,
      'tipo_pagamento', v_venda.tipo_pagamento,
      'observacoes', v_venda.observacoes
    ),
    jsonb_build_object(
      'operation_id', p_operation_id,
      'cliente_id', coalesce(p_cliente_id, v_venda.cliente_id),
      'tipo_pagamento', coalesce(p_tipo_pagamento, v_venda.tipo_pagamento),
      'observacoes', coalesce(p_observacoes, v_venda.observacoes)
    ),
    trim(p_motivo)
  );

  return jsonb_build_object('ok', true, 'venda_id', p_venda_id);
end;
$$;

create or replace function public.cancel_sale_graph(
  p_empresa_id uuid,
  p_venda_id uuid,
  p_operation_id varchar,
  p_motivo text default ''
)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_venda record;
  v_item record;
begin
  perform public._assert_sale_action_permission(p_empresa_id);

  if coalesce(trim(p_motivo), '') = '' then
    raise exception 'Motivo do cancelamento é obrigatório.';
  end if;

  select * into v_venda
  from public.vendas
  where id = p_venda_id and empresa_id = p_empresa_id and deleted_at is null
  for update;

  if not found then
    raise exception 'Venda não encontrada.';
  end if;

  if v_venda.status = 'cancelada' then
    return jsonb_build_object('ok', true, 'idempotent_replay', true, 'venda_id', p_venda_id);
  end if;

  for v_item in
    select iv.produto_id, iv.quantidade, coalesce(iv.custo_unitario_snapshot, iv.custo_unitario) as custo_snap
    from public.itens_venda iv
    where iv.venda_id = p_venda_id and iv.empresa_id = p_empresa_id and iv.deleted_at is null
  loop
    update public.produtos
    set quantidade_estoque = quantidade_estoque + v_item.quantidade,
        updated_at = now(),
        row_version = row_version + 1
    where id = v_item.produto_id and empresa_id = p_empresa_id;

    insert into public.movimentacoes_estoque (
      empresa_id, produto_id, tipo, delta_quantidade, custo_unitario_entrada, motivo, idempotency_key, usuario_id
    ) values (
      p_empresa_id, v_item.produto_id, 'estorno_cancelamento', v_item.quantidade, round(v_item.custo_snap, 2),
      'Cancelamento venda ' || p_venda_id::text || ': ' || trim(p_motivo),
      p_operation_id || ':cancel:' || v_item.produto_id::text,
      auth.uid()
    )
    on conflict (idempotency_key) do nothing;
  end loop;

  update public.parcelas
  set status = 'cancelada',
      updated_at = now(),
      row_version = row_version + 1
  where venda_id = p_venda_id
    and empresa_id = p_empresa_id
    and deleted_at is null
    and coalesce(status, 'pendente') = 'pendente';

  update public.vendas
  set status = 'cancelada',
      cancelada_em = now(),
      motivo_cancelamento = trim(p_motivo),
      updated_at = now(),
      row_version = row_version + 1
  where id = p_venda_id and empresa_id = p_empresa_id;

  insert into public.audit_logs (
    empresa_id, usuario_id, entidade, acao, valor_anterior, valor_novo, motivo
  ) values (
    p_empresa_id, auth.uid(), 'vendas', 'cancelar_venda',
    jsonb_build_object('venda_id', p_venda_id, 'status', v_venda.status, 'valor_total', v_venda.valor_total),
    jsonb_build_object('status', 'cancelada'),
    trim(p_motivo)
  );

  return jsonb_build_object('ok', true, 'venda_id', p_venda_id);
end;
$$;

revoke all on function public._assert_sale_action_permission(uuid) from public, anon;
revoke all on function public.process_sale_exchange(uuid, uuid, varchar, jsonb, jsonb, varchar, varchar, text) from public, anon;
revoke all on function public.edit_sale_metadata(uuid, uuid, varchar, uuid, varchar, text, text) from public, anon;
revoke all on function public.cancel_sale_graph(uuid, uuid, varchar, text) from public, anon;

grant execute on function public.process_sale_exchange(uuid, uuid, varchar, jsonb, jsonb, varchar, varchar, text) to authenticated;
grant execute on function public.edit_sale_metadata(uuid, uuid, varchar, uuid, varchar, text, text) to authenticated;
grant execute on function public.cancel_sale_graph(uuid, uuid, varchar, text) to authenticated;
