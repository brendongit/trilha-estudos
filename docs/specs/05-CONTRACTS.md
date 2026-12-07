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
user_id    uuid primary key references auth.users on delete cascade
data       jsonb not null default '{}'::jsonb
updated_at timestamptz not null default now()
```
RLS: cada usuário só enxerga/altera a própria linha (`auth.uid() = user_id`). Policies existentes: select, insert, update. **Falta policy de delete** — não é necessária nesta fase (não há exclusão de conta pela UI), mas fica registrado como risco em [[CORE-SYNC]].

## Payload `data` (shape do `S` do front-end)
```ts
type Progresso = {
  seen: Record<string, 1>,          // chave = id do vídeo do YouTube
  mod: string,                       // id do módulo atual
  cur: Record<string, number>,       // índice da aula atual por módulo
  openSec: Record<number, boolean>,  // seções abertas na sidebar
  openMod: Record<string, boolean>,  // módulos abertos na sidebar
}
```
Mesmo shape hoje salvo em `localStorage` sob a chave `trilha-ti-v1` — não há transformação, é serialização direta.

## Configuração do cliente Supabase (constantes no `index.html`)
```js
const SUPABASE_URL = '<project-url>';      // fornecido pelo usuário
const SUPABASE_ANON_KEY = '<anon-key>';    // pública, protegida por RLS
```
**[SUPOSIÇÃO]** até o usuário confirmar o projeto, estas duas constantes ficam como placeholder e o login fica desabilitado silenciosamente (sem erro no console).

## Evento de auth consumido pelo front-end
`supabase.auth.onAuthStateChange((event, session) => ...)` — único ponto de entrada que liga CORE-AUTH a CORE-SYNC.
