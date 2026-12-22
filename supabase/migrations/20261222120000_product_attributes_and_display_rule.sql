-- Adiciona coluna flexível atributos (jsonb) em public.produtos,
-- função imutável de formatação de nome exibido por categoria
-- (compartilhada entre App Flutter, Painel Web e Vitrine),
-- e atualiza get_public_catalog e sync_apply_batch.

alter table public.produtos
  add column if not exists atributos jsonb not null default '{}'::jsonb;

do $$
begin
  if not exists (
    select 1
    from pg_constraint
    where conname = 'produtos_atributos_is_object_chk'
      and conrelid = 'public.produtos'::regclass
  ) then
    alter table public.produtos
      add constraint produtos_atributos_is_object_chk
      check (jsonb_typeof(atributos) = 'object');
  end if;
end $$;

create index if not exists idx_produtos_atributos_gin
  on public.produtos using gin (atributos);

create or replace function public.format_product_display_name(
  p_nome text,
  p_categoria text default null,
  p_cor text default null,
  p_modelo text default null,
  p_atributos jsonb default '{}'::jsonb
)
returns text
language plpgsql
immutable
security invoker
set search_path = pg_catalog
as $$
declare
  v_base text := btrim(coalesce(p_nome, ''));
  v_cat text := lower(btrim(coalesce(p_categoria, '')));
  v_attrs jsonb := case
    when p_atributos is not null and jsonb_typeof(p_atributos) = 'object'
      then p_atributos
    else '{}'::jsonb
  end;
  v_result text := v_base;
  v_tokens text[];
  v_token text;
  v_clean text;
begin
  if v_base = '' then
    return '';
  end if;

  -- Perfumes, Celulares sob encomenda e Serviços preservam o nome natural
  -- (apenas anexam cor ou armazenamento quando informados e não repetidos).
  if v_cat like 'perfume%' or v_cat = 'serviços' or v_cat = 'servicos' then
    return v_base;
  end if;

  if v_cat = 'celulares' then
    v_tokens := array[
      nullif(btrim(v_attrs->>'capacidade'), ''),
      nullif(btrim(p_cor), '')
    ];
  elsif v_cat = 'roupas' then
    v_tokens := array[
      nullif(btrim(p_modelo), ''),
      nullif(btrim(v_attrs->>'tecido'), ''),
      nullif(btrim(p_cor), ''),
      nullif(btrim(v_attrs->>'tamanho'), ''),
      nullif(btrim(v_attrs->>'genero'), ''),
      nullif(btrim(v_attrs->>'estampa'), '')
    ];
  else
    -- Padrão geral (Garrafas, Copos e Cuias, Relógios, Eletrônicos, Bolsas, etc.):
    -- [Produto] [Marca] [Modelo] [Cor] [Capacidade/Tamanho] [Estampa/Fragrância]
    v_tokens := array[
      nullif(btrim(v_attrs->>'marca'), ''),
      nullif(btrim(p_modelo), ''),
      nullif(btrim(p_cor), ''),
      nullif(btrim(v_attrs->>'capacidade'), ''),
      nullif(btrim(v_attrs->>'tamanho'), ''),
      nullif(btrim(v_attrs->>'estampa'), ''),
      nullif(btrim(v_attrs->>'fragancia'), '')
    ];
  end if;

  foreach v_token in array v_tokens loop
    if v_token is not null then
      v_clean := btrim(v_token);
      if v_clean <> '' and position(lower(v_clean) in lower(v_result)) = 0 then
        v_result := v_result || ' ' || v_clean;
      end if;
    end if;
  end loop;

  return v_result;
end
$$;

grant execute on function public.format_product_display_name(text, text, text, text, jsonb)
to anon, authenticated;

-- Atualiza get_public_catalog para expor atributos e nome_exibicao na vitrine/painel.
create or replace function public.get_public_catalog(p_slug text)
returns jsonb
language plpgsql
security definer
set search_path = public, pg_catalog
as $$
declare
  v_empresa record;
  v_redirect_slug text;
  v_produtos jsonb;
begin
  select
    id, nome_fantasia, slug, logo_url, whatsapp, cidade,
    catalogo_publico_ativo, ocultar_sem_estoque, rodape_anuncio
  into v_empresa
  from public.empresas
  where lower(slug) = lower(trim(p_slug))
  limit 1;

  if v_empresa is null then
    select e.slug into v_redirect_slug
    from public.empresa_slug_historico h
    join public.empresas e on e.id = h.empresa_id
    where lower(h.slug_antigo) = lower(trim(p_slug))
      and e.slug is not null
    order by h.created_at desc
    limit 1;

    if v_redirect_slug is not null then
      return jsonb_build_object('redirect_slug', v_redirect_slug);
    end if;

    return null;
  end if;

  if not v_empresa.catalogo_publico_ativo then
    return null;
  end if;

  select coalesce(
    jsonb_agg(
      jsonb_build_object(
        'id', p.id,
        'slug', coalesce(p.slug, p.id::text),
        'nome', p.nome,
        'nome_exibicao', public.format_product_display_name(
          p.nome,
          p.categoria,
          p.cor,
          p.modelo,
          p.atributos
        ),
        'modelo', p.modelo,
        'cor', p.cor,
        'atributos', p.atributos,
        'categoria', p.categoria,
        'produto_pai_id', p.produto_pai_id,
        'valor_venda', p.valor_venda,
        'preco_avista', p.preco_avista,
        'preco_promocional', p.preco_promocional,
        'promocao_ate', p.promocao_ate,
        'quantidade_estoque', p.quantidade_estoque,
        'estoque_encomendado', p.estoque_encomendado,
        'previsao_entrega_em', p.previsao_entrega_em,
        'imagem_url', p.imagem_url,
        'fotos', p.fotos,
        'descricao', p.descricao
      )
      order by public.format_product_display_name(
        p.nome,
        p.categoria,
        p.cor,
        p.modelo,
        p.atributos
      ) asc
    ),
    '[]'::jsonb
  )
  into v_produtos
  from public.produtos p
  where p.empresa_id = v_empresa.id
    and p.ativo = true
    and p.deleted_at is null
    and p.excluido_em is null
    and (p.fornecedor is null or p.fornecedor <> '__migracao_legado_v1__')
    and (
      not v_empresa.ocultar_sem_estoque
      or p.quantidade_estoque > 0
      or p.estoque_encomendado > 0
    );

  return jsonb_build_object(
    'empresa', jsonb_build_object(
      'nome_fantasia', v_empresa.nome_fantasia,
      'slug', v_empresa.slug,
      'logo_url', v_empresa.logo_url,
      'whatsapp', v_empresa.whatsapp,
      'cidade', v_empresa.cidade,
      'ocultar_sem_estoque', v_empresa.ocultar_sem_estoque,
      'rodape_anuncio', v_empresa.rodape_anuncio
    ),
    'produtos', v_produtos
  );
end;
$$;

grant execute on function public.get_public_catalog(text) to anon, authenticated;

-- Atualiza sync_apply_batch para persistir atributos (jsonb) em produtos.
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
          id, empresa_id, nome, celular, referencia, observacoes, ativo, legacy_id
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
          raise exception 'ID e versão base são obrigatórios.' using errcode = '22023';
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
          raise exception 'Registro ausente ou versão conflitante.' using errcode = '40001';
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
            raise exception 'Registro ausente ou versão conflitante.' using errcode = '40001';
          end if;

          update public.clientes
          set ativo = false, deleted_at = now()
          where id = target_id and empresa_id = p_empresa_id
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
            )
            or (
              payload ? 'atributos'
              and payload->'atributos' is not null
              and jsonb_typeof(payload->'atributos') <> 'object'
            ) then
          raise exception 'Dados do produto inválidos.' using errcode = '22023';
        end if;

        insert into public.produtos (
          id, empresa_id, nome, categoria, fornecedor, cor, modelo, atributos,
          sku, codigo_barras, produto_pai_id, slug, preco_custo, valor_venda,
          preco_avista, preco_promocional, promocao_ate, quantidade_estoque,
          estoque_minimo, estoque_reservado, estoque_encomendado,
          previsao_entrega_em, ativo, imagem_url, fotos, descricao,
          anunciado_fb, anunciado_olx, anunciado_fb_em, anunciado_olx_em, excluido_em
        ) values (
          target_id,
          p_empresa_id,
          btrim(payload->>'nome'),
          payload->>'categoria',
          payload->>'fornecedor',
          nullif(btrim(payload->>'cor'), ''),
          nullif(btrim(payload->>'modelo'), ''),
          coalesce(
            case
              when payload ? 'atributos' and jsonb_typeof(payload->'atributos') = 'object'
                then payload->'atributos'
              else null
            end,
            '{}'::jsonb
          ),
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
          raise exception 'ID e versão base são obrigatórios.' using errcode = '22023';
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
            )
            or (
              payload ? 'atributos'
              and payload->'atributos' is not null
              and jsonb_typeof(payload->'atributos') <> 'object'
            ) then
          raise exception 'Dados do produto inválidos.' using errcode = '22023';
        end if;

        update public.produtos
        set nome = case when payload ? 'nome' then btrim(payload->>'nome') else nome end,
            categoria = case when payload ? 'categoria' then payload->>'categoria' else categoria end,
            fornecedor = case when payload ? 'fornecedor' then payload->>'fornecedor' else fornecedor end,
            cor = case when payload ? 'cor' then nullif(btrim(payload->>'cor'), '') else cor end,
            modelo = case when payload ? 'modelo' then nullif(btrim(payload->>'modelo'), '') else modelo end,
            atributos = case when payload ? 'atributos' then coalesce(payload->'atributos', '{}'::jsonb) else atributos end,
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
          raise exception 'Registro ausente ou versão conflitante.' using errcode = '40001';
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
            raise exception 'Registro ausente ou versão conflitante.' using errcode = '40001';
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
          raise exception 'ID e versão base são obrigatórios.' using errcode = '22023';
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
          raise exception 'Registro ausente ou versão conflitante.' using errcode = '40001';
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
