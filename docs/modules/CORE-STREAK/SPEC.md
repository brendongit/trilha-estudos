---
id: CORE-STREAK
versao: 1.0
status: em-execucao
owner: AG-03
---

## Responsabilidade
Contabilizar sequência de dias com pelo menos 1 aula marcada como assistida ("day streak", estilo Duolingo), mostrar no header (ícone de chama + número) e um calendário com os dias marcados ao clicar.

## Fora do escopo deste módulo
Qualquer gamificação além da sequência (pontos, níveis, badges) — não foi pedido, não construído.

## Interface pública
- `S.activeDays`: `{"AAAA-MM-DD": 1}` — campo local (dentro do mesmo `S` do `localStorage`), sincronizado via [[CORE-SYNC]] numa **coluna própria** (`active_days`) na tabela `public.progresso` — mesma linha do usuário, sem tabela nova, mas separada da coluna `data` (que guarda `seen`/`mod`/`cur`/`openSec`/`openMod`).
- `markActiveToday()`: chamado só nas duas transições reais de "marcar aula como assistida" (botão da aula em destaque e checkbox da sidebar) — nunca ao desmarcar, nunca em merges/sincronizações.
- `computeStreak()` / `bestStreak()`: sequência atual e melhor sequência histórica, calculadas a partir de `S.activeDays`.
- Ícone no header (`#streak`, chama + número) e modal de calendário (`calendarSheet()`, reaproveita `.sheet`/`.panel`).

## Dependências
`S.seen` (gatilho), [[CORE-SYNC]] (persistência/sync), ícones Lucide (flame, calendar) embutidos como SVG inline — sem adicionar a lib via CDN/pacote, só os paths copiados (projeto não tem build step).

## Arquivos (ownership)
`index.html` — `flameSVG`/`calSVG`, `streakKey()`, `todayKey()`, `markActiveToday()`, `computeStreak()`, `bestStreak()`, `streakIcon()`, `calendarSheet()`, botão `#streak` no header, CSS `.streak`/`.calnav`/`.calgrid`/`.calday`/`@keyframes streakPop`.

## Estados
- **Sem sequência (0)**: ícone de chama cinza + "0".
- **Sequência ativa**: chama + número; anima (pop/rotate rápido) só no momento em que o dia é batido pela primeira vez na sessão — não anima em todo re-render.
- **Calendário aberto**: mês atual por padrão, navegação ← → entre meses, dias com atividade preenchidos na cor de acento, dia de hoje com contorno.
- **Streak "viva" sem ter estudado hoje ainda**: não zera até o dia virar sem atividade (mesma lógica do Duolingo — conta ontem como base se hoje ainda não teve nada).

## Critérios de aceite
- [x] Marcar 1 aula registra o dia corrente em `S.activeDays` (idempotente — marcar várias aulas no mesmo dia não duplica nem quebra nada).
- [x] Desmarcar uma aula **não** remove o dia de `S.activeDays` (um dia já estudado continua contando, mesmo revisando/desmarcando depois).
- [x] `computeStreak()`: sequência de hoje+ontem+anteontem = 3; sem ter estudado hoje mas tendo estudado ontem = sequência continua viva; buraco de 1 dia = zera. Testado isoladamente (Node), 4 cenários conferidos.
- [x] `bestStreak()` encontra a maior sequência histórica, mesmo que não seja a atual. Testado isoladamente.
- [ ] Testar visualmente no navegador: ícone aparece no header, anima ao marcar a primeira aula do dia, calendário abre e mostra os dias certos.

## Riscos / decisões pendentes
- **[SUPOSIÇÃO]** Dia é calculado pela data **local do navegador** (`Date` sem fuso manual) — se o usuário viajar de fuso ou o relógio do aparelho estiver errado, pode contar/perder um dia por engano. Aceitável para uso pessoal.
- Ícones Lucide foram reconstruídos à mão (path copiado do set Lucide, licença ISC, permite isso) em vez de importar a biblioteca inteira — mantém o projeto sem dependências/build step; se precisar de mais ícones Lucide depois, repetir o padrão (copiar o `<path>` do ícone específico).
