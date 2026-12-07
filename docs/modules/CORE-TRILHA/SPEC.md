---
id: CORE-TRILHA
versao: 1.0
status: em-execucao
owner: AG-02
---

## Responsabilidade
Gerar automaticamente um plano de estudo dia-a-dia ("Dia 1", "Dia 2", ...), misturando as 5 grandes áreas de conteúdo (interleaving) em vez de zerar um módulo antes de seguir pro próximo, respeitando um orçamento de tempo por dia (~2h30, meio do intervalo de 2-3h/dia do usuário). Aparece como uma seção própria no topo da sidebar ("Sua Trilha de Estudo").

## Motivação (pedagógica)
Usuário está se preparando pro concurso Petrobras Eng. de Software e quer fixar o máximo possível. Estudar um módulo até o fim antes de ir pro próximo (block practice) é pior pra retenção do que alternar entre assuntos diferentes (**interleaving**) — a literatura de aprendizagem mostra que misturar tópicos, mesmo custando mais esforço no momento, melhora a retenção e a capacidade de diferenciar/aplicar o conteúdo depois (relevante numa prova que mistura tudo). Os simulados que o usuário já planeja fazer fora do app, nos fins de semana, cobrem a parte de **retrieval practice** (testar a memória ativamente) — não foi duplicado dentro do app pra não aumentar escopo sem necessidade.

## Fora do escopo deste módulo
Revisão espaçada automática (repetir uma aula já vista depois de X dias) — não implementado nesta versão; os simulados externos já cumprem esse papel. Fica registrado como ideia futura, não construída.

## Algoritmo
1. Agrupa os módulos reais em 5 áreas (`TRILHA_SECS`): Eng. Software/Arq/Ágil, Linguagens/ED/Dev, Banco de Dados, DevOps/Cloud/Infra/Segurança/Governança, Português/Inglês/Raciocínio.
2. Dentro de cada área, intercala os módulos entre si (round-robin: 1 aula de cada módulo da área por vez, não esgota um módulo antes de passar pro próximo).
3. Entre as áreas, escolhe sempre a área que proporcionalmente consumiu **menos** do seu peso total até agora (peso = soma da duração de todas as aulas da área) — garante que todas as áreas avancem juntas e terminem perto uma da outra, em vez de uma área acabar muito antes.
4. Acumula aulas num "Dia" até passar de ~2h30 (`TRILHA_SEC_POR_DIA = 9000s`), aí fecha o dia e começa o próximo.
5. **Playlists ficam de fora** do cálculo (não têm uma duração única confiável) — continuam acessíveis normalmente pelos módulos originais, só não entram na Trilha sequencial.
6. Enquanto a duração de alguma aula ainda não foi buscada (ver [[CORE-DUR]]), usa a média das durações já conhecidas (ou 480s/8min se nenhuma ainda) como estimativa — a trilha é **recalculada** automaticamente sempre que novas durações chegam, então os primeiros segundos/minutos depois de abrir o app os "Dias" podem se reorganizar levemente até as durações reais carregarem.

## Interface pública
- `buildTrilha()` → `DAYS` (array de pseudo-módulos no mesmo formato de `M`: `{s:1, id:'diaN', n:'Dia N', p:'max', h, d, v:[...]}`), reconstruído em `loadDurations()` e `fetchMissingDurations()`.
- `DAYS` é consumido por `modOf()` e `side()` exatamente como os módulos reais — **nenhuma aula é duplicada**: cada entrada de `DAYS[].v` é a mesma referência de `[videoId, título, assuntos, flags]` que já existe em `M`, então marcar como assistida pela Trilha ou pelo módulo original é a mesma coisa (`S.seen` é a mesma chave).
- `dayContentText(m)` / `findRealModule(vid)` / `copyDayContent(id,btn)`: montam um texto com título + tópicos de cada aula do dia (incluindo o módulo de origem entre colchetes, já que um dia mistura vários) e copiam pra área de transferência via `navigator.clipboard.writeText` — botão "Copiar conteúdo do dia" em cada Dia da sidebar, pra colar numa IA externa e gerar questões de concurso.

## Dependências
`M`/`SEC` (conteúdo e seções reais), `DUR` ([[CORE-DUR]], duração de cada vídeo), `fmtHM()`.

## Arquivos (ownership)
`index.html` — `TRILHA_SECS`, `TRILHA_SEC_POR_DIA`, `roundRobinQueue()`, `buildTrilha()`, renumeração de `m.s` em todos os módulos reais (+1, pra abrir a seção 1 pra Trilha), nova entrada em `SEC`, `modOf()`/`side()` estendidos pra consultar `DAYS`, novo default `S.mod='dia1'`.

## Estados
- **Carregando (sem durações ainda)**: Trilha aparece de qualquer forma, com estimativas; se reorganiza sozinha quando as durações reais chegam.
- **Dia atual**: aparece aberto por padrão na sidebar (mesma lógica de "módulo atual" que já existia).
- **Todas as aulas de um dia concluídas**: dia mostra X/X na sidebar, igual a um módulo comum.

## Critérios de aceite
- [x] Nenhuma aula aparece duplicada nem fica de fora da Trilha (exceto playlists, por design).
- [x] Cada "Dia" soma perto de ~2h30 (pode variar com a última aula do dia, "estoura" um pouco em vez de cortar no meio).
- [x] As 5 áreas aparecem misturadas em cada dia (não é só uma área grande seguida da outra).
- [x] Marcar uma aula como assistida pela Trilha reflete no módulo original (e vice-versa) — é o mesmo dado.
- [ ] Testar visualmente no navegador: sidebar mostra "Sua Trilha de Estudo" no topo, abre no "Dia 1" por padrão pra quem nunca usou o app.

## Riscos / decisões pendentes
- **[SUPOSIÇÃO]** Meta de ~2h30/dia foi escolhida como o meio do intervalo de 2-3h que o usuário informou — ele pode "adiantar" mais de um Dia no mesmo dia real quando tiver mais tempo livre (não há nenhuma lógica de calendário/data real amarrada a isso, de propósito, pra caber na rotina irregular dele).
- Estimativa por fallback (480s) antes das durações reais carregarem pode fazer os primeiros "Dias" mostrados mudarem de tamanho/composição assim que a Trilha recalcula — comportamento esperado, não é bug.
- `h` (matiz da capa) fixo em 170 pra todos os dias — decorativo, só importa pra eventuais playlists dentro de um dia (não acontece hoje, já que playlists são excluídas).
