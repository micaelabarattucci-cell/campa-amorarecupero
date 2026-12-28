-- Corrección de permisos para asignar agentes en conversaciones nuevas.
-- Ejecutar una sola vez en Supabase SQL Editor.

drop policy if exists "roleplay turn insert" on public.roleplay_turn;
create policy "roleplay turn insert" on public.roleplay_turn
for insert to anon, authenticated
with check (true);

grant insert on public.roleplay_turn to anon, authenticated;

-- Completa las filas faltantes para las salas que ya existen.
insert into public.roleplay_turn (room_id, active_agent)
select room_id, null
from public.roleplay_rooms
on conflict (room_id) do nothing;
