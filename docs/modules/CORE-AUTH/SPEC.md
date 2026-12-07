---
id: CORE-AUTH
versao: 2.0
status: em-execucao
owner: AG-09
---

## Responsabilidade
Autenticar o usuário via Supabase Auth com **e-mail + senha** (login, cadastro, recuperação de senha) e expor o estado de sessão (logado/deslogado) para o resto do app. Método trocado de Magic Link para e-mail+senha em 2026-12-07 — ver [[ADR-0002-email-senha]].

## Fora do escopo deste módulo
Merge e persistência do progresso em si — isso é [[CORE-SYNC]]. Este módulo só cuida de entrar/sair/cadastrar/recuperar senha.

## Interface pública
- Evento global consumido por outros módulos: `supabase.auth.onAuthStateChange(callback)`, incluindo o evento especial `PASSWORD_RECOVERY`.
- UI: botão no header (`#ring`, reaproveitado) que abre modal (reaproveita `.sheet`/`.panel`) quando deslogado; mostra e-mail + "Sair" no painel de progresso quando logado.
- Modal único com 4 modos, trocados via links de texto (`.linklike`, única classe nova — usa só `var(--acc)` já existente): `login`, `signup`, `forgot`, `reset`.

## Dependências
`CORE-UI` (tokens, `.sheet`/`.btn`/`.ainput`), cliente Supabase configurado ([[05-CONTRACTS]]).

## Arquivos (ownership)
`index.html` — bloco de script de inicialização do cliente Supabase e a função `authSheet(mode)` com seus handlers (seção isolada do restante do `<script>`).

## Estados
- **Deslogado (nunca logou)**: botão "Entrar" no header; progresso local em `localStorage` funciona normal, nunca é apagado.
- **Deslogado (acabou de sair, evento `SIGNED_OUT`)**: progresso visualmente zerado (`S` resetado e `localStorage` limpo) — o dado real continua no Supabase, volta ao logar de novo.
- **Modo login**: e-mail + senha; links para "Criar conta" e "Esqueci minha senha".
- **Modo signup**: e-mail + senha + confirmar senha; valida client-side que as duas senhas coincidem antes de chamar a API.
  - Se "Confirm email" estiver ativo no Supabase: mensagem pedindo para confirmar o e-mail antes de entrar.
  - Se estiver desativado: sessão já vem pronta no retorno do `signUp` e o login acontece direto.
- **Modo forgot**: só e-mail; chama `resetPasswordForEmail`.
- **Modo reset**: só nova senha; aberto automaticamente quando o Supabase dispara o evento `PASSWORD_RECOVERY` (usuário clicou no link do e-mail de recuperação); chama `updateUser({password})`.
- **Logado**: e-mail do usuário visível no painel de progresso, botão "Sair".
- **Erro** (credenciais inválidas, senhas não coincidem, e-mail já cadastrado, rate limit): mensagem de erro inline, sem perder os valores digitados, botão de submit reabilitado.

## Critérios de aceite
- [ ] Login/cadastro com sucesso fecha o modal automaticamente (não trava em "Entrando...") e o header atualiza sem recarregar a página.
- [ ] Login com credenciais erradas mostra erro específico ("e-mail ou senha incorretos"), não um erro técnico genérico.
- [ ] Cadastro com senhas diferentes é bloqueado no cliente, sem chamar a API.
- [ ] Cadastro funciona tanto com "Confirm email" ligado (mostra instrução) quanto desligado (loga direto) — não assume nenhum dos dois.
- [ ] "Esqueci minha senha" envia o e-mail e, ao clicar no link, abre automaticamente a tela de nova senha.
- [ ] Logout (evento `SIGNED_OUT`) chama `supabase.auth.signOut()`, volta ao estado deslogado, **zera a tela** (progresso volta a 0%) e limpa o `localStorage` — o dado continua intacto no Supabase, reaparece ao logar de novo via [[CORE-SYNC]].
- [ ] O reset de tela só acontece no evento `SIGNED_OUT` explícito — nunca ao simplesmente abrir o app deslogado (não pode apagar progresso de quem nunca criou conta).
- [ ] Nenhum erro de rede quebra o restante do app (falha no login não impede uso offline).
- [ ] Nenhum CSS novo fora dos tokens existentes (`.linklike` usa só `var(--acc)`).

## Riscos / decisões pendentes
- Depende da configuração de "Confirm email" no painel do Supabase, que é decisão do usuário fora do repositório — o código cobre os dois cenários, mas não decide por ele.
- E-mails de confirmação de cadastro e de recuperação de senha ainda contam na cota do rate limit nativo do Supabase (~2–4/hora) — bem mais raro que o Magic Link antigo (que gastava cota em todo login), mas não é zero.
