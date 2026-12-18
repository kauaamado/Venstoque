-- Estende public.sync_apply_batch para persistir os campos de mídia, cor,
-- descrição e anúncios de public.produtos em insert e update.
-- Em update, campos ausentes no payload preservam o valor atual no banco,
-- evitando que clientes antigos sobrescrevam fotos/atributos editados no painel.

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
          preco_custo,
          valor_venda,
          quantidade_estoque,
          ativo,
          imagem_url,
          fotos,
          descricao,
          anunciado_fb,
          anunciado_olx
        ) values (
          target_id,
          p_empresa_id,
          btrim(payload->>'nome'),
          payload->>'categoria',
          payload->>'fornecedor',
          nullif(btrim(payload->>'cor'), ''),
          coalesce((payload->>'preco_custo')::numeric, 0),
          coalesce((payload->>'valor_venda')::numeric, 0),
          coalesce((payload->>'quantidade_estoque')::integer, 0),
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
          coalesce((payload->>'anunciado_olx')::boolean, false)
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
            preco_custo = case when payload ? 'preco_custo' then (payload->>'preco_custo')::numeric else preco_custo end,
            valor_venda = case when payload ? 'valor_venda' then (payload->>'valor_venda')::numeric else valor_venda end,
            quantidade_estoque = case when payload ? 'quantidade_estoque' then (payload->>'quantidade_estoque')::integer else quantidade_estoque end,
            ativo = case when payload ? 'ativo' then (payload->>'ativo')::boolean else ativo end,
            imagem_url = case when payload ? 'imagem_url' then nullif(btrim(payload->>'imagem_url'), '') else imagem_url end,
            fotos = case when payload ? 'fotos' then coalesce(payload->'fotos', '[]'::jsonb) else fotos end,
            descricao = case when payload ? 'descricao' then nullif(btrim(payload->>'descricao'), '') else descricao end,
            anunciado_fb = case when payload ? 'anunciado_fb' then coalesce((payload->>'anunciado_fb')::boolean, false) else anunciado_fb end,
            anunciado_olx = case when payload ? 'anunciado_olx' then coalesce((payload->>'anunciado_olx')::boolean, false) else anunciado_olx end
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
              deleted_at = now()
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
