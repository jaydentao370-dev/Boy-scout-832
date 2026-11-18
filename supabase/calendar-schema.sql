-- Run this once in Supabase SQL Editor before using SPL/ASPL calendar tools.
create table if not exists public.events (
  id uuid primary key default gen_random_uuid(),
  event_date date not null unique,
  title text not null,
  type text not null default 'meeting',
  start_time time not null,
  end_time time not null,
  location text not null,
  description text not null default '',
  created_by uuid not null references auth.users(id) on delete restrict,
  created_at timestamptz not null default now()
);

alter table public.events enable row level security;

create policy "Anyone can read troop events"
  on public.events for select using (true);

create policy "SPL and ASPL can create troop events"
  on public.events for insert to authenticated
  with check (exists (select 1 from public.users where id = auth.uid() and role in ('spl', 'aspl')));

create policy "SPL and ASPL can edit troop events"
  on public.events for update to authenticated
  using (exists (select 1 from public.users where id = auth.uid() and role in ('spl', 'aspl')))
  with check (exists (select 1 from public.users where id = auth.uid() and role in ('spl', 'aspl')));

create policy "SPL and ASPL can delete troop events"
  on public.events for delete to authenticated
  using (exists (select 1 from public.users where id = auth.uid() and role in ('spl', 'aspl')));
