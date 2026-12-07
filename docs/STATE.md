---
id: STATE
versao: 1.5
atualizado_em: 2026-12-07
atualizado_por: TL-00
status: vigente
---

# Estado vivo do projeto — Trilha TI · Concurso

## Ficha
- **Nome:** Trilha TI · Concurso
- **Tipo:** PWA estática pessoal (sem backend próprio; Supabase como BaaS)
- **Stack:** HTML/CSS/JS vanilla, sem bundler; Supabase JS v2 via CDN ESM; YouTube Data API v3 (cliente)
- **Estágio:** login, sync, duração, Trilha de Estudo e sequência de dias (streak) implementados. Usuário já comitou uma versão com bug (tela em branco) — bug corrigido nesta rodada, **ainda não re-comitado**.
- **Objetivo atual:** validar Trilha + streak no navegador e comitar tudo de novo

## WIP — ciclo #1
| Tarefa | Agente | Módulo | Arquivos (lock) | Status |
|---|---|---|---|---|
| — | — | — | — | nenhuma em execução — aguardando QA manual no navegador |

## Concluídos (nesta sessão, 2026-12-07)
- Bootstrap da documentação (`docs/**`).
- [[CORE-AUTH]]: login e-mail+senha (ADR-0002, substituiu Magic Link/ADR-0001) — cadastro/esqueci-senha/nova-senha, modal fecha sozinho ao concluir.
- [[CORE-SYNC]]: progresso sincroniza no login/reload (merge) e em tempo real só pra `seen`; `GRANT` de tabela corrigido; logout zera a tela; bugs do vídeo "revertendo" e do player sendo destruído por re-render corrigidos.
- [[CORE-DUR]]: duração de cada vídeo (YouTube Data API v3) cacheada em `public.video_duracoes`; tempo assistido/restante em destaque no painel de progresso.
- [[CORE-TRILHA]]: plano de estudo dia-a-dia automático (interleaving das 5 áreas, ~2h30/dia), seção "Sua Trilha de Estudo" no topo da sidebar, default `S.mod='dia1'`.
- **Bugfix crítico**: `let DAYS=buildTrilha()` rodava antes de `TRILHA_SECS`/`TRILHA_SEC_POR_DIA` existirem (TDZ) — quebrava a execução do script inteiro, deixando o site em branco. Usuário já tinha comitado essa versão quebrada. Corrigido e **validado executando o script extraído em Node com DOM simulado** (não só `--check` de sintaxe).
- [[CORE-STREAK]]: novo — ícone de chama (Lucide, SVG inline) no header com sequência de dias estudados, animação ao bater um novo dia, calendário mensal ao clicar (`S.activeDays`, sincroniza pela mesma tabela `progresso`, sem tabela nova). Lógica de sequência testada isoladamente em Node (4 cenários).

## Bloqueios
- Nenhum bloqueio técnico. **Pendente:**
  1. Testar no navegador: site carrega normal (não fica mais em branco), Trilha mostra "Dia 1" na sidebar, ícone de streak aparece no header e anima ao marcar a primeira aula do dia, calendário abre certo.
  2. Commit/push de tudo — a versão em produção (já comitada pelo usuário) está **quebrada** (tela em branco); esta sessão corrigiu isso localmente mas ainda não foi comitado de novo.
  3. Re-confirmar sync entre dois dispositivos (bugs que afetavam isso já foram corrigidos, mas não testado desde então).

## Riscos registrados (não bloqueiam)
- Falta policy de `delete` em `public.progresso`.
- Sem Supabase Realtime pra `mod`/`cur` — só `seen` é ao vivo.
- Sem SMTP próprio — cadastro/recuperação de senha usam e-mail nativo do Supabase (~2–4/hora).
- CORE-TRILHA: playlists fora do plano; estimativa de duração usa fallback até durações reais carregarem.
- CORE-STREAK: dia calculado pela data local do navegador (sem tratamento de fuso horário diferente).

### HANDOFF — 2026-12-07 (rodada 5)
Feito: bugfix crítico (site em branco, TDZ) com validação por execução real em Node (não só sintaxe) — ponto de atenção pra próximas sessões: sempre validar execução, não só `node --check`, quando houver `const`/`let` no escopo top-level referenciados por outra declaração top-level. Implementado CORE-STREAK (sequência de dias + calendário).
Em andamento: `index.html` e `docs/**` — a versão em produção está quebrada (branco); esta correção + a feature de streak ainda não foram comitadas.
Bloqueios: nenhum técnico. Falta QA manual no navegador e commit/push **urgente** (produção está no ar quebrada).
Decisões novas: nenhum ADR (nem o bugfix nem o streak envolvem decisão irreversível de arquitetura).
Próximo passo: usuário testa localmente ou direto no navegador após deploy → confirma que carrega normal e que o streak/calendário funcionam → commit/push → re-testar sync entre dispositivos → ciclo #1 fecha como DONE.
Specs alteradas: novo `docs/modules/CORE-STREAK/SPEC.md`, `docs/specs/04-MODULES.md` atualizado.
