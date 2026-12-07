# Trilha TI · Concurso

Plataforma pessoal de estudo para concurso de TI, com videoaulas do YouTube organizadas por tema e prioridade.

## Publicar no GitHub Pages

1. Crie um repositório (ex.: `trilha-ti`) e envie todos os arquivos desta pasta para a raiz dele.
2. No repositório: **Settings → Pages → Build and deployment → Source: Deploy from a branch**, branch `main`, pasta `/ (root)`. Salve.
3. Em 1 a 2 minutos o site fica em `https://SEU-USUARIO.github.io/trilha-ti/`.

## Instalar no celular

- **Android (Chrome):** abra o link, menu ⋮ → *Instalar app* / *Adicionar à tela inicial*.
- **iPhone (Safari):** abra o link, botão Compartilhar → *Adicionar à Tela de Início*.

## Observações

- O progresso fica salvo no navegador de cada aparelho (localStorage).
- Toque na capa para assistir embutido. Se o dono do vídeo bloquear embed, use "Abrir no YouTube".
- Para editar aulas, mexa no array `M` dentro do `<script>` do `index.html`: cada aula é `[id do YouTube, título, [assuntos], flags]` (`e` = inglês, `l` = playlist).
