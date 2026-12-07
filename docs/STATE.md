---
id: STATE
versao: 1.3
atualizado_em: 2026-12-07
atualizado_por: TL-00
status: vigente
---

# Estado vivo do projeto — Trilha TI · Concurso

## Ficha
- **Nome:** Trilha TI · Concurso
- **Tipo:** PWA estática pessoal (sem backend próprio; Supabase como BaaS a partir desta fase)
- **Stack:** HTML/CSS/JS vanilla, sem bundler; Supabase JS v2 via CDN ESM
- **Estágio:** CORE-AUTH trocado para e-mail+senha (ADR-0002); CORE-SYNC com bugfix de visibilidade; **pendente QA manual completo**
- **Objetivo atual:** login por e-mail+senha + progresso sincronizado via Supabase

## WIP — ciclo #1
| Tarefa | Agente | Módulo | Arquivos (lock) | Status |
|---|---|---|---|---|
| — | — | — | — | nenhuma em execução — ciclo #1 em review manual (AG-06), rodada 3 |

## Concluídos
- Bootstrap da documentação (`docs/**`) — 2026-12-07.
- ADR-0001 (Supabase + Magic Link) — 2026-12-07. **Obsoleto desde a mesma data**, ver ADR-0002.
- CORE-AUTH v1 (Magic Link) implementado e CORE-SYNC implementado em `index.html` — 2026-12-07. Commit `bdb458e`, já em `origin/main`.
- Bugfix CORE-SYNC (flush em `visibilitychange`/`pagehide` + refetch ao focar) — 2026-12-07.
- **ADR-0002**: CORE-AUTH reescrito para e-mail+senha (login/cadastro/esqueci senha/nova senha) — 2026-12-07, motivado por rate limit do e-mail nativo do Supabase + decisão do usuário de não usar SMTP próprio.

## Bloqueios
- Nenhum bloqueio técnico. **Pendente:**
  1. Commit/push das mudanças desta sessão (bugfix do CORE-SYNC + reescrita do CORE-AUTH para e-mail+senha) — ainda não comitadas.
  2. QA manual completo: criar conta, (confirmar e-mail se "Confirm email" estiver ativo no Supabase), logar, deslogar, testar "esqueci minha senha", e o teste de sync entre dois dispositivos que já estava pendente.

## Riscos registrados (não bloqueiam)
- Falta policy de `delete` em `public.progresso` (ver [[CORE-SYNC]]) — sem impacto hoje.
- Estratégia de merge é "remoto como base" sem timestamp por campo — adequada para 1 usuário/poucos dispositivos ([[CORE-SYNC]]).
- Sem Supabase Realtime: duas abas abertas simultaneamente só sincronizam entre si ao perder/ganhar foco (`visibilitychange`), não instantaneamente.
- Sem SMTP próprio: cadastro (se "Confirm email" ativo) e recuperação de senha ainda usam o e-mail nativo do Supabase (~2–4/hora) — bem mais raro de bater no limite que o Magic Link antigo, mas não é zero.

### HANDOFF — 2026-12-07 (rodada 3)
Feito: ADR-0002 — CORE-AUTH trocado de Magic Link para e-mail+senha (login, cadastro, esqueci senha, nova senha via evento `PASSWORD_RECOVERY`). `docs/specs/01-SCOPE.md`, `docs/modules/CORE-AUTH/SPEC.md` e `DECISIONS-LOG.md` atualizados. ADR-0001 marcado obsoleto.
Em andamento: `index.html` com a reescrita de `authSheet()` e o bugfix de CORE-SYNC da rodada anterior — **tudo ainda não comitado**.
Bloqueios: nenhum técnico. Falta commit/push e o QA manual completo (cadastro, login, esqueci senha, sync entre dispositivos).
Decisões novas: ADR-0002 (substitui ADR-0001).
Próximo passo: usuário commita e testa: criar conta → (confirmar e-mail se aplicável) → logar → marcar aula → trocar de dispositivo logado → confirmar sync → testar "esqueci minha senha". Se tudo passar, ciclo #1 fecha como DONE.
Specs alteradas: `docs/specs/01-SCOPE.md` (v1.0→v1.1), `docs/modules/CORE-AUTH/SPEC.md` (v1.0→v2.0), `docs/adr/ADR-0001-supabase-magic-link.md` (obsoleto), novo `docs/adr/ADR-0002-email-senha.md`.
