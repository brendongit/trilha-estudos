---
id: DECISIONS-LOG
versao: 1.0
atualizado_em: 2026-12-07
atualizado_por: TL-00
status: vigente
---

# Log de decisões

### 2026-12-07 — Bootstrap do projeto
O quê: criada toda a estrutura `docs/` (specs, ADRs, agentes, state) via engenharia reversa do código existente (`index.html`, `manifest.json`, `sw.js`, `supabase.sql`).
Por quê: `CLAUDE.md` exige mapeamento formal antes de qualquer feature nova; projeto não tinha `docs/` ainda.
Impacto: nenhum código alterado, só documentação.

### 2026-12-07 — ADR-0001: Supabase + Magic Link
O quê: confirmado Supabase como backend de auth/dados (já implícito pelo `supabase.sql` existente) e escolhido Magic Link como método de login, entre 3 opções apresentadas (Magic Link / e-mail+senha / OAuth Google).
Por quê: usuário escolheu explicitamente Magic Link — menor fricção para app de uso pessoal.
Impacto: define a interface de CORE-AUTH; ver [[ADR-0001-supabase-magic-link]].
