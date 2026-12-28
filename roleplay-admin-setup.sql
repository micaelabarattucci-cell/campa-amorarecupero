-- Protección de administración para eliminar conversaciones de Roleplay.
-- IMPORTANTE: antes de ejecutar, reemplazá CAMBIAR_POR_TU_CONTRASENA por tu contraseña
-- únicamente en esta consulta del SQL Editor. No publiques ese valor en el repositorio.

create schema if not exists private;
create extension if not exists pgcrypto with schema extensions;

revoke all on schema private from public, anon, authenticated;

create table if not exists private.roleplay_admin_secrets (
  id boolean primary key default true check (id),
  password_hash text not null
);

alter table private.roleplay_admin_secrets enable row level security;
revoke all on private.roleplay_admin_secrets from public, anon, authenticated;

insert into private.roleplay_admin_secrets (id, password_hash)
values (true, extensions.crypt('CAMBIAR_POR_TU_CONTRASENA', extensions.gen_salt('bf', 12)))
on conflict (id) do update
set password_hash = excluded.password_hash;

create or replace function public.delete_roleplay_room(p_room_id text, p_password text)
returns text
language plpgsql
security definer
set search_path = ''
as $$
declare
  stored_hash text;
  deleted_count integer;
begin
  if p_room_id is null or length(trim(p_room_id)) = 0
     or p_password is null or length(p_password) = 0 then
    return 'invalid_password';
  end if;

  select password_hash into stored_hash
  from private.roleplay_admin_secrets
  where id = true;

  if stored_hash is null
     or extensions.crypt(p_password, stored_hash) <> stored_hash then
    return 'invalid_password';
  end if;

  delete from public.roleplay_messages where room_id = p_room_id;
  delete from public.roleplay_turn where room_id = p_room_id;
  delete from public.roleplay_rooms where room_id = p_room_id;
  get diagnostics deleted_count = row_count;

  if deleted_count = 0 then
    return 'not_found';
  end if;

  return 'deleted';
end;
$$;

revoke all on function public.delete_roleplay_room(text, text) from public;
grant execute on function public.delete_roleplay_room(text, text) to anon, authenticated;
