-- Configuración del simulador de roleplay escrito
create table if not exists public.roleplay_messages (
  id uuid primary key default gen_random_uuid(),
  room_id text not null default 'principal',
  sender_name text not null check (char_length(sender_name) between 1 and 35),
  sender_role text not null check (sender_role in ('associate','agent')),
  content text not null check (char_length(content) between 1 and 1000),
  created_at timestamptz not null default now()
);

create table if not exists public.roleplay_turn (
  room_id text primary key,
  active_agent text,
  updated_at timestamptz not null default now()
);
insert into public.roleplay_turn (room_id, active_agent)
values ('principal', null)
on conflict (room_id) do nothing;

alter table public.roleplay_messages enable row level security;
alter table public.roleplay_turn enable row level security;

drop policy if exists "roleplay messages readable" on public.roleplay_messages;
create policy "roleplay messages readable" on public.roleplay_messages
for select to anon, authenticated using (true);

drop policy if exists "roleplay messages insertable" on public.roleplay_messages;
create policy "roleplay messages insertable" on public.roleplay_messages
for insert to anon, authenticated with check (true);

drop policy if exists "roleplay turn readable" on public.roleplay_turn;
create policy "roleplay turn readable" on public.roleplay_turn
for select to anon, authenticated using (true);

drop policy if exists "roleplay turn update" on public.roleplay_turn;
create policy "roleplay turn update" on public.roleplay_turn
for update to anon, authenticated using (true) with check (true);

grant select, insert on public.roleplay_messages to anon, authenticated;
grant select, update on public.roleplay_turn to anon, authenticated;

do $$
begin
  alter publication supabase_realtime add table public.roleplay_messages;
exception when duplicate_object then null;
end $$;
do $$
begin
  alter publication supabase_realtime add table public.roleplay_turn;
exception when duplicate_object then null;
end $$;


-- Conversaciones independientes: cada roleplay tiene su propio historial y turno.
create table if not exists public.roleplay_rooms (
  room_id text primary key,
  title text not null,
  created_at timestamptz not null default now()
);
insert into public.roleplay_rooms (room_id,title)
values ('principal','Roleplay 1')
on conflict (room_id) do nothing;

alter table public.roleplay_rooms enable row level security;
drop policy if exists "roleplay rooms readable" on public.roleplay_rooms;
create policy "roleplay rooms readable" on public.roleplay_rooms
for select to anon, authenticated using (true);
drop policy if exists "roleplay rooms creatable" on public.roleplay_rooms;
create policy "roleplay rooms creatable" on public.roleplay_rooms
for insert to anon, authenticated with check (true);
grant select, insert on public.roleplay_rooms to anon, authenticated;

do $$
begin
  alter publication supabase_realtime add table public.roleplay_rooms;
exception when duplicate_object then null;
end $$;
