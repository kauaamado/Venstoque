begin;

create extension if not exists pgtap with schema extensions;
select plan(11);

select has_table('public', 'fornecedores', 'tabela fornecedores existe');

insert into public.empresas (id, nome_fantasia) values
  ('a3000000-0000-4000-8000-000000000001', 'Empresa A'),
  ('b3000000-0000-4000-8000-000000000002', 'Empresa B');

insert into public.fornecedores (id, empresa_id, nome) values
  ('a3100000-0000-4000-8000-000000000001', 'a3000000-0000-4000-8000-000000000001', 'Fornecedor A'),
  ('b3100000-0000-4000-8000-000000000002', 'b3000000-0000-4000-8000-000000000002', 'Fornecedor B');

-- Seed: copia exatamente o insert ... select da migration.
insert into public.produtos (id, empresa_id, nome, fornecedor, ativo) values
  ('a3200000-0000-4000-8000-000000000001', 'a3000000-0000-4000-8000-000000000001', 'P1', 'Rasha', true),
  ('a3200000-0000-4000-8000-000000000002', 'a3000000-0000-4000-8000-000000000001', 'P2', 'rasha ', true),
  ('a3200000-0000-4000-8000-000000000003', 'a3000000-0000-4000-8000-000000000001', 'P3', '', true),
  ('a3200000-0000-4000-8000-000000000004', 'a3000000-0000-4000-8000-000000000001', 'P4', null, true);

delete from public.fornecedores where nome = 'Fornecedor A';
insert into public.fornecedores (empresa_id, nome)
select p.empresa_id, min(btrim(p.fornecedor) collate "C")
from public.produtos p
where nullif(btrim(p.fornecedor), '') is not null
  and p.deleted_at is null
group by p.empresa_id, lower(btrim(p.fornecedor));

select is(
  (select array_agg(nome::text order by nome) from public.fornecedores
   where empresa_id = 'a3000000-0000-4000-8000-000000000001'),
  array['Rasha'],
  'seed gera um fornecedor por nome equivalente e ignora vazio e nulo'
);

select throws_ok(
  $$insert into public.fornecedores (empresa_id, nome)
    values ('a3000000-0000-4000-8000-000000000001', '   ')$$,
  '23514',
  null,
  'nome vazio viola o check'
);
select throws_ok(
  $$insert into public.fornecedores (empresa_id, nome)
    values ('a3000000-0000-4000-8000-000000000001', 'RASHA')$$,
  '23505',
  null,
  'nome ativo duplicado (sem distinção de caixa) viola o unique'
);

update public.fornecedores set nome = 'Rasha Ltda'
where empresa_id = 'a3000000-0000-4000-8000-000000000001';
select is(
  (select row_version from public.fornecedores
   where empresa_id = 'a3000000-0000-4000-8000-000000000001'),
  2::bigint,
  'update de nome incrementa row_version'
);

select is(
  (select count(*) from pg_catalog.pg_policies
   where schemaname = 'public' and tablename = 'fornecedores'
     and roles = '{authenticated}'::name[]
     and qual like '%auth.uid()%' and with_check like '%auth.uid()%'),
  1::bigint,
  'policy exige authenticated, auth.uid(), USING e WITH CHECK'
);

set local role authenticated;
set local "request.jwt.claims" =
  '{"sub":"aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa","role":"authenticated","app_metadata":{"empresa_id":"a3000000-0000-4000-8000-000000000001"}}';

select is(
  (select count(*) from public.fornecedores),
  1::bigint,
  'autenticado enxerga somente os fornecedores da própria empresa'
);
select throws_ok(
  $$insert into public.fornecedores (empresa_id, nome)
    values ('b3000000-0000-4000-8000-000000000002', 'Invasor')$$,
  '42501',
  null,
  'insert em outra empresa é rejeitado pelo RLS'
);
select is(
  (select count(*) from public.fornecedores
   where empresa_id = 'b3000000-0000-4000-8000-000000000002'),
  0::bigint,
  'empresa B não é visível para a empresa A'
);

reset role;
set local role anon;
select throws_ok(
  $$select count(*) from public.fornecedores$$,
  '42501',
  null,
  'anon não lê fornecedores'
);

reset role;
select is(
  (select count(*) from pg_catalog.pg_trigger t
   where t.tgrelid = 'public.fornecedores'::regclass
     and t.tgname = 'fornecedores_sync_metadata'),
  1::bigint,
  'trigger de metadata de sync existe'
);

select * from finish();
rollback;
