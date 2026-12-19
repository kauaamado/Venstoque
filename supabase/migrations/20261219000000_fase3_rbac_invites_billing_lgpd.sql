-- Fase 3: RBAC (Membros & Papéis), Convites, API Keys, Billing/Entitlements e LGPD

-- 1. Evolução de public.empresas para Billing, Planos e Aceite LGPD
alter table public.empresas
  add column if not exists plano varchar not null default 'free'
    check (plano in ('free', 'pro', 'enterprise')),
  add column if not exists status_assinatura varchar not null default 'ativa'
    check (status_assinatura in ('ativa', 'carencia', 'somente_leitura', 'suspensa')),
  add column if not exists assinatura_vence_em timestamptz,
  add column if not exists aceite_termos_em timestamptz,
  add column if not exists aceite_termos_versao varchar;

-- 2. Membros e Papéis por Empresa (RBAC)
create table if not exists public.empresa_membros (
  id uuid primary key default gen_random_uuid(),
  empresa_id uuid not null references public.empresas(id) on delete cascade,
  user_id uuid not null,
  email varchar not null,
  papel varchar not null default 'vendedor'
    check (papel in ('proprietario', 'gerente', 'vendedor')),
  limite_desconto_pct numeric(5,2) not null default 5.00
    check (limite_desconto_pct >= 0 and limite_desconto_pct <= 100),
  ativo boolean not null default true,
  created_at timestamptz not null default now(),
  unique (empresa_id, user_id)
);

create index if not exists empresa_membros_empresa_idx
  on public.empresa_membros (empresa_id, user_id);

alter table public.empresa_membros enable row level security;

drop policy if exists "Leitura membros por empresa" on public.empresa_membros;
create policy "Leitura membros por empresa"
on public.empresa_membros
for select
to authenticated
using (
  (select auth.uid()) is not null
  and empresa_id = (((select auth.jwt())->'app_metadata'->>'empresa_id')::uuid)
);

drop policy if exists "Gestao membros por empresa" on public.empresa_membros;
create policy "Gestao membros por empresa"
on public.empresa_membros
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

-- 3. Convites Controlados (Token com hash SHA-256)
create table if not exists public.empresa_convites (
  id uuid primary key default gen_random_uuid(),
  empresa_id uuid references public.empresas(id) on delete cascade,
  email varchar not null,
  papel varchar not null default 'vendedor'
    check (papel in ('proprietario', 'gerente', 'vendedor')),
  token_hash varchar not null unique,
  expira_em timestamptz not null,
  usado_em timestamptz,
  convidado_por uuid,
  created_at timestamptz not null default now()
);

create index if not exists empresa_convites_empresa_idx
  on public.empresa_convites (empresa_id, email);

alter table public.empresa_convites enable row level security;

drop policy if exists "Gestao convites por empresa" on public.empresa_convites;
create policy "Gestao convites por empresa"
on public.empresa_convites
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

-- 4. API Keys por Empresa (hash SHA-256, nunca texto puro)
create table if not exists public.empresa_api_keys (
  id uuid primary key default gen_random_uuid(),
  empresa_id uuid not null references public.empresas(id) on delete cascade,
  nome varchar not null,
  prefixo varchar not null,
  key_hash varchar not null unique,
  escopos jsonb not null default '["produtos:read","produtos:write"]'::jsonb,
  revogada_em timestamptz,
  ultimo_uso_em timestamptz,
  criada_por uuid,
  created_at timestamptz not null default now()
);

alter table public.empresa_api_keys enable row level security;

drop policy if exists "Gestao api keys por empresa" on public.empresa_api_keys;
create policy "Gestao api keys por empresa"
on public.empresa_api_keys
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

-- 5. Solicitações LGPD (Portabilidade e Exclusão de Conta)
create table if not exists public.lgpd_solicitacoes (
  id uuid primary key default gen_random_uuid(),
  empresa_id uuid not null references public.empresas(id) on delete cascade,
  usuario_id uuid not null,
  tipo varchar not null check (tipo in ('exportacao', 'exclusao')),
  status varchar not null default 'registrada'
    check (status in ('registrada', 'processando', 'concluida')),
  observacoes text,
  created_at timestamptz not null default now()
);

alter table public.lgpd_solicitacoes enable row level security;

drop policy if exists "Isolar lgpd por empresa" on public.lgpd_solicitacoes;
create policy "Isolar lgpd por empresa"
on public.lgpd_solicitacoes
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
