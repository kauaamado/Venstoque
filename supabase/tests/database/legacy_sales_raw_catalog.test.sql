begin;

create extension if not exists pgtap with schema extensions;
select plan(34);

select has_table(
  'app_private',
  'legacy_import_sources',
  'fontes legadas ficam no schema privado'
);
select has_table(
  'app_private',
  'legacy_sales_raw',
  'vendas brutas ficam no schema privado'
);
select has_function(
  'public',
  'legacy_catalog_source',
  array['uuid', 'text', 'bigint', 'text'],
  'RPC de catalogação existe'
);
select ok(
  not (
    select p.prosecdef
    from pg_proc p
    where p.oid =
      'public.legacy_catalog_source(uuid,text,bigint,text)'::regprocedure
  ),
  'RPC usa SECURITY INVOKER'
);
select ok(
  (
    select c.relrowsecurity
    from pg_class c
    where c.oid = 'app_private.legacy_import_sources'::regclass
  ),
  'RLS habilitado nas fontes'
);
select ok(
  (
    select c.relforcerowsecurity
    from pg_class c
    where c.oid = 'app_private.legacy_import_sources'::regclass
  ),
  'RLS forçado nas fontes'
);
select ok(
  (
    select c.relrowsecurity
    from pg_class c
    where c.oid = 'app_private.legacy_sales_raw'::regclass
  ),
  'RLS habilitado nas vendas brutas'
);
select ok(
  (
    select c.relforcerowsecurity
    from pg_class c
    where c.oid = 'app_private.legacy_sales_raw'::regclass
  ),
  'RLS forçado nas vendas brutas'
);
select ok(
  not has_function_privilege(
    'anon',
    'public.legacy_catalog_source(uuid,text,bigint,text)',
    'EXECUTE'
  ),
  'anon não executa a catalogação'
);
select ok(
  not has_function_privilege(
    'authenticated',
    'public.legacy_catalog_source(uuid,text,bigint,text)',
    'EXECUTE'
  ),
  'authenticated não executa a catalogação'
);
select ok(
  not exists (
    select 1
    from aclexplode(
      coalesce(
        (
          select p.proacl
          from pg_proc p
          where p.oid =
            'public.legacy_catalog_source(uuid,text,bigint,text)'::regprocedure
        ),
        acldefault(
          'f',
          (
            select p.proowner
            from pg_proc p
            where p.oid =
              'public.legacy_catalog_source(uuid,text,bigint,text)'::regprocedure
          )
        )
      )
    ) acl
    where acl.grantee = 0 and acl.privilege_type = 'EXECUTE'
  ),
  'PUBLIC não executa a catalogação'
);
select ok(
  has_function_privilege(
    'service_role',
    'public.legacy_catalog_source(uuid,text,bigint,text)',
    'EXECUTE'
  ),
  'somente service_role recebe execução administrativa'
);
select ok(
  not has_table_privilege(
    'anon',
    'app_private.legacy_import_sources',
    'SELECT'
  ),
  'anon não lê os documentos brutos'
);
select ok(
  not has_table_privilege(
    'authenticated',
    'app_private.legacy_import_sources',
    'SELECT'
  ),
  'authenticated não lê os documentos brutos'
);
select ok(
  not has_table_privilege(
    'authenticated',
    'app_private.legacy_sales_raw',
    'SELECT'
  ),
  'authenticated não lê as vendas brutas'
);
select ok(
  has_table_privilege(
    'service_role',
    'app_private.legacy_import_sources',
    'SELECT'
  ),
  'service_role pode conferir o catálogo'
);
select is(
  (
    select array_agg(role_name order by role_name)
    from (
      select unnest(policy.roles)::regrole::text as role_name
      from pg_policies policy
      where policy.schemaname = 'app_private'
        and policy.tablename = 'legacy_import_sources'
    ) roles
  ),
  array['service_role']::text[],
  'fonte bruta possui policy apenas para service_role'
);
select is(
  (
    select array_agg(role_name order by role_name)
    from (
      select unnest(policy.roles)::regrole::text as role_name
      from pg_policies policy
      where policy.schemaname = 'app_private'
        and policy.tablename = 'legacy_sales_raw'
    ) roles
  ),
  array['service_role']::text[],
  'vendas brutas possuem policy apenas para service_role'
);

insert into public.empresas (id, nome_fantasia)
values ('60000000-0000-4000-8000-000000000001', 'Empresa catálogo');
insert into public.clientes (id, empresa_id, nome, ativo, legacy_id)
values (
  '61000000-0000-4000-8000-000000000001',
  '60000000-0000-4000-8000-000000000001',
  'Cliente original',
  true,
  1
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
  legacy_id
) values (
  '62000000-0000-4000-8000-000000000001',
  '60000000-0000-4000-8000-000000000001',
  '61000000-0000-4000-8000-000000000001',
  to_timestamp(1785585600000::double precision / 1000),
  100,
  100,
  0,
  'a_vista',
  10
);

create temporary table legacy_catalog_test_input (document text not null);
insert into legacy_catalog_test_input (document) values (
  $json${"sales":[{"u":2026,"v":1785592800000,"w":100.0,"x":100.0,"y":"Produto original","z":1785585600000,"A":1,"B":"Cliente original ","C":"","D":0.0,"E":"Observação com espaço ","q":10}],"clients":[{"a":1,"b":"2026-08-01 10:00:00","c":"Cliente original","d":"","e":"","f":0.0,"g":0.0,"h":0}],"products":[]}$json$
);
grant select on legacy_catalog_test_input to service_role;

set local role service_role;

select throws_ok(
  $$
    select public.legacy_catalog_source(
      '60000000-0000-4000-8000-000000000001',
      'hash-invalido',
      octet_length(convert_to(document, 'UTF8')),
      document
    )
    from legacy_catalog_test_input
  $$,
  '22023',
  'SHA-256 inválido.',
  'hash inválido bloqueia qualquer escrita'
);

select is(
  (
    select (
      public.legacy_catalog_source(
        '60000000-0000-4000-8000-000000000001',
        encode(extensions.digest(convert_to(document, 'UTF8'), 'sha256'), 'hex'),
        octet_length(convert_to(document, 'UTF8')),
        document
      )->>'sales_count'
    )::integer
    from legacy_catalog_test_input
  ),
  1,
  'documento válido cataloga uma venda'
);
select is(
  (
    select count(*)
    from app_private.legacy_import_sources
    where empresa_id = '60000000-0000-4000-8000-000000000001'
  ),
  1::bigint,
  'fonte é gravada uma única vez'
);
select is(
  (
    select count(*)
    from app_private.legacy_sales_raw
    where empresa_id = '60000000-0000-4000-8000-000000000001'
  ),
  1::bigint,
  'venda bruta é gravada uma única vez'
);
select is(
  (
    select payload->>'B'
    from app_private.legacy_sales_raw
    where empresa_id = '60000000-0000-4000-8000-000000000001'
  ),
  'Cliente original ',
  'nome histórico preserva o espaço original'
);
select is(
  (
    select payload->>'E'
    from app_private.legacy_sales_raw
    where empresa_id = '60000000-0000-4000-8000-000000000001'
  ),
  'Observação com espaço ',
  'observação histórica preserva o espaço original'
);
select ok(
  (
    select audit_findings @> '["nome_cliente_com_espaco_de_borda"]'::jsonb
      and audit_findings @> '["observacao_com_espaco_de_borda"]'::jsonb
    from app_private.legacy_sales_raw
    where empresa_id = '60000000-0000-4000-8000-000000000001'
  ),
  'catálogo sinaliza diferenças sem alterar os valores'
);
select is(
  (
    select venda_id
    from app_private.legacy_sales_raw
    where empresa_id = '60000000-0000-4000-8000-000000000001'
  ),
  '62000000-0000-4000-8000-000000000001'::uuid,
  'q é vinculado à venda normalizada por legacy_id'
);
select is(
  (
    select (
      public.legacy_catalog_source(
        '60000000-0000-4000-8000-000000000001',
        encode(extensions.digest(convert_to(document, 'UTF8'), 'sha256'), 'hex'),
        octet_length(convert_to(document, 'UTF8')),
        document
      )->>'sales_count'
    )::integer
    from legacy_catalog_test_input
  ),
  1,
  'reexecução idempotente confirma o mesmo catálogo'
);
select is(
  (
    select count(*)
    from app_private.legacy_import_sources
    where empresa_id = '60000000-0000-4000-8000-000000000001'
  ),
  1::bigint,
  'reexecução não duplica a fonte'
);
select is(
  (
    select count(*)
    from app_private.legacy_sales_raw
    where empresa_id = '60000000-0000-4000-8000-000000000001'
  ),
  1::bigint,
  'reexecução não duplica a venda'
);

select throws_ok(
  $$
    with modified as (
      select jsonb_set(
        document::jsonb,
        '{sales,0,campo_extra}',
        'true'::jsonb
      )::text as document
      from legacy_catalog_test_input
    )
    select public.legacy_catalog_source(
      '60000000-0000-4000-8000-000000000001',
      encode(extensions.digest(convert_to(document, 'UTF8'), 'sha256'), 'hex'),
      octet_length(convert_to(document, 'UTF8')),
      document
    )
    from modified
  $$,
  '22023',
  'Uma venda não possui exatamente o contrato bruto esperado.',
  'campo adicional é rejeitado sem descarte silencioso'
);
select throws_ok(
  $$
    with modified as (
      select (document::jsonb #- '{sales,0,u}')::text as document
      from legacy_catalog_test_input
    )
    select public.legacy_catalog_source(
      '60000000-0000-4000-8000-000000000001',
      encode(extensions.digest(convert_to(document, 'UTF8'), 'sha256'), 'hex'),
      octet_length(convert_to(document, 'UTF8')),
      document
    )
    from modified
  $$,
  '22023',
  'Uma venda não possui exatamente o contrato bruto esperado.',
  'campo ausente é rejeitado sem invenção de valor'
);
select throws_ok(
  $$
    with modified as (
      select jsonb_set(
        document::jsonb,
        '{sales}',
        (document::jsonb->'sales') || (document::jsonb->'sales')
      )::text as document
      from legacy_catalog_test_input
    )
    select public.legacy_catalog_source(
      '60000000-0000-4000-8000-000000000001',
      encode(extensions.digest(convert_to(document, 'UTF8'), 'sha256'), 'hex'),
      octet_length(convert_to(document, 'UTF8')),
      document
    )
    from modified
  $$,
  '23505',
  'Há IDs de venda duplicados no documento.',
  'legacy_id duplicado aborta a transação'
);
select throws_ok(
  $$
    with modified as (
      select jsonb_set(
        document::jsonb,
        '{sales,0,x}',
        '101.0'::jsonb
      )::text as document
      from legacy_catalog_test_input
    )
    select public.legacy_catalog_source(
      '60000000-0000-4000-8000-000000000001',
      encode(extensions.digest(convert_to(document, 'UTF8'), 'sha256'), 'hex'),
      octet_length(convert_to(document, 'UTF8')),
      document
    )
    from modified
  $$,
  '22023',
  'Uma venda possui identificador ou valor inválido.',
  'entrada superior ao total é rejeitada'
);
select is(
  (
    select count(*)
    from public.vendas
    where empresa_id = '60000000-0000-4000-8000-000000000001'
  ),
  1::bigint,
  'catalogação não altera nem recria vendas operacionais'
);

select * from finish();
rollback;
