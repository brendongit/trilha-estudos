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
| CORE-SYNC | Merge e persistência do progresso (`S`) no Supabase | AG-09 + AG-10 | planejado |

## Mapa de dependências
```
CORE-UI  ──┐
           ├──> CORE-AUTH ──> CORE-SYNC
CORE-LAYOUT┘
```
CORE-AUTH precisa existir (expor sessão/usuário) antes de CORE-SYNC poder decidir quando sincronizar. Nenhuma dependência circular.
