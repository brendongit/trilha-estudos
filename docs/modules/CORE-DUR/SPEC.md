---
id: CORE-DUR
versao: 1.0
status: em-execucao
owner: AG-09
---

## Responsabilidade
Buscar a duração de cada vídeo (YouTube Data API v3) e guardar num cache **compartilhado no Supabase** (`public.video_duracoes`), mostrando "mm:ss" junto das informações da aula.

## Fora do escopo deste módulo
Player, progresso de estudo (`seen`) — isso é CORE-LAYOUT/[[CORE-SYNC]]. Este módulo só resolve duração.

## Interface pública
Objeto em memória `DUR` (`{video_id: "mm:ss"}`), populado por `loadDurations()` no carregamento do app. Nenhum outro módulo escreve nele.

## Dependências
Tabela `public.video_duracoes` ([[05-CONTRACTS]]), cliente Supabase, chave da YouTube Data API v3 (`YT_API_KEY`, restrita por domínio no Google Cloud Console — não é segredo de servidor, mas está restrita a `https://brendongit.github.io/*`).

## Arquivos (ownership)
`index.html` — `loadDurations()`, `fetchMissingDurations()`, `parseISODur()`, e os pontos onde `DUR[v[0]]` é exibido (`stage()`, `cards()`). `supabase.sql` — tabela `video_duracoes`.

## Estados
- **Carregando**: nenhuma duração aparece ainda (não bloqueia a UI, aparece quando chega).
- **Cache completo**: toda aula não-playlist mostra "mm:ss" no chip da aula em destaque e no card da grade.
- **Playlist**: nunca mostra duração (não tem uma única; já tem a etiqueta "Playlist").
- **Sem sessão**: lê o cache existente normalmente (`select` é público); não busca vídeos novos na YouTube API nem grava (grava é só autenticado) — durações de aulas novas só aparecem depois que o dono logar pelo menos uma vez.
- **Erro de rede/API**: falha silenciosa (log no console), resto do app funciona normal, tenta de novo no próximo carregamento.

## Critérios de aceite
- [ ] Duração aparece no chip da aula em destaque e nos cards da grade, só pra vídeos (não playlists).
- [ ] Cache é lido do Supabase, não de `localStorage` — qualquer dispositivo/visitante vê sem precisar buscar de novo.
- [ ] Busca na YouTube API só acontece pra vídeos que ainda não estão no cache remoto.
- [ ] Gravação no cache só ocorre com sessão ativa (RLS exige `authenticated`).
- [ ] Nenhum erro de rede (YouTube API fora do ar, cota excedida) quebra o resto do app.

## Riscos / decisões pendentes
- A chave da YouTube API fica no cliente (`index.html`), restrita por domínio HTTP referrer — é o padrão aceitável pra chaves client-side do Google, mas registra o risco: se o referrer restriction for removido, qualquer um pode usar a cota com essa chave.
- Cota gratuita (10.000 unidades/dia) é muito maior que a necessidade real (~2 chamadas no total, 1 por lote de até 50 vídeos) — sem risco de esgotar.
- Se um vídeo for removido/ficar privado no YouTube, a aula correspondente nunca ganha duração (a chamada da API simplesmente não retorna aquele id) — comportamento aceito, não é erro.
