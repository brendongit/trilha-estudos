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

### 2026-12-07 — Bug: progresso não aparecia em outro dispositivo logado
O quê: usuário reportou que marcar uma aula em um dispositivo não refletia em outro já logado com o mesmo e-mail. Causas identificadas em [[CORE-SYNC]]: (1) o `upsert` remoto tinha debounce de 800ms sem flush ao trocar de aba/dispositivo, podendo perder a gravação; (2) uma aba já aberta em outro dispositivo só buscava progresso remoto no login/reload, nunca de novo depois.
Correção: `flushSync()` dedicado, chamado imediatamente em `visibilitychange`→`hidden` e `pagehide`; e `syncOnLogin()` (merge remoto) chamado também em `visibilitychange`→`visible` quando há sessão ativa.
Impacto: `index.html` (`save`, nova `flushSync`, novos listeners) e `docs/modules/CORE-SYNC/SPEC.md` (v1.0 → v1.1, critérios de aceite atualizados). Pendente: usuário re-testar o fluxo ponta a ponta.

### 2026-12-07 — Decisão: sem SMTP próprio, só e-mail nativo do Supabase
O quê: durante o teste, o Magic Link bateu no limite de envio do serviço de e-mail padrão do Supabase ("rate limit exceeded"). Foi oferecida a opção de configurar SMTP próprio (Resend/Gmail) para remover esse limite; usuário decidiu **não** adicionar provedor externo — autenticação fica só pelo Supabase, com o e-mail nativo dele.
Por quê: preferência do usuário por manter a stack mais simples, sem depender de conta em terceiro provedor.
Impacto: nenhuma mudança de código ou de `supabase.sql`. Fica registrado como restrição aceita em [[CORE-AUTH]]/`STATE.md`: o serviço nativo limita a ~2–4 e-mails de login por hora; se isso incomodar no uso real, é CR novo (não reabrir sem decisão explícita).

### 2026-12-07 — CR: Magic Link → e-mail + senha (ADR-0002)
O quê: usuário pediu para trocar o método de login de Magic Link para e-mail+senha, com cadastro e "esqueci minha senha". [[ADR-0001-supabase-magic-link]] marcado como obsoleto, substituído por [[ADR-0002-email-senha]].
Por quê: login por senha não manda e-mail a cada acesso (só no cadastro, se "Confirm email" estiver ativo, e na recuperação de senha) — resolve de vez o estouro de rate limit do e-mail nativo do Supabase, já que o usuário decidiu não usar SMTP próprio.
Impacto: `index.html` — `authSheet()` reescrita com 4 modos (login/signup/forgot/reset), nova classe CSS `.linklike` (só usa tokens existentes), `onAuthStateChange` tratando o evento `PASSWORD_RECOVERY`. `docs/specs/01-SCOPE.md` (v1.0→v1.1) e `docs/modules/CORE-AUTH/SPEC.md` (v1.0→v2.0) reescritos. `supabase.sql`/CORE-SYNC não mudam. Descartado: todo o fluxo de Magic Link (`signInWithOtp`).

### 2026-12-07 — Config: "Confirm email" desligado no Supabase
O quê: primeiro cadastro de teste ficou esperando e-mail de confirmação que nunca chegou (mesmo problema de rate limit do e-mail nativo). Usuário desligou "Confirm email" em Supabase → Authentication → Providers → Email.
Por quê: elimina a dependência de e-mail no cadastro — `signUp` agora sempre retorna sessão imediata. Nenhuma mudança de código necessária, `authSheet()` já tratava os dois cenários (com e sem confirmação).
Impacto: nenhum no repositório. Fica registrado porque é uma suposição sobre o comportamento do cadastro em produção — se alguém reativar "Confirm email" no painel, o app volta a pedir confirmação automaticamente (o código não assume um ou outro).

### 2026-12-07 — Bug: modal ficava travado em "Entrando..."
O quê: após login/cadastro com sucesso, o modal de autenticação nunca fechava sozinho — o usuário via a mensagem "Entrando..." indefinidamente e parecia que o app tinha travado, mesmo com o login já tendo acontecido por trás do modal.
Correção: `authSheet()` agora fecha o `.sheet` automaticamente (`setTimeout` de 600ms) após sucesso de login ou de cadastro com sessão imediata.
Impacto: `index.html` (`authSheet`, branches `login` e `signup`). `docs/modules/CORE-AUTH/SPEC.md` critério de aceite atualizado.

### 2026-12-07 — Bug: progresso nunca gravava no Supabase (403 "permission denied")
O quê: sync entre dispositivos não funcionava porque toda chamada a `progresso` (select/upsert) retornava 403 com `permission denied for table progresso`. Diagnosticado via console do navegador (Network + warning de `flushSync`).
Causa: `supabase.sql` criava a tabela e as RLS policies, mas nunca dava `GRANT` de `select/insert/update` pro papel `authenticated` do Postgres. RLS só é avaliada depois do GRANT de tabela — sem ele, o Postgres bloqueia antes.
Correção: adicionado ao `supabase.sql`:
```sql
grant usage on schema public to authenticated;
grant select, insert, update on public.progresso to authenticated;
```
Usuário rodou manualmente no SQL Editor do Supabase (não precisou recriar a tabela).
Impacto: `supabase.sql` (versionado). Nenhuma mudança em `index.html` — o código de CORE-SYNC estava correto, o bug era só de permissão no banco.

### 2026-12-07 — CR: sync em tempo real (Supabase Realtime)
O quê: usuário testou com PC e celular logados simultaneamente e notou que marcar/desmarcar só refletia no outro dispositivo ao trocar de foco (comportamento documentado como fora de escopo em [[CORE-SYNC]]). Pedido para refletir na hora.
Decisão: implementar Supabase Realtime (`postgres_changes`) na tabela `progresso`, filtrado por `user_id`.
Impacto: `index.html` — `subscribeRealtime()`/`unsubscribeRealtime()` novas, chamadas em `syncOnLogin()` e no `onAuthStateChange` (desinscreve no logout). O handler substitui `seen`/`mod`/`cur` local pelo valor recebido (não faz merge por união, diferente do merge de login) e não toca em `openSec`/`openMod`. `supabase.sql` — adicionado `alter publication supabase_realtime add table public.progresso;`. `docs/modules/CORE-SYNC/SPEC.md` atualizado (estados e critérios de aceite).

### 2026-12-07 — CR: zerar a tela ao deslogar
O quê: usuário notou que a % de progresso continuava aparecendo depois de deslogar (achou que fosse cache do navegador — não é, é `localStorage`, que por design não era apagado no logout). Pedido para zerar a tela ao sair.
Decisão: no evento `SIGNED_OUT` (não em qualquer sessão nula — isso excluiria indevidamente quem nunca logou), resetar `S` para o estado inicial vazio e limpar o `localStorage`. O dado real permanece intacto no Supabase e volta ao logar de novo.
Impacto: `index.html` — bloco `SIGNED_OUT` dedicado dentro de `onAuthStateChange`, antes do `if(session)` genérico. `docs/modules/CORE-AUTH/SPEC.md` atualizado (estados e critérios de aceite).

### 2026-12-07 — Novo módulo CORE-DUR: duração dos vídeos, cache no Supabase (não local)
O quê: usuário pediu para mostrar a duração de cada aula junto das informações do vídeo. Pedido inicial era cachear em `localStorage`; usuário corrigiu para guardar no banco (Supabase), compartilhado entre dispositivos/visitantes.
Por quê: scraping da página do YouTube não funciona (testado via WebFetch, duração não vem no conteúdo processado) — única via confiável é a YouTube Data API v3, que exige API key. Usuário criou a chave (restrita por HTTP referrer ao domínio do GitHub Pages) e pediu cache em banco em vez de local, pra não depender de cada navegador buscar de novo.
Impacto: novo módulo [[CORE-DUR]]. `supabase.sql` — nova tabela `video_duracoes` (RLS: leitura pública, escrita só autenticado). `index.html` — `loadDurations()`, `fetchMissingDurations()`, `parseISODur()`, exibição em `stage()` e `cards()`. `docs/specs/04-MODULES.md` e `docs/specs/05-CONTRACTS.md` atualizados.

### 2026-12-07 — Bug: navegação revertia pro vídeo anterior aleatoriamente
O quê: usuário relatou que, ao trocar de aula, às vezes o app "voltava" pra aula anterior sozinho.
Causa: `onAuthStateChange` chamava `syncOnLogin()` (merge com o progresso remoto, incluindo `S.mod`) em **qualquer** evento com sessão ativa — inclusive `TOKEN_REFRESHED`, que o Supabase dispara periodicamente pra renovar o token, sem relação com login/logout. Se esse evento disparasse antes do `upsert` debounced (800ms) ter enviado a navegação mais recente, o merge trazia de volta o `mod`/vídeo que ainda estava salvo no banco, sobrescrevendo a navegação local.
Correção: `syncOnLogin()` agora só roda em `event==='SIGNED_IN'` ou `'INITIAL_SESSION'`. Outros eventos (`TOKEN_REFRESHED`, `USER_UPDATED` etc.) só atualizam `AUTH.session`, sem repetir o merge.
Impacto: `index.html` (`onAuthStateChange`). `docs/modules/CORE-SYNC/SPEC.md` risco documentado.

### 2026-12-07 — Bug: player de vídeo travava/resetava enquanto logado
O quê: usuário relatou que dar play ou alternar vídeos "ficava bugado" só quando logado.
Causa: `render()` chama `stage(m)`, que reconstruía o `#stage` inteiro (`innerHTML`) toda vez — inclusive quando o `render()` era disparado por eventos de fundo só existentes quando logado (eco do Realtime, `loadDurations()`/`fetchMissingDurations()` completando, merge de login). Isso destruía o `<iframe>` que estava tocando e voltava pra miniatura, mesmo sem o usuário ter feito nada.
Correção: `stage(m)` agora só reconstrói o player (thumbnail/iframe) quando o vídeo de destino muda (`key = módulo+índice` diferente do que está tocando); se for o mesmo vídeo já em reprodução, só atualiza o painel de informações ao lado (`.info`), preservando o iframe. Navegação explícita (Próxima/Anterior/clicar outra aula) continua resetando pro thumbnail normalmente.
Impacto: `index.html` (`stage()`, nova variável `playingKey`). Nenhuma mudança em `supabase.sql` ou nos outros módulos.

### 2026-12-07 — Bug: vídeo "voltava" pro atual ao trocar rápido
O quê: mesmo depois do fix do player, trocar de vídeo rápido ainda fazia a navegação "puxar de volta" pro vídeo anterior.
Causa: o handler do Realtime também sobrescrevia `S.mod`/`S.cur` com o eco do próprio `upsert`. Como existe latência entre o clique, o `upsert` debounced (800ms) e o eco chegar de volta pelo Realtime, clicar rápido o suficiente fazia um eco atrasado (de um clique anterior) chegar depois de uma navegação mais recente e reverter `S.cur` pro valor antigo.
Correção: o handler do Realtime agora só aplica `S.seen` (marcar/desmarcar assistida) — não toca mais em `S.mod`/`S.cur`. Posição de navegação entre dispositivos continua sincronizando no login/reload (merge do `syncOnLogin`), só não é mais "ao vivo" — o que é aceitável, já que não faz sentido um dispositivo pular de vídeo sozinho por causa do outro.
Impacto: `index.html` (`subscribeRealtime`). `docs/modules/CORE-SYNC/SPEC.md` atualizado.

### 2026-12-07 — Feature: tempo assistido/restante no painel de progresso
O quê: usuário pediu para contabilizar quanto tempo já foi assistido e quanto falta, usando as durações já cacheadas em [[CORE-DUR]].
Decisão: `DUR` passou a guardar segundos (não mais o texto "mm:ss") — `fmtDur()` formata duração de 1 vídeo, `fmtHM()` formata totais ("Xh Ymin"), `timeTotals()` soma `S.seen` × duração. Exibido no painel de progresso (`panel()`), como uma barra "Assistido: X de Y" + nota de tempo restante. Playlists não entram na conta (não têm duração única) — registrado como suposição aceita.
Impacto: `index.html` — `loadDurations()`/`fetchMissingDurations()` agora guardam `dur_seg` em `DUR` (a tabela `video_duracoes` não mudou, já tinha essa coluna); `stage()`/`cards()` passam a formatar via `fmtDur(DUR[v[0]])` em vez de ler texto direto. `docs/modules/CORE-DUR/SPEC.md` atualizado (v1.0→v1.1).

### 2026-12-07 — Ajuste visual: card de tempo em destaque + modal mais largo
O quê: usuário achou o tempo assistido/restante pouco visível (era só uma linha fina igual às outras) e o modal de progresso estreito.
Decisão: novo bloco `.timehero` (gradiente entre tokens `--s1`/`--s2`, valor grande em `--acc`, barra de 8px) vem logo abaixo do título "Seu progresso", antes dos 3 KPIs — dá destaque ao tempo restante sem criar token novo (só reusa `--s1`,`--s2`,`--line`,`--acc`,`--mut`, Manrope). `.panel` passou de `max-width:560px/padding:22px` para `640px/padding:30px`.
Impacto: `index.html` (CSS `.timehero`, `.panel`, `.kpis`; `panel()` reordenado). Nenhuma mudança de dados/lógica, só apresentação.

### 2026-12-07 — Nova feature: Trilha de Estudo (plano dia-a-dia gerado automaticamente)
O quê: usuário pediu um plano "Dia 1, Dia 2..." misturando as matérias (não estudar um módulo até o fim antes do próximo), pra fixar melhor o conteúdo pro concurso Petrobras Eng. de Software — com simulados externos nos fins de semana. Perguntado o ritmo: usuário respondeu ~2-3h/dia, rotina irregular (dois empregos), sem data real fixa — pediu tempo em vez de contagem de aulas, e flexibilidade pra "adiantar" dias quando tiver mais tempo livre.
Decisão: gerar a trilha **automaticamente** a partir do conteúdo já existente (não hardcoded à mão) — se o usuário editar `M` depois, a trilha se reorganiza sozinha. Algoritmo: round-robin dentro de cada uma das 5 grandes áreas (não esgota um módulo antes do próximo), e entre as áreas escolhe sempre a que proporcionalmente está "mais atrasada" em tempo consumido, até fechar ~2h30 (meio do intervalo de 2-3h informado) por "Dia". Playlists ficam fora (sem duração única). Nova seção "Sua Trilha de Estudo" no topo da sidebar, novo default `S.mod='dia1'`.
Impacto: `index.html` — renumeração de `m.s` em todos os módulos reais (+1), nova entrada em `SEC`, `TRILHA_SECS`/`TRILHA_SEC_POR_DIA`/`roundRobinQueue()`/`buildTrilha()` novos, `modOf()`/`side()` estendidos para ler `DAYS`, `panel()` ajustado pra não contar a seção da Trilha na lista "Por tema" (ela não tem conteúdo próprio, é view do mesmo conteúdo), default de `S.mod` trocado de `'agil'` para `'dia1'` (inicial e no reset do `SIGNED_OUT`). Novo módulo [[CORE-TRILHA]]. `docs/specs/01-SCOPE.md` (v1.1→v1.2) e `docs/specs/04-MODULES.md` atualizados. Testado isoladamente em Node antes de pedir teste no navegador: 112 aulas distribuídas, zero duplicadas, 5 áreas misturadas em ordem diferente a cada dia.

### 2026-12-07 — Bugfix: ordem de declaração quebrava o app inteiro (tela em branco)
O quê: usuário comitou e o site ficou completamente vazio (header sem título, sidebar/grade vazias).
Causa: `let DAYS=buildTrilha();` foi colocado logo após o array `SEC` (bem no início do script), mas `buildTrilha()` referencia `const TRILHA_SECS`/`TRILHA_SEC_POR_DIA`, que só eram declaradas muito mais abaixo no arquivo. `const`/`let` não sobem como função (ficam na "temporal dead zone") — acessar antes da linha de declaração lança `ReferenceError` e para a execução de todo o script, antes até do `render()` original rodar.
Correção: `TRILHA_SECS`/`TRILHA_SEC_POR_DIA` movidas para logo antes de `let DAYS=buildTrilha();`. Validado rodando o script extraído em Node com um DOM simulado (stub de `document`/`localStorage`/`navigator`/Supabase) — confirma execução completa sem erro, não só sintaxe.
Impacto: `index.html` (só reordenação de 2 `const`, nenhuma lógica mudou).

### 2026-12-07 — Nova feature: sequência de dias estudados (streak) + calendário
O quê: usuário pediu um ícone no header tipo "day streak" (sequência de dias estudados), com calendário marcando os dias que teve pelo menos 1 aula concluída, animação simples ao bater um novo dia, e abriu a porta pra usar ícones Lucide.
Decisão: novo campo `S.activeDays` (reaproveita a mesma sincronização de [[CORE-SYNC]], sem tabela nova no Supabase). Ícone de chama (path do Lucide "flame", copiado à mão, sem adicionar a lib via CDN — projeto não tem build step) no header mostra a sequência atual; clique abre calendário mensal (reaproveita `.sheet`/`.panel`) com navegação entre meses, sequência atual e melhor sequência histórica. Animação (`@keyframes streakPop`) só dispara no momento em que o dia é batido pela primeira vez (não em todo re-render) e respeita `prefers-reduced-motion` (regra global já existente no CSS).
Impacto: novo módulo [[CORE-STREAK]]. `index.html` — `S.activeDays` nos defaults (inicial e reset de `SIGNED_OUT`) e no merge de `syncOnLogin`/Realtime; `markActiveToday()` chamado só nas duas transições reais de marcar-como-assistida (nunca ao desmarcar). Lógica de sequência (`computeStreak`/`bestStreak`) testada isoladamente em Node com 4 cenários (sequência contínua, sequência "viva" sem estudar hoje ainda, sequência quebrada, melhor sequência histórica ≠ atual) — todos corretos. `docs/specs/04-MODULES.md` atualizado.

### 2026-12-07 — CR: `activeDays` migrado para coluna própria no Supabase
O quê: usuário perguntou onde o streak era salvo; ao saber que estava dentro do JSON da coluna `data`, pediu uma coluna própria (mais fácil de ver/consultar direto no Supabase, como a tabela de durações).
Decisão: nova coluna `active_days jsonb` em `public.progresso`, separada de `data`. Mesma linha por usuário, mesmas RLS policies (são por linha, cobrem qualquer coluna) — só precisou do `ALTER TABLE ADD COLUMN`, sem policy/grant novos.
Impacto: `supabase.sql` (`alter table ... add column if not exists active_days ...`). `index.html` — `flushSync()` agora envia `data` (sem `activeDays` dentro) e `active_days` como campo separado no `upsert`; `syncOnLogin()` faz `select('data,active_days')` e mescla cada um na sua variável; handler do Realtime lê `payload.new.active_days` em vez de `payload.new.data.activeDays`. `S.activeDays` (estado local/`localStorage`) não muda de formato, só a forma como é dividido ao sincronizar com o Supabase. `docs/specs/05-CONTRACTS.md` e `docs/modules/CORE-STREAK/SPEC.md` atualizados.

### 2026-12-07 — Feature: Picture-in-Picture pro player embutido
O quê: usuário pediu pra poder deixar o vídeo tocando numa janelinha flutuante (picture-in-picture) enquanto usa outras coisas.
Decisão: usar a **Document Picture-in-Picture API** (`documentPictureInPicture.requestWindow()`), que abre uma janela do sistema sempre-no-topo e aceita mover qualquer elemento (inclusive o `<iframe>` do YouTube) pra dentro dela — diferente do PiP nativo de `<video>`, que não funciona com iframe cross-origin via JS da página. Suportada hoje só em Chrome/Edge (Chromium); em outros navegadores (Firefox, Safari) o botão simplesmente não aparece (feature-detectado com `'documentPictureInPicture' in window`), sem quebrar nada.
Impacto: `index.html` — botão novo `.pipbtn` (ícone Lucide "picture-in-picture-2", `pipSVG`) sobre o player quando está tocando; ao clicar, move o `<iframe>` de verdade pra uma janela PiP (não recarrega o vídeo) e a área principal volta a mostrar a miniatura (`playingKey=null`). Nenhuma mudança no Supabase.
Risco: usuário ainda pode usar o PiP nativo do navegador clicando com o botão direito no vídeo dentro do player (funciona independente do nosso botão, é recurso do próprio Chrome) — nosso botão é só um atalho de um clique.

### 2026-12-07 — Feature: copiar conteúdo do dia (p/ gerar questões externamente)
O quê: usuário pediu um botão em cada "Dia" da Trilha pra copiar o que foi abordado nas aulas daquele dia, pra colar numa IA externa e gerar questões de estudo.
Decisão: botão "Copiar conteúdo do dia" (ícone Lucide "copy") dentro de cada Dia na sidebar, visível só nos pseudo-módulos da Trilha (`m.s===1`) — não nos módulos temáticos normais (não foi pedido lá). Texto copiado inclui, por aula: título + módulo real de origem (entre colchetes, já que um dia mistura várias matérias) + lista de tópicos/etiquetas. Usa `navigator.clipboard.writeText`; feedback inline no próprio botão ("✓ Copiado!") por ~2s, sem `alert()`.
Impacto: `index.html` — `copySVG`, `findRealModule()`, `dayContentText()`, `copyDayContent()`, botão `.copyday` dentro do loop de módulos em `side()`, handler no listener delegado de `sideEl`. Testado gerando o texto real do Dia 1 em Node — formato conferido manualmente, ficou legível. `docs/modules/CORE-TRILHA/SPEC.md` atualizado.

### 2026-12-07 — Ajuste: instrução de quiz embutida no texto copiado
O quê: usuário quer usar o conteúdo copiado pra gerar um quiz no Claude — múltipla escolha, nível Petrobras Eng. Software/Dataprev, sem feedback imediato por questão, só pontuação final no fim.
Decisão: em vez do usuário ter que escrever esse pedido toda vez, a instrução já vai embutida no texto que o botão "Copiar conteúdo do dia" copia — basta colar direto no Claude. Define 10 questões de múltipla escolha (4 alternativas), nível Cesgranrio/Petrobras/Dataprev, e as 3 regras: mostrar tudo de uma vez, não revelar certo/errado durante, só no final mostrar pontuação + gabarito + explicação.
Impacto: `index.html` (`dayContentText()` reescrita com o prefixo de instrução). Testado gerando o texto real do Dia 1 em Node — formato conferido.

### 2026-12-07 — Ajuste: quiz como artefato clicável (não texto corrido)
O quê: usuário pediu que o quiz gerado no Claude seja clicável — uma questão por vez, botão "Próxima" — em vez de texto numerado no chat.
Decisão: regra reescrita pra pedir explicitamente um artefato interativo (página HTML) com alternativas em botões e navegação por "Próxima", mantendo a regra de não revelar certo/errado até o final.
Impacto: `index.html` (`dayContentText()`, só o bloco de regras). Testado gerando o texto real de novo em Node — confirmado.
