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

-- Sem isso, o Postgres bloqueia antes mesmo de avaliar as policies acima
-- ("permission denied for table progresso").
grant usage on schema public to authenticated;
grant select, insert, update on public.progresso to authenticated;

-- Habilita Realtime (postgres_changes) nesta tabela, pra duas abas/dispositivos
-- logados na mesma conta refletirem marcação de aula na hora, sem precisar focar a aba.
-- Se der erro "already member", é porque já está habilitada — pode ignorar.
alter publication supabase_realtime add table public.progresso;
