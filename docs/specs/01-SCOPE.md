---
id: 01-SCOPE
versao: 1.0
atualizado_em: 2026-12-07
atualizado_por: TL-00
status: vigente
depende_de: [00-CONTEXT]
---

## O que É
- Login via **Magic Link** (e-mail, sem senha), usando Supabase Auth.
- Sincronização do objeto de progresso `S` entre dispositivos logados, usando a tabela `public.progresso`.
- Fallback total em `localStorage` quando deslogado ou offline — o app continua funcional sem login (mantém o comportamento atual).
- Merge nao-destrutivo entre progresso local e remoto no primeiro login de um dispositivo.

## O que NÃO É (escopo negativo)
- **Não** há múltiplos perfis, equipes ou compartilhamento de progresso entre usuários.
- **Não** há cadastro de senha, recuperação de senha ou OAuth (Google etc.) nesta fase — decisão registrada em [[ADR-0001-supabase-magic-link]].
- **Não** há painel administrativo, edição de aulas/módulos via UI (continua editando o array `M` no código).
- **Não** há backend próprio (API custom) — toda a lógica de servidor é o próprio Supabase (Auth + Postgres + RLS).
- **Não** há migração de banco via CLI/CI nesta fase — o `supabase.sql` é aplicado manualmente no SQL Editor do Supabase (já é a prática adotada, ver comentário no topo do arquivo).
