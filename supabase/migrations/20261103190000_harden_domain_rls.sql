-- Endurece o RLS do domínio e alinha os projetos remotos ao padrão do Sync V2.
--
-- Os projetos remotos foram criados antes do snapshot e mantinham policies
-- antigas: algumas valiam para `public` (inclusive `anon`), nenhuma exigia
-- `auth.uid()`, `auth.jwt()` era reavaliado por linha e `empresas` não tinha
-- policy. Esta migration recria as policies com os mesmos nomes, de forma
-- idempotente, em qualquer banco (local, Dev ou produção).

-- empresas: o usuário autenticado só enxerga a própria empresa.
drop policy if exists "Visualizar empresa atual" on public.empresas;
create policy "Visualizar empresa atual"
on public.empresas
for select
to authenticated
using (
  (select auth.uid()) is not null
  and id = (((select auth.jwt())->'app_metadata'->>'empresa_id')::uuid)
);

drop policy if exists "Isolar clientes por empresa" on public.clientes;
create policy "Isolar clientes por empresa"
on public.clientes
for all
to authenticated
using (
  (select auth.uid()) is not null
  and empresa_id = (((select auth.jwt())->'app_metadata'->>'empresa_id')::uuid)
)
with check (
  (select auth.uid()) is not null
  and empresa_id = (((select auth.jwt())->'app_metadata'->>'empresa_id')::uuid)
);

drop policy if exists "Isolar produtos por empresa" on public.produtos;
create policy "Isolar produtos por empresa"
on public.produtos
for all
to authenticated
using (
  (select auth.uid()) is not null
  and empresa_id = (((select auth.jwt())->'app_metadata'->>'empresa_id')::uuid)
)
with check (
  (select auth.uid()) is not null
  and empresa_id = (((select auth.jwt())->'app_metadata'->>'empresa_id')::uuid)
);

drop policy if exists "Isolar vendas por empresa" on public.vendas;
create policy "Isolar vendas por empresa"
on public.vendas
for all
to authenticated
using (
  (select auth.uid()) is not null
  and empresa_id = (((select auth.jwt())->'app_metadata'->>'empresa_id')::uuid)
)
with check (
  (select auth.uid()) is not null
  and empresa_id = (((select auth.jwt())->'app_metadata'->>'empresa_id')::uuid)
);

-- itens_venda tem empresa_id próprio (Sync V2), preenchido por trigger.
drop policy if exists "Isolar itens atraves da venda" on public.itens_venda;
create policy "Isolar itens atraves da venda"
on public.itens_venda
for all
to authenticated
using (
  (select auth.uid()) is not null
  and empresa_id = (((select auth.jwt())->'app_metadata'->>'empresa_id')::uuid)
)
with check (
  (select auth.uid()) is not null
  and empresa_id = (((select auth.jwt())->'app_metadata'->>'empresa_id')::uuid)
);

drop policy if exists "Isolar parcelas por empresa" on public.parcelas;
create policy "Isolar parcelas por empresa"
on public.parcelas
for all
to authenticated
using (
  (select auth.uid()) is not null
  and empresa_id = (((select auth.jwt())->'app_metadata'->>'empresa_id')::uuid)
)
with check (
  (select auth.uid()) is not null
  and empresa_id = (((select auth.jwt())->'app_metadata'->>'empresa_id')::uuid)
);

-- Função de event trigger criada pela plataforma ("auto-habilitar RLS").
-- Não precisa ser exposta via RPC; existe só em projetos hospedados.
do $$
begin
  if exists (
    select 1
    from pg_catalog.pg_proc p
    join pg_catalog.pg_namespace n on n.oid = p.pronamespace
    where n.nspname = 'public'
      and p.proname = 'rls_auto_enable'
      and p.pronargs = 0
  ) then
    revoke execute on function public.rls_auto_enable() from public, anon, authenticated;
  end if;
end;
$$;
