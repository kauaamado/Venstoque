create table app_private.legacy_import_sources (
  id uuid primary key default gen_random_uuid(),
  empresa_id uuid not null references public.empresas(id) on delete cascade,
  source_sha256 text not null,
  source_bytes bigint not null,
  source_document text not null,
  sales_count integer not null,
  created_at timestamptz not null default now(),
  constraint legacy_import_sources_sha256_format_check
    check (source_sha256 ~ '^[0-9a-f]{64}$'),
  constraint legacy_import_sources_bytes_check
    check (source_bytes > 0),
  constraint legacy_import_sources_sales_count_check
    check (sales_count >= 0),
  constraint legacy_import_sources_hash_check
    check (
      encode(
        extensions.digest(convert_to(source_document, 'UTF8'), 'sha256'),
        'hex'
      ) = source_sha256
    ),
  constraint legacy_import_sources_byte_length_check
    check (octet_length(convert_to(source_document, 'UTF8')) = source_bytes),
  constraint legacy_import_sources_empresa_hash_key
    unique (empresa_id, source_sha256)
);

create table app_private.legacy_sales_raw (
  source_id uuid not null
    references app_private.legacy_import_sources(id) on delete cascade,
  source_index integer not null,
  empresa_id uuid not null references public.empresas(id) on delete cascade,
  legacy_id integer not null,
  payload jsonb not null,
  payload_sha256 text not null,
  venda_id uuid references public.vendas(id) on delete set null,
  audit_findings jsonb not null default '[]'::jsonb,
  created_at timestamptz not null default now(),
  primary key (source_id, source_index),
  constraint legacy_sales_raw_source_legacy_key
    unique (source_id, legacy_id),
  constraint legacy_sales_raw_source_index_check
    check (source_index > 0),
  constraint legacy_sales_raw_payload_object_check
    check (jsonb_typeof(payload) = 'object'),
  constraint legacy_sales_raw_payload_id_check
    check ((payload->>'q')::integer = legacy_id),
  constraint legacy_sales_raw_payload_sha256_format_check
    check (payload_sha256 ~ '^[0-9a-f]{64}$'),
  constraint legacy_sales_raw_payload_sha256_check
    check (
      encode(
        extensions.digest(convert_to(payload::text, 'UTF8'), 'sha256'),
        'hex'
      ) = payload_sha256
    ),
  constraint legacy_sales_raw_audit_findings_check
    check (jsonb_typeof(audit_findings) = 'array')
);

create index legacy_import_sources_empresa_created_idx
  on app_private.legacy_import_sources (empresa_id, created_at desc, id);
create index legacy_sales_raw_empresa_legacy_idx
  on app_private.legacy_sales_raw (empresa_id, legacy_id);
create index legacy_sales_raw_venda_id_idx
  on app_private.legacy_sales_raw (venda_id)
  where venda_id is not null;

alter table app_private.legacy_import_sources enable row level security;
alter table app_private.legacy_import_sources force row level security;
alter table app_private.legacy_sales_raw enable row level security;
alter table app_private.legacy_sales_raw force row level security;

create policy legacy_import_sources_service_role_policy
on app_private.legacy_import_sources
for all
to service_role
using (true)
with check (true);

create policy legacy_sales_raw_service_role_policy
on app_private.legacy_sales_raw
for all
to service_role
using (true)
with check (true);

revoke all on table app_private.legacy_import_sources
from public, anon, authenticated;
revoke all on table app_private.legacy_sales_raw
from public, anon, authenticated;
grant usage on schema app_private to service_role;
grant select on table public.vendas to service_role;
grant select, insert on table app_private.legacy_import_sources
to service_role;
grant select, insert on table app_private.legacy_sales_raw
to service_role;
grant update (venda_id) on table app_private.legacy_sales_raw
to service_role;

create function public.legacy_catalog_source(
  p_empresa_id uuid,
  p_source_sha256 text,
  p_source_bytes bigint,
  p_source_document text
)
returns jsonb
language plpgsql
security invoker
set search_path = pg_catalog
as $$
declare
  source_json jsonb;
  current_source_id uuid;
  source_sales_count integer;
  inserted_sales_count integer;
  linked_sales_count integer;
begin
  if p_empresa_id is null
      or p_source_document is null
      or p_source_sha256 is null
      or p_source_bytes is null then
    raise exception 'Parâmetros obrigatórios ausentes.' using errcode = '22023';
  end if;

  if lower(p_source_sha256) !~ '^[0-9a-f]{64}$' then
    raise exception 'SHA-256 inválido.' using errcode = '22023';
  end if;
  if p_source_bytes <= 0
      or octet_length(convert_to(p_source_document, 'UTF8')) <> p_source_bytes then
    raise exception 'Tamanho do documento divergente.' using errcode = '22023';
  end if;
  if encode(
        extensions.digest(convert_to(p_source_document, 'UTF8'), 'sha256'),
        'hex'
      ) <> lower(p_source_sha256) then
    raise exception 'SHA-256 não corresponde ao documento.'
      using errcode = '22023';
  end if;

  begin
    source_json := p_source_document::jsonb;
  exception
    when others then
      raise exception 'Documento JSON inválido.' using errcode = '22023';
  end;

  if jsonb_typeof(source_json) <> 'object'
      or not source_json ?& array['sales', 'clients', 'products']
      or (select count(*) from jsonb_object_keys(source_json)) <> 3
      or jsonb_typeof(source_json->'sales') <> 'array'
      or jsonb_typeof(source_json->'clients') <> 'array'
      or jsonb_typeof(source_json->'products') <> 'array' then
    raise exception 'Estrutura raiz do legado inválida.' using errcode = '22023';
  end if;

  source_sales_count := jsonb_array_length(source_json->'sales');

  if exists (
    select 1
    from jsonb_array_elements(source_json->'sales') with ordinality as entry(sale, index)
    where jsonb_typeof(sale) <> 'object'
      or not sale ?& array['u', 'v', 'w', 'x', 'y', 'z', 'A', 'B', 'C', 'D', 'E', 'q']
      or (select count(*) from jsonb_object_keys(sale)) <> 12
      or jsonb_typeof(sale->'u') <> 'number'
      or jsonb_typeof(sale->'v') <> 'number'
      or jsonb_typeof(sale->'w') <> 'number'
      or jsonb_typeof(sale->'x') <> 'number'
      or jsonb_typeof(sale->'y') <> 'string'
      or jsonb_typeof(sale->'z') <> 'number'
      or jsonb_typeof(sale->'A') <> 'number'
      or jsonb_typeof(sale->'B') <> 'string'
      or jsonb_typeof(sale->'C') <> 'string'
      or jsonb_typeof(sale->'D') <> 'number'
      or jsonb_typeof(sale->'E') <> 'string'
      or jsonb_typeof(sale->'q') <> 'number'
  ) then
    raise exception 'Uma venda não possui exatamente o contrato bruto esperado.'
      using errcode = '22023';
  end if;

  begin
    if exists (
      select 1
      from jsonb_array_elements(source_json->'sales') as entry(sale)
      where (sale->>'u')::numeric % 1 <> 0
        or (sale->>'v')::numeric % 1 <> 0
        or (sale->>'z')::numeric % 1 <> 0
        or (sale->>'A')::numeric % 1 <> 0
        or (sale->>'q')::numeric % 1 <> 0
        or (sale->>'w')::numeric * 100 % 1 <> 0
        or (sale->>'x')::numeric * 100 % 1 <> 0
        or (sale->>'D')::numeric * 100 % 1 <> 0
        or (sale->>'w')::numeric < 0
        or (sale->>'x')::numeric < 0
        or (sale->>'x')::numeric > (sale->>'w')::numeric
        or (sale->>'D')::numeric < 0
    ) then
      raise exception 'Uma venda possui identificador ou valor inválido.'
        using errcode = '22023';
    end if;
  exception
    when invalid_text_representation or numeric_value_out_of_range then
      raise exception 'Uma venda possui número inválido.' using errcode = '22023';
  end;

  if exists (
    select 1
    from jsonb_array_elements(source_json->'sales') as entry(sale)
    group by (sale->>'q')::numeric
    having count(*) > 1
  ) then
    raise exception 'Há IDs de venda duplicados no documento.'
      using errcode = '23505';
  end if;

  insert into app_private.legacy_import_sources (
    empresa_id,
    source_sha256,
    source_bytes,
    source_document,
    sales_count
  ) values (
    p_empresa_id,
    lower(p_source_sha256),
    p_source_bytes,
    p_source_document,
    source_sales_count
  )
  on conflict (empresa_id, source_sha256) do nothing
  returning id into current_source_id;

  if current_source_id is null then
    select source.id
    into current_source_id
    from app_private.legacy_import_sources source
    where source.empresa_id = p_empresa_id
      and source.source_sha256 = lower(p_source_sha256)
      and source.source_bytes = p_source_bytes
      and source.source_document = p_source_document
      and source.sales_count = source_sales_count;

    if current_source_id is null then
      raise exception 'A fonte já existe com conteúdo incompatível.'
        using errcode = '23505';
    end if;
  end if;

  insert into app_private.legacy_sales_raw (
    source_id,
    source_index,
    empresa_id,
    legacy_id,
    payload,
    payload_sha256,
    venda_id,
    audit_findings
  )
  select
    current_source_id,
    entry.index::integer,
    p_empresa_id,
    (entry.sale->>'q')::integer,
    entry.sale,
    encode(
      extensions.digest(convert_to(entry.sale::text, 'UTF8'), 'sha256'),
      'hex'
    ),
    sale_row.id,
    audit.findings
  from jsonb_array_elements(source_json->'sales') with ordinality
    as entry(sale, index)
  left join public.vendas sale_row
    on sale_row.empresa_id = p_empresa_id
    and sale_row.legacy_id = (entry.sale->>'q')::integer
  left join lateral (
    select client->>'c' as name
    from jsonb_array_elements(source_json->'clients') as clients(client)
    where (client->>'a')::integer = (entry.sale->>'A')::integer
    limit 1
  ) source_client on true
  cross join lateral (
    select coalesce(jsonb_agg(finding order by finding), '[]'::jsonb) as findings
    from (
      values
        (
          'cliente_sintetico_consumidor_final'::text,
          (entry.sale->>'A')::integer = 0
            and entry.sale->>'B' = ''
            and entry.sale->>'C' = ''
        ),
        (
          'cliente_referenciado_ausente'::text,
          source_client.name is null
            and not (
              (entry.sale->>'A')::integer = 0
              and entry.sale->>'B' = ''
              and entry.sale->>'C' = ''
            )
        ),
        (
          'nome_cliente_divergente'::text,
          source_client.name is not null
            and btrim(source_client.name) <> btrim(entry.sale->>'B')
        ),
        (
          'nome_cliente_com_espaco_de_borda'::text,
          entry.sale->>'B' <> btrim(entry.sale->>'B')
        ),
        ('descricao_vazia'::text, entry.sale->>'y' = ''),
        (
          'observacao_com_espaco_de_borda'::text,
          entry.sale->>'E' <> btrim(entry.sale->>'E')
        ),
        (
          'parcelamento_requer_revisao_manual'::text,
          (entry.sale->>'x')::numeric < (entry.sale->>'w')::numeric
        ),
        (
          'ano_u_diverge_ano_z_utc'::text,
          (entry.sale->>'u')::integer <>
            extract(
              year from to_timestamp((entry.sale->>'z')::double precision / 1000)
              at time zone 'UTC'
            )::integer
        ),
        (
          'timestamp_v_anterior_z'::text,
          (entry.sale->>'v')::bigint < (entry.sale->>'z')::bigint
        )
    ) as candidate(finding, applies)
    where applies
  ) audit
  on conflict (source_id, source_index) do nothing;

  if exists (
    select 1
    from jsonb_array_elements(source_json->'sales') with ordinality
      as entry(sale, index)
    left join app_private.legacy_sales_raw raw
      on raw.source_id = current_source_id
      and raw.source_index = entry.index::integer
    where raw.source_id is null
      or raw.empresa_id <> p_empresa_id
      or raw.legacy_id <> (entry.sale->>'q')::integer
      or raw.payload is distinct from entry.sale
  ) then
    raise exception 'O catálogo existente diverge do documento.'
      using errcode = '23505';
  end if;

  update app_private.legacy_sales_raw raw
  set venda_id = sale_row.id
  from public.vendas sale_row
  where raw.source_id = current_source_id
    and raw.venda_id is null
    and sale_row.empresa_id = p_empresa_id
    and sale_row.legacy_id = raw.legacy_id;

  select count(*)::integer,
         count(*) filter (where raw.venda_id is not null)::integer
  into inserted_sales_count, linked_sales_count
  from app_private.legacy_sales_raw raw
  where raw.source_id = current_source_id;

  if inserted_sales_count <> source_sales_count then
    raise exception 'O catálogo não contém todas as vendas.'
      using errcode = '23514';
  end if;

  return jsonb_build_object(
    'source_id', current_source_id,
    'source_sha256', lower(p_source_sha256),
    'sales_count', inserted_sales_count,
    'linked_sales_count', linked_sales_count,
    'unlinked_sales_count', inserted_sales_count - linked_sales_count
  );
end
$$;

revoke all on function public.legacy_catalog_source(uuid, text, bigint, text)
from public, anon, authenticated;
grant execute on function public.legacy_catalog_source(uuid, text, bigint, text)
to service_role;
