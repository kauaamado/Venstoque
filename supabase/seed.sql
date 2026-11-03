insert into public.empresas (id, nome_fantasia)
values ('00000000-0000-4000-8000-0000000000e1', 'Empresa de Ensaio')
on conflict (id) do nothing;
