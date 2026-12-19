-- Fase 1: Evolução de Schema (Produtos, Empresas, Slugs 301, Stock Ledger, Audit Log e RPC Pública Segura)

-- 1. Evolução de public.empresas
alter table public.empresas
  add column if not exists slug varchar,
  add column if not exists logo_url text,
  add column if not exists whatsapp varchar,
  add column if not exists cidade varchar,
  add column if not exists taxa_operacional_padrao numeric(6,4) not null default 0,
  add column if not exists catalogo_publico_ativo boolean not null default false,
  add column if not exists ocultar_sem_estoque boolean not null default false,
  add column if not exists permitir_estoque_negativo boolean not null default false,
  add column if not exists rodape_anuncio text,
  add column if not exists cota_storage_mb integer not null default 200;

create unique index if not exists empresas_slug_unique_idx
  on public.empresas (lower(slug))
  where slug is not null;

-- Permitir que o usuário autenticado atualize a própria empresa
drop policy if exists "Atualizar empresa atual" on public.empresas;
create policy "Atualizar empresa atual"
on public.empresas
for update
to authenticated
using (
  (select auth.uid()) is not null
  and id = (((select auth.jwt())->'app_metadata'->>'empresa_id')::uuid)
)
with check (
  (select auth.uid()) is not null
  and id = (((select auth.jwt())->'app_metadata'->>'empresa_id')::uuid)
);

-- 2. Histórico de slugs para redirecionamento HTTP 301
create table if not exists public.empresa_slug_historico (
  id uuid primary key default gen_random_uuid(),
  empresa_id uuid not null references public.empresas(id) on delete cascade,
  slug_antigo varchar not null,
  created_at timestamptz not null default now()
);

create unique index if not exists empresa_slug_historico_slug_idx
  on public.empresa_slug_historico (lower(slug_antigo));

alter table public.empresa_slug_historico enable row level security;

drop policy if exists "Isolar historico slug por empresa" on public.empresa_slug_historico;
create policy "Isolar historico slug por empresa"
on public.empresa_slug_historico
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

-- 3. Evolução de public.produtos (tipos monetários exatos, modelo, SKU/EAN, estoque em trânsito e soft-delete)
alter table public.produtos
  alter column preco_custo type numeric(14,2),
  alter column valor_venda type numeric(14,2);

alter table public.produtos
  add column if not exists modelo varchar,
  add column if not exists sku varchar,
  add column if not exists codigo_barras varchar,
  add column if not exists produto_pai_id uuid references public.produtos(id) on delete set null,
  add column if not exists slug varchar,
  add column if not exists preco_avista numeric(14,2),
  add column if not exists preco_promocional numeric(14,2),
  add column if not exists promocao_ate timestamptz,
  add column if not exists estoque_minimo integer not null default 0,
  add column if not exists estoque_reservado integer not null default 0,
  add column if not exists estoque_encomendado integer not null default 0,
  add column if not exists previsao_entrega_em date,
  add column if not exists anunciado_fb_em timestamptz,
  add column if not exists anunciado_olx_em timestamptz,
  add column if not exists excluido_em timestamptz;

create index if not exists produtos_empresa_excluido_idx
  on public.produtos (empresa_id, excluido_em, ativo);

create unique index if not exists produtos_empresa_slug_idx
  on public.produtos (empresa_id, lower(slug))
  where slug is not null;

-- 4. Stock Ledger Imutável (append-only)
create table if not exists public.movimentacoes_estoque (
  id uuid primary key default gen_random_uuid(),
  empresa_id uuid not null references public.empresas(id) on delete cascade,
  produto_id uuid not null references public.produtos(id) on delete cascade,
  tipo varchar not null check (
    tipo in (
      'entrada_compra',
      'venda',
      'quebra_perda',
      'ajuste_balanco',
      'reserva',
      'liberacao_reserva',
      'encomenda',
      'recebimento_encomenda'
    )
  ),
  delta_quantidade integer not null,
  custo_unitario_entrada numeric(14,2),
  motivo text,
  idempotency_key varchar,
  usuario_id uuid,
  created_at timestamptz not null default now()
);

create unique index if not exists movimentacoes_idempotency_idx
  on public.movimentacoes_estoque (empresa_id, idempotency_key)
  where idempotency_key is not null;

alter table public.movimentacoes_estoque enable row level security;

drop policy if exists "Leitura ledger por empresa" on public.movimentacoes_estoque;
create policy "Leitura ledger por empresa"
on public.movimentacoes_estoque
for select
to authenticated
using (
  (select auth.uid()) is not null
  and empresa_id = (((select auth.jwt())->'app_metadata'->>'empresa_id')::uuid)
);

drop policy if exists "Insercao ledger por empresa" on public.movimentacoes_estoque;
create policy "Insercao ledger por empresa"
on public.movimentacoes_estoque
for insert
to authenticated
with check (
  (select auth.uid()) is not null
  and empresa_id = (((select auth.jwt())->'app_metadata'->>'empresa_id')::uuid)
);

-- 5. Snapshot de custo e decomposição financeira em vendas/itens_venda
alter table public.itens_venda
  add column if not exists custo_unitario_snapshot numeric(14,2);

alter table public.vendas
  add column if not exists valor_bruto numeric(14,2),
  add column if not exists taxa_meio_pagamento numeric(14,2) not null default 0,
  add column if not exists valor_liquido_repasse numeric(14,2),
  add column if not exists data_prevista_repasse date,
  add column if not exists regra_versao integer;

-- 6. Trilha de Auditoria Imutável (append-only)
create table if not exists public.audit_logs (
  id uuid primary key default gen_random_uuid(),
  empresa_id uuid not null references public.empresas(id) on delete cascade,
  usuario_id uuid,
  entidade varchar not null,
  entidade_id uuid,
  acao varchar not null,
  valor_anterior jsonb,
  valor_novo jsonb,
  motivo text,
  regra_versao integer,
  created_at timestamptz not null default now()
);

alter table public.audit_logs enable row level security;

drop policy if exists "Leitura audit por empresa" on public.audit_logs;
create policy "Leitura audit por empresa"
on public.audit_logs
for select
to authenticated
using (
  (select auth.uid()) is not null
  and empresa_id = (((select auth.jwt())->'app_metadata'->>'empresa_id')::uuid)
);

drop policy if exists "Insercao audit por empresa" on public.audit_logs;
create policy "Insercao audit por empresa"
on public.audit_logs
for insert
to authenticated
with check (
  (select auth.uid()) is not null
  and empresa_id = (((select auth.jwt())->'app_metadata'->>'empresa_id')::uuid)
);

-- 7. RPC Pública Segura para o Catálogo Compartilhável (/c/[empresaSlug])
-- Nunca expõe preco_custo, fornecedor, margem ou dados internos.
create or replace function public.get_public_catalog(p_slug text)
returns jsonb
language plpgsql
security definer
set search_path = public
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
        'modelo', p.modelo,
        'cor', p.cor,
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
      order by p.nome asc
    ),
    '[]'::jsonb
  )
  into v_produtos
  from public.produtos p
  where p.empresa_id = v_empresa.id
    and p.ativo = true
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
