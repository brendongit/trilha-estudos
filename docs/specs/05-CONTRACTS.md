---
id: 05-CONTRACTS
versao: 1.0
atualizado_em: 2026-12-07
atualizado_por: TL-00
status: vigente
depende_de: [02-ARCHITECTURE, 04-MODULES]
---

## Tabela `public.progresso` (Supabase, ver `supabase.sql`)
```sql
user_id      uuid primary key references auth.users on delete cascade
data         jsonb not null default '{}'::jsonb
active_days  jsonb not null default '{}'::jsonb   -- sequência de dias estudados, ver [[CORE-STREAK]]
updated_at   timestamptz not null default now()
```
RLS: cada usuário só enxerga/altera a própria linha (`auth.uid() = user_id`). Policies existentes: select, insert, update — row-level, cobrem todas as colunas (não precisa de policy por coluna). **Falta policy de delete** — não é necessária nesta fase (não há exclusão de conta pela UI), mas fica registrado como risco em [[CORE-SYNC]].

## Payload `data` (shape do `S` do front-end, sem `activeDays` — essa vive na coluna própria)
```ts
type Progresso = {
  seen: Record<string, 1>,          // chave = id do vídeo do YouTube
  mod: string,                       // id do módulo atual
  cur: Record<string, number>,       // índice da aula atual por módulo
  openSec: Record<number, boolean>,  // seções abertas na sidebar
  openMod: Record<string, boolean>,  // módulos abertos na sidebar
}
```
No `localStorage` (chave `trilha-ti-v1`), o objeto `S` do front-end continua com todos os campos juntos, **incluindo** `activeDays` — a separação em coluna própria é só do lado do Supabase (`flushSync`/`syncOnLogin` montam/desmontam o payload); não há transformação nenhuma no formato local.

## Coluna `active_days` (shape, ver [[CORE-STREAK]])
```ts
type ActiveDays = Record<string, 1>  // chave = "AAAA-MM-DD", valor sempre 1
```

## Configuração do cliente Supabase (constantes no `index.html`)
```js
const SUPABASE_URL = '<project-url>';      // fornecido pelo usuário
const SUPABASE_ANON_KEY = '<anon-key>';    // pública, protegida por RLS
```
**[SUPOSIÇÃO]** até o usuário confirmar o projeto, estas duas constantes ficam como placeholder e o login fica desabilitado silenciosamente (sem erro no console).

## Evento de auth consumido pelo front-end
`supabase.auth.onAuthStateChange((event, session) => ...)` — único ponto de entrada que liga CORE-AUTH a CORE-SYNC.

## Tabela `public.video_duracoes` (Supabase, ver `supabase.sql`, [[CORE-DUR]])
```sql
video_id   text primary key      -- id do vídeo do YouTube (v[0] no array M)
dur_seg    integer not null      -- duração em segundos
dur_txt    text not null         -- duração formatada ("mm:ss" ou "h:mm:ss")
updated_at timestamptz not null default now()
```
RLS: `select` público (`anon` + `authenticated`); `insert`/`update` só `authenticated`. Sem `user_id` — não é dado por usuário, é cache global de metadado do YouTube.

## Chave da YouTube Data API v3 (constante no `index.html`)
```js
const YT_API_KEY = '<api-key>'; // restrita por HTTP referrer a https://brendongit.github.io/*
```
Pública no cliente por necessidade (chamada é feita do navegador), mitigada pela restrição de domínio no Google Cloud Console — nunca usar aqui uma chave sem restrição.
