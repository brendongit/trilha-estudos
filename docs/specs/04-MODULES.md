---
id: 04-MODULES
versao: 1.0
atualizado_em: 2026-12-07
atualizado_por: TL-00
status: vigente
depende_de: [02-ARCHITECTURE]
---

## Índice de módulos

| ID | Responsabilidade | Owner | Status |
|---|---|---|---|
| CORE-UI | Tokens, tipografia, componentes base (já existentes em `index.html`) | AG-04 | concluído (legado) |
| CORE-LAYOUT | Header, sidebar de temas, grid de aulas (já existentes) | AG-03 | concluído (legado) |
| CORE-AUTH | Login/cadastro/recuperação de senha via Supabase (e-mail+senha) | AG-09 | em-execução |
| CORE-SYNC | Merge, persistência e tempo real do progresso (`S`) no Supabase | AG-09 + AG-10 | em-execução |
| CORE-DUR | Duração dos vídeos (YouTube Data API) em cache compartilhado no Supabase | AG-09 + AG-10 | em-execução |
| CORE-TRILHA | Plano de estudo dia-a-dia gerado automaticamente (interleaving das 5 áreas) | AG-02 | em-execução |
| CORE-STREAK | Sequência de dias estudados (streak) + calendário no header | AG-03 | em-execução |

## Mapa de dependências
```
CORE-UI  ──┐
           ├──> CORE-AUTH ──> CORE-SYNC
CORE-LAYOUT┘
CORE-DUR (independente — só precisa do cliente Supabase; grava só se CORE-AUTH tiver sessão)
CORE-DUR ──> CORE-TRILHA (usa a duração de cada vídeo pra fechar os "Dias" em ~2h30)
```
CORE-AUTH precisa existir (expor sessão/usuário) antes de CORE-SYNC poder decidir quando sincronizar. CORE-DUR lê o cache de qualquer estado (logado ou não) mas só grava com sessão ativa. CORE-TRILHA só lê `M`/`DUR`/`S` (nunca escreve dado novo, é uma reorganização/view do conteúdo já existente) — por isso não precisa de tabela nova no Supabase. Nenhuma dependência circular.
