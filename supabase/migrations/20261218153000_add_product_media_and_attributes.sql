-- Adiciona atributos de mídia, cor, descrição e controle de anúncios em public.produtos
-- e configura o bucket público 'produtos-fotos' no Supabase Storage com RLS por empresa_id.

alter table public.produtos
  add column if not exists cor text,
  add column if not exists imagem_url text,
  add column if not exists fotos jsonb not null default '[]'::jsonb,
  add column if not exists descricao text,
  add column if not exists anunciado_fb boolean not null default false,
  add column if not exists anunciado_olx boolean not null default false;

-- Garante tipo consistente `text` caso `cor` já tenha sido criada como `varchar`
alter table public.produtos
  alter column cor type text;

-- Garante que `fotos` seja sempre um array JSON
do $$
begin
  if not exists (
    select 1
    from pg_constraint
    where conname = 'produtos_fotos_is_array_chk'
      and conrelid = 'public.produtos'::regclass
  ) then
    alter table public.produtos
      add constraint produtos_fotos_is_array_chk
      check (jsonb_typeof(fotos) = 'array');
  end if;
end $$;

-- Bucket de fotos dos produtos (leitura pública para links diretos, escrita isolada por empresa)
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values (
  'produtos-fotos',
  'produtos-fotos',
  true,
  2097152,
  array['image/webp', 'image/jpeg', 'image/png']
)
on conflict (id) do update
set
  public = excluded.public,
  file_size_limit = excluded.file_size_limit,
  allowed_mime_types = excluded.allowed_mime_types;

-- Leitura pública das fotos do catálogo
drop policy if exists "Leitura publica de fotos de produtos" on storage.objects;
create policy "Leitura publica de fotos de produtos"
on storage.objects
for select
to public
using (bucket_id = 'produtos-fotos');

-- Upload restrito à pasta da própria empresa_id
drop policy if exists "Upload de fotos por empresa" on storage.objects;
create policy "Upload de fotos por empresa"
on storage.objects
for insert
to authenticated
with check (
  bucket_id = 'produtos-fotos'
  and (select auth.uid()) is not null
  and (storage.foldername(name))[1] = ((select auth.jwt())->'app_metadata'->>'empresa_id')
);

-- Atualização restrita à pasta da própria empresa_id (USING e WITH CHECK)
drop policy if exists "Atualizacao de fotos por empresa" on storage.objects;
create policy "Atualizacao de fotos por empresa"
on storage.objects
for update
to authenticated
using (
  bucket_id = 'produtos-fotos'
  and (select auth.uid()) is not null
  and (storage.foldername(name))[1] = ((select auth.jwt())->'app_metadata'->>'empresa_id')
)
with check (
  bucket_id = 'produtos-fotos'
  and (select auth.uid()) is not null
  and (storage.foldername(name))[1] = ((select auth.jwt())->'app_metadata'->>'empresa_id')
);

-- Exclusão restrita à pasta da própria empresa_id
drop policy if exists "Exclusao de fotos por empresa" on storage.objects;
create policy "Exclusao de fotos por empresa"
on storage.objects
for delete
to authenticated
using (
  bucket_id = 'produtos-fotos'
  and (select auth.uid()) is not null
  and (storage.foldername(name))[1] = ((select auth.jwt())->'app_metadata'->>'empresa_id')
);
