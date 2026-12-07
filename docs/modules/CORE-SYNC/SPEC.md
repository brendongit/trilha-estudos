---
id: CORE-SYNC
versao: 1.0
status: planejado
owner: AG-09
---

## Responsabilidade
Manter o objeto de progresso `S` sincronizado entre `localStorage` e a tabela `public.progresso` do Supabase, sempre que houver sessão ativa.

## Fora do escopo deste módulo
Login/logout em si — isso é [[CORE-AUTH]]. Este módulo só reage à sessão que já existe.

## Interface pública
Nenhuma UI própria. Se liga ao `save()` já existente no código (hoje só grava em `localStorage`) e ao callback de `onAuthStateChange` de CORE-AUTH.

## Dependências
[[CORE-AUTH]] (sessão), tabela `progresso` ([[05-CONTRACTS]]).

## Arquivos (ownership)
`index.html` — função `save()` existente (estendida, não reescrita) e nova função de merge/upsert.

## Estados
- **Sem sessão**: comportamento idêntico ao atual, só `localStorage`.
- **Login em dispositivo com progresso local prévio**: merge não-destrutivo (união de `seen`; `mod`/`cur` do merge mantém o que tiver timestamp mais recente — como não há timestamp por campo hoje, assume-se o remoto como base e aplica por cima o `seen` local que o remoto não tinha).
- **Sincronizando**: `upsert` debounced (não bloqueia a UI, sem spinner — é instantâneo o suficiente pelo tamanho do payload).
- **Erro de rede ao salvar remoto**: falha silenciosa (log no console), `localStorage` já tem a gravação, tenta de novo na próxima mudança.

## Critérios de aceite
- [ ] Primeiro login em um dispositivo com progresso local não apaga nada que já existia remotamente nem localmente.
- [ ] Progresso marcado em um dispositivo aparece no outro após login + reload.
- [ ] `upsert` usa `auth.uid()` implícito via RLS — nunca envia `user_id` vindo do cliente sem validação.
- [ ] Falha de rede no `upsert` não gera erro visível ao usuário nem perde o progresso local.

## Riscos / decisões pendentes
- Estratégia de merge por "remoto como base" é uma simplificação razoável para uso solo (um usuário, poucos dispositivos) — **[SUPOSIÇÃO]**. Se precisar de merge mais fino (last-write-wins por campo), exige guardar timestamp por item e é mudança de escopo (novo CR).
- Falta policy de `delete` na tabela — não bloqueia esta fase, mas fica registrado para quando houver fluxo de "resetar progresso".
