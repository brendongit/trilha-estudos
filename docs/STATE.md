---
id: STATE
versao: 1.0
atualizado_em: 2026-12-07
atualizado_por: TL-00
status: vigente
---

# Estado vivo do projeto — Trilha TI · Concurso

## Ficha
- **Nome:** Trilha TI · Concurso
- **Tipo:** PWA estática pessoal (sem backend próprio; Supabase como BaaS a partir desta fase)
- **Stack:** HTML/CSS/JS vanilla, sem bundler; Supabase JS v2 via CDN ESM (a adicionar)
- **Estágio:** maduro no core de estudo (legado funcionando), **planejado** para login + sync
- **Objetivo atual:** login simples (Magic Link) + progresso sincronizado via Supabase

## WIP — ciclo #1
| Tarefa | Agente | Módulo | Arquivos (lock) | Status |
|---|---|---|---|---|
| — | — | — | — | nenhuma em execução ainda |

## Concluídos
- Bootstrap da documentação (`docs/**`) — 2026-12-07.
- ADR-0001 (Supabase + Magic Link) — 2026-12-07.

## Bloqueios
- **Credenciais do Supabase**: falta a Project URL e a anon key para ligar o cliente de verdade em CORE-AUTH.

### HANDOFF — 2026-12-07
Feito: bootstrap completo de `docs/` (specs 00–07, AGENTS, DECISIONS-LOG, ADR-0001, módulos CORE-AUTH e CORE-SYNC).
Em andamento: nenhum arquivo de código travado ainda — próxima etapa é PLANO/DELEGAÇÃO do ciclo #1.
Bloqueios: aguardando usuário informar Project URL + anon key do Supabase (e confirmar se o projeto já existe).
Decisões novas: ADR-0001.
Próximo passo: obter credenciais Supabase → implementar CORE-AUTH e CORE-SYNC em `index.html` → testar fluxo ponta a ponta → versionar `supabase.sql`.
Specs alteradas: todas criadas nesta sessão (primeira versão).
