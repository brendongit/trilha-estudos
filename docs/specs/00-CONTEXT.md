---
id: 00-CONTEXT
versao: 1.0
atualizado_em: 2026-12-07
atualizado_por: TL-00
status: vigente
depende_de: []
---

## Negócio
Plataforma pessoal de estudo para concurso de TI (banca Cesgranrio — vocabulário de "Petrobras/Transpetro" aparece no módulo de inglês). Organiza videoaulas do YouTube por tema, módulo e prioridade (`max` / `alta` / `mod`).

## Público-alvo
Uso pessoal do próprio dono do projeto (brendon.ribeiro@lwsim.com.br). Não é produto para terceiros — é ferramenta de estudo individual, acessada do computador e do celular (instalável como PWA).

## Problema atual
O progresso de estudo (aulas marcadas como assistidas, módulo atual, posição) fica só em `localStorage`, por aparelho. Trocar de dispositivo (celular ↔ notebook) perde a visão unificada do progresso.

## Objetivo desta fase
Adicionar **login simples** (e-mail + senha via Supabase Auth — [[ADR-0002-email-senha]], substituiu o Magic Link do [[ADR-0001-supabase-magic-link]]) e usar o **Supabase** como backend de persistência para sincronizar o progresso entre dispositivos, mantendo `localStorage` como fallback offline/deslogado.

## Glossário
- **`M`**: array de módulos de estudo, hardcoded no `<script>` de `index.html` (id, nome, prioridade, descrição, vídeos).
- **`S`**: estado local do usuário (`{seen, mod, cur, openSec, openMod}`), hoje só em `localStorage` sob a chave `trilha-ti-v1`.
- **`progresso`**: tabela no Supabase (já esboçada em `supabase.sql`, não versionada ainda) que guarda `S` por `user_id`, com RLS restringindo cada usuário ao próprio registro.

## Restrições conhecidas
- Site estático, hoje publicado via GitHub Pages — **sem backend próprio** e **sem build step** (tudo roda de um único `index.html`).
- Qualquer dependência nova (ex.: cliente Supabase) precisa ser carregada via CDN/ESM, não há `package.json`/bundler.
- `supabase.sql` já existe na raiz (untracked no git) e pressupõe Supabase Auth (`auth.users`) — decisão de backend já estava implícita antes deste CLAUDE.md existir; este documento só formaliza.
- Chave anônima do Supabase é pública por design (protegida por RLS) — pode ir no cliente, mas a URL/anon key específicas do projeto do usuário ainda não estão no repo. **[SUPOSIÇÃO]** assumo que o usuário já tem (ou vai criar) um projeto Supabase e vai fornecer URL + anon key.
