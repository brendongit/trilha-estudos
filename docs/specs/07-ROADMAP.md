---
id: 07-ROADMAP
versao: 1.0
atualizado_em: 2026-12-07
atualizado_por: TL-00
status: vigente
depende_de: [01-SCOPE]
---

## Fase 0 — Legado (concluída)
Trilha de estudo estática, PWA, progresso em `localStorage`. Código já em produção no GitHub Pages.

## Fase 1 — Login + Supabase (atual)
1. Onda 1 (fundação, sequencial): `supabase.sql` revisado e aplicado no projeto Supabase; credenciais (URL + anon key) obtidas do usuário; cliente Supabase configurado em `index.html`.
2. Onda 2 (paralelo): CORE-AUTH (login/logout) e CORE-SYNC (merge/upsert de progresso) — CORE-SYNC depende da sessão que CORE-AUTH expõe, então na prática é quase sequencial dentro desta fase.
3. Onda 3 (integração): teste ponta a ponta em dois dispositivos, revisão RLS, commit do `supabase.sql`.

## Fase 2 — Futuro (não planejado, não iniciar sem novo `/plan`)
Ideias cruas, fora de escopo até serem formalmente planejadas: estatísticas por banca/edital, exportar progresso, notificações de revisão espaçada.
