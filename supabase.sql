-- Rode no Supabase: SQL Editor → New query → cole tudo → Run.
create table if not exists public.progresso (
  user_id    uuid primary key references auth.users on delete cascade,
  data       jsonb not null default '{}'::jsonb,
  updated_at timestamptz not null default now()
);

alter table public.progresso enable row level security;

create policy "dono le"       on public.progresso for select using (auth.uid() = user_id);
create policy "dono insere"   on public.progresso for insert with check (auth.uid() = user_id);
create policy "dono atualiza" on public.progresso for update using (auth.uid() = user_id) with check (auth.uid() = user_id);
