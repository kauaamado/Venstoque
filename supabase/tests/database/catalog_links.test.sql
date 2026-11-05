begin;

create extension if not exists pgtap with schema extensions;
select plan(17);

insert into public.empresas (id, nome_fantasia) values
  ('a6000000-0000-4000-8000-000000000001', 'Empresa A'),
  ('b6000000-0000-4000-8000-000000000002', 'Empresa B');
insert into public.fornecedores (id, empresa_id, nome) values
  ('a6100000-0000-4000-8000-000000000001', 'a6000000-0000-4000-8000-000000000001', 'Rasha'),
  ('b6100000-0000-4000-8000-000000000002', 'b6000000-0000-4000-8000-000000000002', 'Rasha');
insert into public.categorias (id, empresa_id, nome) values
  ('a6200000-0000-4000-8000-000000000001', 'a6000000-0000-4000-8000-000000000001', 'Copos'),
  ('b6200000-0000-4000-8000-000000000002', 'b6000000-0000-4000-8000-000000000002', 'Copos');

insert into public.produtos (id, empresa_id, nome, fornecedor, categoria, ativo) values
  ('a6300000-0000-4000-8000-000000000001', 'a6000000-0000-4000-8000-000000000001', 'P1', ' rasha ', 'COPOS', true),
  ('a6300000-0000-4000-8000-000000000002', 'a6000000-0000-4000-8000-000000000001', 'P2', 'Desconhecido', 'Outra', true),
  ('b6300000-0000-4000-8000-000000000003', 'b6000000-0000-4000-8000-000000000002', 'P3', 'Rasha', 'Copos', true);

select is(
  (select fornecedor_id::text || ':' || categoria_id::text from public.produtos
   where id = 'a6300000-0000-4000-8000-000000000001'),
  'a6100000-0000-4000-8000-000000000001:a6200000-0000-4000-8000-000000000001',
  'insert resolve fornecedor_id e categoria_id pelo nome, sem distinção de caixa'
);
select ok(
  (select fornecedor_id is null and categoria_id is null from public.produtos
   where id = 'a6300000-0000-4000-8000-000000000002'),
  'nome sem catálogo deixa os IDs nulos e preserva o texto'
);
select is(
  (select fornecedor_id::text from public.produtos
   where id = 'b6300000-0000-4000-8000-000000000003'),
  'b6100000-0000-4000-8000-000000000002',
  'a resolução respeita a empresa do produto'
);

update public.produtos set fornecedor = 'Rasha'
where id = 'a6300000-0000-4000-8000-000000000002';
select is(
  (select fornecedor_id::text from public.produtos
   where id = 'a6300000-0000-4000-8000-000000000002'),
  'a6100000-0000-4000-8000-000000000001',
  'update do texto re-resolve o fornecedor_id'
);

select is(
  (select row_version from public.produtos where id = 'a6300000-0000-4000-8000-000000000001'),
  1::bigint,
  'versão do produto ainda é 1 antes da renomeação'
);

update public.fornecedores set nome = 'Rasha Ltda'
where id = 'a6100000-0000-4000-8000-000000000001';
select is(
  (select fornecedor from public.produtos where id = 'a6300000-0000-4000-8000-000000000001'),
  'Rasha Ltda',
  'renomear o fornecedor propaga o nome aos produtos vinculados'
);
select is(
  (select fornecedor_id::text from public.produtos where id = 'a6300000-0000-4000-8000-000000000001'),
  'a6100000-0000-4000-8000-000000000001',
  'o vínculo se mantém após a renomeação'
);
select is(
  (select row_version from public.produtos where id = 'a6300000-0000-4000-8000-000000000001'),
  2::bigint,
  'a propagação gera nova versão do produto para o sync'
);
select is(
  (select fornecedor from public.produtos where id = 'b6300000-0000-4000-8000-000000000003'),
  'Rasha',
  'produtos de outra empresa não são afetados'
);

update public.categorias set nome = 'Canecas'
where id = 'a6200000-0000-4000-8000-000000000001';
select is(
  (select categoria from public.produtos where id = 'a6300000-0000-4000-8000-000000000001'),
  'Canecas',
  'renomear a categoria propaga o nome aos produtos vinculados'
);

update public.fornecedores set deleted_at = now()
where id = 'a6100000-0000-4000-8000-000000000001';
select is(
  (select fornecedor from public.produtos where id = 'a6300000-0000-4000-8000-000000000001'),
  'Rasha Ltda',
  'excluir o fornecedor preserva o texto nos produtos'
);

-- Produto enviado antes do item de catálogo.
insert into public.empresas (id, nome_fantasia)
values ('c6000000-0000-4000-8000-000000000003', 'Empresa C');
insert into public.produtos (id, empresa_id, nome, fornecedor, categoria, ativo)
values ('c6300000-0000-4000-8000-000000000001', 'c6000000-0000-4000-8000-000000000003', 'P4', 'Acme', 'Mesas', true);

select ok(
  (select fornecedor_id is null and categoria_id is null from public.produtos
   where id = 'c6300000-0000-4000-8000-000000000001'),
  'produto criado antes do catálogo fica sem vínculo'
);

insert into public.fornecedores (id, empresa_id, nome)
values ('c6100000-0000-4000-8000-000000000001', 'c6000000-0000-4000-8000-000000000003', 'ACME');
insert into public.categorias (id, empresa_id, nome)
values ('c6200000-0000-4000-8000-000000000001', 'c6000000-0000-4000-8000-000000000003', 'Mesas');

select is(
  (select fornecedor_id::text || ':' || categoria_id::text from public.produtos
   where id = 'c6300000-0000-4000-8000-000000000001'),
  'c6100000-0000-4000-8000-000000000001:c6200000-0000-4000-8000-000000000001',
  'criar o item de catálogo religa os produtos que já usam o nome'
);
select is(
  (select row_version from public.produtos where id = 'c6300000-0000-4000-8000-000000000001'),
  1::bigint,
  'mudança só de vínculo não gera nova versão do produto'
);

update public.fornecedores set nome = 'Acme Ltda'
where id = 'c6100000-0000-4000-8000-000000000001';
select is(
  (select fornecedor from public.produtos where id = 'c6300000-0000-4000-8000-000000000001'),
  'Acme Ltda',
  'renomear propaga também aos produtos religados depois'
);

update public.fornecedores set deleted_at = now()
where id = 'c6100000-0000-4000-8000-000000000001';
select ok(
  (select fornecedor_id is null from public.produtos
   where id = 'c6300000-0000-4000-8000-000000000001'),
  'excluir o item desfaz o vínculo dos produtos'
);

insert into public.fornecedores (id, empresa_id, nome)
values ('c6100000-0000-4000-8000-000000000009', 'c6000000-0000-4000-8000-000000000003', 'Acme Ltda');
select is(
  (select fornecedor_id::text from public.produtos where id = 'c6300000-0000-4000-8000-000000000001'),
  'c6100000-0000-4000-8000-000000000009',
  'recriar o mesmo nome religa os produtos ao novo item'
);

select * from finish();
rollback;
