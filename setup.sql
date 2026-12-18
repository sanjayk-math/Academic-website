-- Run this once in Supabase: SQL Editor > New query > paste > Run
create table items (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid() references auth.users on delete cascade,
  kind text not null,                 -- students, materials, tasks, reminders, todos, events
  data jsonb not null default '{}',
  created_at timestamptz default now()
);

alter table items enable row level security;

-- Each logged-in user can only see and change their own rows
create policy "own rows" on items
  for all
  using (user_id = auth.uid())
  with check (user_id = auth.uid());
