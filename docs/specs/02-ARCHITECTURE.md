---
id: 02-ARCHITECTURE
versao: 1.0
atualizado_em: 2026-12-07
atualizado_por: TL-00
status: vigente
depende_de: [00-CONTEXT, 01-SCOPE]
---

## Stack atual (legado, antes desta fase)
- **Front-end:** HTML + CSS + JavaScript vanilla, tudo dentro de um único `index.html` (sem bundler, sem `package.json`).
- **Hospedagem:** GitHub Pages (`deploy from branch`, root).
- **PWA:** `manifest.json` + `sw.js` (service worker simples).
- **Persistência:** `localStorage`, chave `trilha-ti-v1`, objeto `S = {seen, mod, cur, openSec, openMod}`.

## Stack adicionada nesta fase
- **Supabase JS Client v2**, carregado via `<script type="module">` e `import` de CDN ESM (ex.: `https://esm.sh/@supabase/supabase-js@2`). **[SUPOSIÇÃO]**: sem bundler, essa é a única forma de usar o SDK sem adicionar build step.
- **Supabase Auth** — e-mail + senha ([[ADR-0002-email-senha]]; substitui o Magic Link do [[ADR-0001-supabase-magic-link]]).
- **Supabase Postgres** — tabela `public.progresso` (ver `supabase.sql` na raiz, ainda não versionado no git) com RLS por `user_id`.

## Fluxo de dados (login + sync)
1. App carrega → inicializa cliente Supabase com `projectUrl` + `anonKey` (constantes no topo do script, não são segredo — protegidas por RLS).
2. `supabase.auth.onAuthStateChange` dispara:
   - **sem sessão** → app funciona 100% como hoje, só com `localStorage`.
   - **com sessão** → busca `progresso` do usuário (`select data from progresso where user_id = auth.uid()`); faz merge não-destrutivo com o `S` local (união de `seen`, mantém `mod`/`cur` mais recentes); persiste o resultado local e remotamente.
3. Toda chamada a `save()` (já existe no código) passa a, além de gravar no `localStorage`, agendar um `upsert` debounced na tabela `progresso` quando há sessão ativa.
4. Logout limpa a sessão Supabase mas **mantém** o `localStorage` do dispositivo (não é destrutivo).

## Onde a chave anônima do Supabase mora
No próprio `index.html`, como constante. É seguro porque o acesso aos dados é controlado pelas RLS policies da tabela `progresso`, não pela chave. **Não** colocar `service_role key` no cliente — essa nunca é pública.

## Dependências externas novas
- Domínio do GitHub Pages precisa estar cadastrado em **Supabase → Authentication → URL Configuration** (Site URL / Redirect URLs), senão o link de recuperação de senha não retorna para o app.
