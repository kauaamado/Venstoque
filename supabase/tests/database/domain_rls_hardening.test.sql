begin;

create extension if not exists pgtap with schema extensions;
select plan(14);

-- Fixtures determinísticas: duas empresas com um cliente cada.
insert into public.empresas (id, nome_fantasia) values
  ('a1000000-0000-4000-8000-000000000001', 'Empresa A'),
  ('b2000000-0000-4000-8000-000000000002', 'Empresa B');

insert into public.clientes (id, empresa_id, nome) values
  ('a1100000-0000-4000-8000-000000000001', 'a1000000-0000-4000-8000-000000000001', 'Cliente A'),
  ('b2200000-0000-4000-8000-000000000002', 'b2000000-0000-4000-8000-000000000002', 'Cliente B');

-- Todas as policies do domínio valem só para authenticated.
select is(
  (
    select count(*)
    from pg_catalog.pg_policies
    where schemaname = 'public'
      and tablename in ('empresas', 'clientes', 'produtos', 'vendas', 'itens_venda', 'parcelas')
      and roles <> '{authenticated}'::name[]
  ),
  0::bigint,
  'policies do domínio valem somente para authenticated'
);
select is(
  (
    select count(*)
    from pg_catalog.pg_policies
    where schemaname = 'public'
      and tablename in ('empresas', 'clientes', 'produtos', 'vendas', 'itens_venda', 'parcelas')
      and qual not like '%auth.uid()%'
  ),
  0::bigint,
  'policies do domínio exigem auth.uid()'
);
select policies_are(
  'public',
  'empresas',
  array['Visualizar empresa atual'],
  'empresas tem policy de leitura da própria empresa'
);
select is(
  (
    select count(*)
    from pg_catalog.pg_policies
    where schemaname = 'public'
      and tablename = 'itens_venda'
      and qual like '%venda_id%'
  ),
  0::bigint,
  'itens_venda filtra pelo próprio empresa_id'
);

-- anon não enxerga nada.
set local role anon;
set local "request.jwt.claims" =
  '{"role":"anon","app_metadata":{"empresa_id":"a1000000-0000-4000-8000-000000000001"}}';
select is((select count(*) from public.clientes), 0::bigint, 'anon não lê clientes');
select is((select count(*) from public.empresas), 0::bigint, 'anon não lê empresas');

-- authenticated sem sub (sem auth.uid()) não enxerga nada.
set local role authenticated;
set local "request.jwt.claims" =
  '{"role":"authenticated","app_metadata":{"empresa_id":"a1000000-0000-4000-8000-000000000001"}}';
select is((select count(*) from public.clientes), 0::bigint, 'sessão sem auth.uid() não lê clientes');

-- authenticated sem empresa_id não enxerga nada.
set local "request.jwt.claims" =
  '{"sub":"aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa","role":"authenticated","app_metadata":{}}';
select is((select count(*) from public.clientes), 0::bigint, 'sessão sem empresa_id não lê clientes');

-- user_metadata nunca autoriza.
set local "request.jwt.claims" =
  '{"sub":"aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa","role":"authenticated","app_metadata":{},"user_metadata":{"empresa_id":"a1000000-0000-4000-8000-000000000001"}}';
select is((select count(*) from public.clientes), 0::bigint, 'user_metadata não autoriza acesso');

-- Usuário da empresa A enxerga só a empresa A.
set local "request.jwt.claims" =
  '{"sub":"aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa","role":"authenticated","app_metadata":{"empresa_id":"a1000000-0000-4000-8000-000000000001"}}';
select is((select count(*) from public.clientes), 1::bigint, 'tenant A lê apenas o próprio cliente');
select is(
  (select id from public.empresas),
  'a1000000-0000-4000-8000-000000000001'::uuid,
  'tenant A lê apenas a própria empresa'
);
select throws_ok(
  $$
    insert into public.clientes (empresa_id, nome)
    values ('b2000000-0000-4000-8000-000000000002', 'Invasor')
  $$,
  '42501',
  null,
  'tenant A não insere cliente na empresa B'
);
select throws_ok(
  $$
    update public.clientes
    set empresa_id = 'b2000000-0000-4000-8000-000000000002'
    where id = 'a1100000-0000-4000-8000-000000000001'
  $$,
  '42501',
  null,
  'tenant A não move cliente para a empresa B'
);

-- Tentativa de alterar o cliente da empresa B não afeta nenhuma linha.
update public.clientes
set nome = 'Alterado'
where id = 'b2200000-0000-4000-8000-000000000002';

reset role;
select is(
  (select nome from public.clientes where id = 'b2200000-0000-4000-8000-000000000002'),
  'Cliente B'::varchar,
  'tenant A não altera cliente da empresa B'
);

select * from finish();
rollback;
