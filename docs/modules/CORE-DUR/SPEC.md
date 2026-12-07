---
id: CORE-DUR
versao: 1.1
status: em-execucao
owner: AG-09
---

## Responsabilidade
Buscar a duração de cada vídeo (YouTube Data API v3), guardar num cache **compartilhado no Supabase** (`public.video_duracoes`), mostrar "mm:ss"/"h:mm:ss" junto das informações da aula, e agregar esses segundos pra mostrar tempo total assistido/restante no painel de progresso.

## Fora do escopo deste módulo
Player, progresso de estudo (`seen`) — isso é CORE-LAYOUT/[[CORE-SYNC]]. Este módulo resolve duração e os totais derivados dela.

## Interface pública
- Objeto em memória `DUR` (`{video_id: segundos}`), populado por `loadDurations()` no carregamento do app. Nenhum outro módulo escreve nele.
- Helpers: `fmtDur(seg)` → "mm:ss"/"h:mm:ss" (duração de 1 vídeo); `fmtHM(seg)` → "Xh Ymin" (totais); `timeTotals()` → `{totalSec, seenSec, remSec, known, total}`, consumido pelo painel de progresso (`panel()`).

## Dependências
Tabela `public.video_duracoes` ([[05-CONTRACTS]]), cliente Supabase, chave da YouTube Data API v3 (`YT_API_KEY`, restrita por domínio no Google Cloud Console — não é segredo de servidor, mas está restrita a `https://brendongit.github.io/*`). `timeTotals()` também lê `S.seen` (de [[CORE-SYNC]]).

## Arquivos (ownership)
`index.html` — `loadDurations()`, `fetchMissingDurations()`, `parseISODur()`, `fmtDur()`, `fmtHM()`, `timeTotals()`, e os pontos onde a duração é exibida (`stage()`, `cards()`, `panel()`). `supabase.sql` — tabela `video_duracoes`.

## Estados
- **Carregando**: nenhuma duração aparece ainda (não bloqueia a UI, aparece quando chega).
- **Cache completo**: toda aula não-playlist mostra "mm:ss" no chip da aula em destaque e no card da grade.
- **Playlist**: nunca mostra duração (não tem uma única; já tem a etiqueta "Playlist").
- **Sem sessão**: lê o cache existente normalmente (`select` é público); não busca vídeos novos na YouTube API nem grava (grava é só autenticado) — durações de aulas novas só aparecem depois que o dono logar pelo menos uma vez.
- **Erro de rede/API**: falha silenciosa (log no console), resto do app funciona normal, tenta de novo no próximo carregamento.

## Critérios de aceite
- [x] Duração aparece no chip da aula em destaque e nos cards da grade, só pra vídeos (não playlists).
- [x] Cache é lido do Supabase, não de `localStorage` — qualquer dispositivo/visitante vê sem precisar buscar de novo.
- [x] Busca na YouTube API só acontece pra vídeos que ainda não estão no cache remoto.
- [x] Gravação no cache só ocorre com sessão ativa (RLS exige `authenticated`).
- [x] Nenhum erro de rede (YouTube API fora do ar, cota excedida) quebra o resto do app.
- [x] Painel de progresso mostra "tempo assistido de tempo total" e "tempo restante", com nota explícita de que playlists não entram na conta — em destaque visual (`.timehero`), não como mais uma linha discreta.
- [x] Totais recalculam automaticamente conforme mais durações chegam do cache/API (sem precisar recarregar a página).

## Riscos / decisões pendentes
- A chave da YouTube API fica no cliente (`index.html`), restrita por domínio HTTP referrer — é o padrão aceitável pra chaves client-side do Google, mas registra o risco: se o referrer restriction for removido, qualquer um pode usar a cota com essa chave.
- Cota gratuita (10.000 unidades/dia) é muito maior que a necessidade real (~2 chamadas no total, 1 por lote de até 50 vídeos) — sem risco de esgotar.
- Se um vídeo for removido/ficar privado no YouTube, a aula correspondente nunca ganha duração (a chamada da API simplesmente não retorna aquele id) — comportamento aceito, não é erro.
- **[SUPOSIÇÃO]** Playlists ficam fora do total de tempo (não têm uma duração única conhecida) — undercounta o tempo real de conteúdo em ~4-5 playlists do array `M`. Se isso incomodar, seria preciso somar a duração de cada vídeo dentro da playlist individualmente (mudança de escopo, novo CR).
