-- Rode no Supabase: SQL Editor → New query → cole tudo → Run.
create table if not exists public.progresso (
  user_id    uuid primary key references auth.users on delete cascade,
  data       jsonb not null default '{}'::jsonb,
  updated_at timestamptz not null default now()
);

-- Coluna própria pra sequência de dias estudados (streak), separada do resto
-- do progresso em `data` — mais fácil de inspecionar direto no Table Editor.
alter table public.progresso add column if not exists active_days jsonb not null default '{}'::jsonb;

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

-- Cache de duração dos vídeos do YouTube, compartilhado (não é por usuário).
-- Qualquer um pode ler (inclusive deslogado); só quem está logado pode gravar
-- (é o navegador do dono que busca na YouTube Data API e guarda aqui).
create table if not exists public.video_duracoes (
  video_id   text primary key,
  dur_seg    integer not null,
  dur_txt    text not null,
  updated_at timestamptz not null default now()
);

alter table public.video_duracoes enable row level security;

create policy "qualquer um le"  on public.video_duracoes for select using (true);
create policy "logado grava"    on public.video_duracoes for insert to authenticated with check (true);
create policy "logado atualiza" on public.video_duracoes for update to authenticated using (true) with check (true);

grant usage on schema public to anon;
grant select on public.video_duracoes to anon, authenticated;
grant insert, update on public.video_duracoes to authenticated;
