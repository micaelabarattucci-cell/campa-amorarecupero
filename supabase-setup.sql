-- Configuración inicial del pizarrón colaborativo de Rebates
-- Ejecutar una sola vez en Supabase: SQL Editor > New query > Run.

create extension if not exists pgcrypto;

create table if not exists public.rebate_posts (
  id uuid primary key default gen_random_uuid(),
  name text not null check (char_length(name) between 1 and 35),
  category text not null check (category in ('objeciones','preguntas','rebates','tips')),
  content text not null check (char_length(content) between 1 and 500),
  created_at timestamptz not null default now()
);

alter table public.rebate_posts enable row level security;

drop policy if exists "Public can read rebate posts" on public.rebate_posts;
create policy "Public can read rebate posts"
on public.rebate_posts for select
to anon, authenticated
using (true);

drop policy if exists "Public can add rebate posts" on public.rebate_posts;
create policy "Public can add rebate posts"
on public.rebate_posts for insert
to anon, authenticated
with check (
  char_length(trim(name)) between 1 and 35
  and char_length(trim(content)) between 1 and 500
  and category in ('objeciones','preguntas','rebates','tips')
);

-- Habilitar cambios en tiempo real para esta tabla.
do $$
begin
  if not exists (
    select 1
    from pg_publication_tables
    where pubname = 'supabase_realtime'
      and schemaname = 'public'
      and tablename = 'rebate_posts'
  ) then
    alter publication supabase_realtime add table public.rebate_posts;
  end if;
end $$;

-- Este pizarrón es abierto para quienes tengan el enlace:
-- se permite leer y publicar, pero no editar ni borrar aportes desde el navegador.
