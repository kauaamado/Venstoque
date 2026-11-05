begin;

create extension if not exists pgtap with schema extensions;
select plan(18);

select has_function('public', 'sync_fornecedores_page',
  array['uuid', 'uuid', 'integer'], 'RPC de bootstrap de fornecedores existe');
select has_function('public', 'sync_apply_fornecedores_batch',
  array['uuid', 'jsonb'], 'RPC de lote de fornecedores existe');
select ok(
  has_function_privilege('authenticated',
    'public.sync_apply_fornecedores_batch(uuid, jsonb)', 'EXECUTE')
  and not has_function_privilege('anon',
    'public.sync_apply_fornecedores_batch(uuid, jsonb)', 'EXECUTE')
  and has_function_privilege('authenticated',
    'public.sync_fornecedores_page(uuid, uuid, integer)', 'EXECUTE')
  and not has_function_privilege('anon',
    'public.sync_fornecedores_page(uuid, uuid, integer)', 'EXECUTE'),
  'RPCs liberadas somente para authenticated'
);

insert into public.empresas (id, nome_fantasia) values
  ('a4000000-0000-4000-8000-000000000001', 'Empresa A'),
  ('b4000000-0000-4000-8000-000000000002', 'Empresa B');
insert into public.produtos (id, empresa_id, nome, fornecedor, ativo) values
  ('a4200000-0000-4000-8000-000000000001', 'a4000000-0000-4000-8000-000000000001', 'P1', 'Rasha', true);

set local role authenticated;
set local "request.jwt.claims" =
  '{"sub":"aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa","role":"authenticated","app_metadata":{"empresa_id":"a4000000-0000-4000-8000-000000000001"}}';

create temp table r (k text primary key, v jsonb);
grant all on r to authenticated;

insert into r select 'ins', public.sync_apply_fornecedores_batch(
  'a4000000-0000-4000-8000-000000000001',
  '[{"operation_id":"a4300000-0000-4000-8000-000000000001","operation":"insert","record_id":"a4100000-0000-4000-8000-000000000001","data":{"nome":"Rasha"}}]'::jsonb);

select is(
  (select v->0->>'status' || ':' || (v->0->>'row_version') from r where k = 'ins'),
  'success:1',
  'insert devolve success com row_version 1'
);

insert into r select 'ins2', public.sync_apply_fornecedores_batch(
  'a4000000-0000-4000-8000-000000000001',
  '[{"operation_id":"a4300000-0000-4000-8000-000000000001","operation":"insert","record_id":"a4100000-0000-4000-8000-000000000001","data":{"nome":"Rasha"}}]'::jsonb);
select is(
  (select v from r where k = 'ins2'),
  (select v from r where k = 'ins'),
  'reenvio do mesmo operation_id devolve o mesmo resultado'
);
select is((select count(*) from public.fornecedores), 1::bigint,
  'reenvio idempotente não cria segunda linha');

insert into r select 'dup', public.sync_apply_fornecedores_batch(
  'a4000000-0000-4000-8000-000000000001',
  '[{"operation_id":"a4300000-0000-4000-8000-000000000002","operation":"insert","record_id":"a4100000-0000-4000-8000-000000000002","data":{"nome":"Smart"}},
    {"operation_id":"a4300000-0000-4000-8000-000000000003","operation":"insert","record_id":"a4100000-0000-4000-8000-000000000003","data":{"nome":"smart "}}]'::jsonb);
select is(
  (select (v->0->>'status') || (v->1->>'status') || (v->0->>'record_id' = v->1->>'record_id')::text
   from r where k = 'dup'),
  'successsuccesstrue',
  'dois inserts equivalentes mesclam no mesmo record_id'
);
select is((select count(*) from public.fornecedores
  where lower(btrim(nome)) = 'smart'), 1::bigint,
  'só um fornecedor ativo para nomes equivalentes');

insert into r select 'blank', public.sync_apply_fornecedores_batch(
  'a4000000-0000-4000-8000-000000000001',
  '[{"operation_id":"a4300000-0000-4000-8000-000000000004","operation":"insert","data":{"nome":"   "}}]'::jsonb);
select is((select v->0->>'code' from r where k = 'blank'), '22023',
  'nome vazio é rejeitado com 22023');

insert into r select 'upd', public.sync_apply_fornecedores_batch(
  'a4000000-0000-4000-8000-000000000001',
  '[{"operation_id":"a4300000-0000-4000-8000-000000000005","operation":"update","record_id":"a4100000-0000-4000-8000-000000000001","base_row_version":1,"data":{"nome":"Rasha Ltda"}}]'::jsonb);
select is((select v->0->>'status' || ':' || (v->0->>'row_version') from r where k = 'upd'),
  'success:2', 'update com versão base correta incrementa a versão');

insert into r select 'stale', public.sync_apply_fornecedores_batch(
  'a4000000-0000-4000-8000-000000000001',
  '[{"operation_id":"a4300000-0000-4000-8000-000000000006","operation":"update","record_id":"a4100000-0000-4000-8000-000000000001","base_row_version":1,"data":{"nome":"Outro"}}]'::jsonb);
select is((select v->0->>'code' from r where k = 'stale'), '40001',
  'update com versão velha dá 40001');

insert into r select 'clash', public.sync_apply_fornecedores_batch(
  'a4000000-0000-4000-8000-000000000001',
  '[{"operation_id":"a4300000-0000-4000-8000-000000000007","operation":"update","record_id":"a4100000-0000-4000-8000-000000000001","base_row_version":2,"data":{"nome":"SMART"}}]'::jsonb);
select is((select v->0->>'code' from r where k = 'clash'), '23505',
  'update que colide com outro nome ativo dá 23505');

insert into r select 'del', public.sync_apply_fornecedores_batch(
  'a4000000-0000-4000-8000-000000000001',
  '[{"operation_id":"a4300000-0000-4000-8000-000000000008","operation":"delete","record_id":"a4100000-0000-4000-8000-000000000001","base_row_version":2},
    {"operation_id":"a4300000-0000-4000-8000-000000000009","operation":"delete","record_id":"a4100000-0000-4000-8000-000000000001","base_row_version":2}]'::jsonb);
select is(
  (select (v->0->>'status') || (v->1->>'status') from r where k = 'del'),
  'successsuccess',
  'delete é soft e a repetição é idempotente'
);
select is(
  (select fornecedor from public.produtos
   where id = 'a4200000-0000-4000-8000-000000000001'),
  'Rasha Ltda',
  'excluir fornecedor não altera produtos'
);

select is(
  (select count(*) from public.sync_fornecedores_page(
    'a4000000-0000-4000-8000-000000000001', null, 1)),
  1::bigint,
  'página respeita p_limit e omite excluídos'
);

insert into r select 'staledel', public.sync_apply_fornecedores_batch(
  'a4000000-0000-4000-8000-000000000001',
  '[{"operation_id":"a4300000-0000-4000-8000-000000000010","operation":"delete","record_id":"a4100000-0000-4000-8000-000000000002","base_row_version":99}]'::jsonb);
select is(
  (select v->0->>'status' from r where k = 'staledel')
  || ':' || (select (deleted_at is not null)::text from public.fornecedores
     where id = 'a4100000-0000-4000-8000-000000000002'),
  'success:true',
  'delete vence mesmo com versão base defasada'
);

select throws_ok(
  $$select public.sync_fornecedores_page('b4000000-0000-4000-8000-000000000002', null, 10)$$,
  '42501', null, 'tenant diferente não acessa o bootstrap'
);
select throws_ok(
  $$select public.sync_apply_fornecedores_batch('b4000000-0000-4000-8000-000000000002', '[]'::jsonb)$$,
  '42501', null, 'tenant diferente não acessa o lote'
);

select * from finish();
rollback;
