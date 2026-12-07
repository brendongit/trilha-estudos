---
id: STATE
versao: 1.4
atualizado_em: 2026-12-07
atualizado_por: TL-00
status: vigente
---

# Estado vivo do projeto — Trilha TI · Concurso

## Ficha
- **Nome:** Trilha TI · Concurso
- **Tipo:** PWA estática pessoal (sem backend próprio; Supabase como BaaS)
- **Stack:** HTML/CSS/JS vanilla, sem bundler; Supabase JS v2 via CDN ESM; YouTube Data API v3 (cliente)
- **Estágio:** login (e-mail+senha), sync de progresso (com tempo real parcial), duração dos vídeos e Trilha de Estudo (plano dia-a-dia automático) todos implementados nesta sessão — **última mudança (CORE-TRILHA) ainda não testada no navegador nem comitada**
- **Objetivo atual:** validar a Trilha de Estudo no navegador e fechar o ciclo

## WIP — ciclo #1
| Tarefa | Agente | Módulo | Arquivos (lock) | Status |
|---|---|---|---|---|
| — | — | — | — | nenhuma em execução — aguardando QA manual da Trilha de Estudo |

## Concluídos (nesta sessão, 2026-12-07)
- Bootstrap da documentação (`docs/**`).
- [[CORE-AUTH]]: login trocado de Magic Link (ADR-0001, obsoleto) para e-mail+senha (ADR-0002) — login/cadastro/esqueci-senha/nova-senha, modal fecha sozinho ao concluir.
- [[CORE-SYNC]]: progresso sincroniza no login/reload (merge) e em tempo real só pra `seen` (Realtime); `GRANT` de tabela corrigido (bug "permission denied"); logout zera a tela (dado continua no Supabase); bug do vídeo "revertendo" ao trocar rápido corrigido (`syncOnLogin` só em `SIGNED_IN`/`INITIAL_SESSION`, Realtime não toca mais em `mod`/`cur`); bug do player sendo destruído por re-renders de fundo corrigido (`playingKey`).
- [[CORE-DUR]]: duração de cada vídeo (YouTube Data API v3) cacheada na tabela `public.video_duracoes` (compartilhada, leitura pública/escrita autenticada); mostrada no chip da aula e nos cards; tempo assistido/restante calculado e exibido em destaque (`.timehero`) no painel de progresso; modal do painel alargado (560→640px) e com mais respiro (padding 22→30px).
- [[CORE-TRILHA]]: novo — plano de estudo dia-a-dia gerado automaticamente (interleaving das 5 áreas, ~2h30/dia), nova seção "Sua Trilha de Estudo" no topo da sidebar, novo default `S.mod='dia1'`. Testado isoladamente em Node (lógica de distribuição), **não testado no navegador ainda**.

## Bloqueios
- Nenhum bloqueio técnico. **Pendente:**
  1. Testar a Trilha de Estudo no navegador: sidebar mostra a seção nova, abre no Dia 1, marcar aula reflete no módulo original e vice-versa, os "Dias" fazem sentido (misturados, ~2h30 cada).
  2. Commit/push de tudo (`index.html` + `supabase.sql` + `docs/**`) — nada desta sessão foi comitado ainda.
  3. Re-confirmar o teste de sync entre dois dispositivos (ficou pendente de uma rodada anterior, mas os bugs de Realtime/GRANT que o afetavam já foram corrigidos).

## Riscos registrados (não bloqueiam)
- Falta policy de `delete` em `public.progresso` — sem impacto hoje.
- Sem Supabase Realtime pra `mod`/`cur` (posição de navegação) — só `seen` é ao vivo; posição sincroniza no login/reload. Decisão deliberada (ver `DECISIONS-LOG`, bug do vídeo revertendo).
- Sem SMTP próprio — cadastro/recuperação de senha usam o e-mail nativo do Supabase (~2–4/hora).
- CORE-TRILHA: playlists ficam fora do plano dia-a-dia; estimativa de duração usa fallback (480s) até as durações reais carregarem, podendo reorganizar os primeiros "Dias" logo depois de abrir o app.

### HANDOFF — 2026-12-07 (rodada 4)
Feito: CORE-DUR (duração + tempo assistido/restante em destaque) e CORE-TRILHA (plano dia-a-dia automático, interleaving) implementados, além de 3 bugfixes de CORE-SYNC/player encontrados em QA ao vivo com o usuário (permission denied, vídeo revertendo, player sendo destruído). Tudo documentado em `DECISIONS-LOG.md`.
Em andamento: `index.html`, `supabase.sql` (tabela `video_duracoes` + grants + realtime) e `docs/**` — **nada comitado ainda** nesta sessão.
Bloqueios: nenhum técnico. Falta QA manual da Trilha de Estudo no navegador e commit/push de tudo.
Decisões novas: nenhum ADR novo nesta rodada (CORE-TRILHA não envolveu decisão irreversível de arquitetura, é geração de conteúdo a partir do que já existe).
Próximo passo: usuário testa a Trilha no navegador (recarregar, ver sidebar, abrir Dia 1, marcar uma aula) → se ok, commit de tudo → re-testar sync entre dispositivos → ciclo #1 fecha como DONE.
Specs alteradas: `docs/specs/01-SCOPE.md` (v1.1→v1.2), `docs/specs/04-MODULES.md`, novo `docs/modules/CORE-TRILHA/SPEC.md`, `docs/modules/CORE-SYNC/SPEC.md` e `docs/modules/CORE-DUR/SPEC.md` (vários bugfixes/ajustes registrados ao longo da sessão).
