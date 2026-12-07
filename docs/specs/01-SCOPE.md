---
id: 01-SCOPE
versao: 1.2
atualizado_em: 2026-12-07
atualizado_por: TL-00
status: vigente
depende_de: [00-CONTEXT]
---

## O que É
- Login via **e-mail + senha**, usando Supabase Auth (substituiu Magic Link — ver [[ADR-0002-email-senha]]).
- Cadastro de conta nova e fluxo de "esqueci minha senha" (`resetPasswordForEmail` + tela de nova senha via evento `PASSWORD_RECOVERY`).
- Sincronização do objeto de progresso `S` entre dispositivos logados, usando a tabela `public.progresso`.
- Fallback total em `localStorage` quando deslogado ou offline — o app continua funcional sem login (mantém o comportamento atual).
- Merge não-destrutivo entre progresso local e remoto no primeiro login de um dispositivo.
- Duração de cada vídeo (YouTube Data API), cacheada no Supabase, com total de tempo assistido/restante no painel de progresso ([[CORE-DUR]]).
- **Trilha de Estudo** ([[CORE-TRILHA]]): plano dia-a-dia gerado automaticamente a partir do conteúdo existente, misturando as 5 grandes áreas (interleaving) em blocos de ~2h30, virando a seção padrão/recomendada da sidebar.

## O que NÃO É (escopo negativo)
- **Não** há múltiplos perfis, equipes ou compartilhamento de progresso entre usuários.
- **Não** há login por Magic Link ou OAuth (Google etc.) nesta fase — decisão revertida, ver [[ADR-0001-supabase-magic-link]] (obsoleto) e [[ADR-0002-email-senha]] (vigente).
- **Não** há painel administrativo, edição de aulas/módulos via UI (continua editando o array `M` no código).
- **Não** há backend próprio (API custom) — toda a lógica de servidor é o próprio Supabase (Auth + Postgres + RLS).
- **Não** há migração de banco via CLI/CI nesta fase — o `supabase.sql` é aplicado manualmente no SQL Editor do Supabase (já é a prática adotada, ver comentário no topo do arquivo).
- **Não** há revisão espaçada automática dentro do app (repetir aula já vista depois de X dias) — os simulados externos do usuário, nos fins de semana, cobrem esse papel. Nem data/calendário real amarrado aos "Dias" da Trilha — é sequencial e autopaceado, de propósito.
