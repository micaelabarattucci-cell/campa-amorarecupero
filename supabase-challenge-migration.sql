-- Migración para habilitar la pestaña "Mejorá este rebate".
-- Ejecutar una sola vez en Supabase: SQL Editor > New query > Run.

-- Ampliar las categorías permitidas para guardar las cuatro situaciones del desafío.
alter table public.rebate_posts
  drop constraint if exists rebate_posts_category_check;

alter table public.rebate_posts
  add constraint rebate_posts_category_check
  check (category in (
    'objeciones','preguntas','rebates','tips',
    'challenge_1','challenge_2','challenge_3','challenge_4'
  ));

-- Actualizar la política de inserción para aceptar las nuevas categorías.
drop policy if exists "Public can add rebate posts" on public.rebate_posts;

create policy "Public can add rebate posts"
on public.rebate_posts
for insert
to anon, authenticated
with check (
  char_length(trim(name)) between 1 and 35
  and char_length(trim(content)) between 1 and 500
  and category in (
    'objeciones','preguntas','rebates','tips',
    'challenge_1','challenge_2','challenge_3','challenge_4'
  )
);

notify pgrst, 'reload schema';
