---
id: ADR-0001
versao: 1.1
atualizado_em: 2026-12-07
atualizado_por: TL-00
status: obsoleto
---

> **Obsoleto** — substituído por [[ADR-0002-email-senha]] em 2026-12-07. Motivo: o serviço de e-mail nativo do Supabase tem rate limit baixo (2–4/hora) e Magic Link manda e-mail em *todo* login, o que estourava o limite no uso real. Mantido aqui só para histórico.

# ADR-0001 — Supabase como backend de auth/dados, login por Magic Link

## Contexto
O projeto precisa de login e de um lugar para persistir o progresso de estudo entre dispositivos. O usuário já havia esboçado `supabase.sql` com uma tabela `progresso` presa a `auth.users` — ou seja, Supabase já era a direção pretendida antes deste documento. Faltava decidir o **método de login**.

## Opções consideradas
1. **Magic Link (e-mail)** — sem senha, um clique no e-mail recebido.
2. **E-mail + senha** — fluxo tradicional, exige telas de cadastro/recuperação de senha.
3. **OAuth Google** — um clique, mas exige configurar client ID/secret do Google no painel do Supabase antes de funcionar.

## Decisão
**Magic Link.** Confirmado pelo usuário em 2026-12-07.

Motivo: é o fluxo com menor fricção e menos código para um app de uso pessoal — sem gestão de senha, sem tela de "esqueci minha senha", sem dependência de configurar provedor OAuth externo antes de ter login funcionando.

## Consequências
- Login exige acesso ao e-mail no momento do acesso (não funciona 100% offline na primeira vez em um dispositivo novo).
- Precisamos configurar, no painel do Supabase, a URL de redirect (Site URL / Redirect URLs) para o domínio do GitHub Pages — senão o link do e-mail não retorna para o app corretamente.
- Trocar para senha ou OAuth depois exige um novo ADR (mudança de estratégia de autenticação é decisão irreversível, Seção 7.5 do protocolo).
