---
id: CORE-AUTH
versao: 1.0
status: planejado
owner: AG-09
---

## Responsabilidade
Autenticar o usuário via Supabase Magic Link e expor o estado de sessão (logado/deslogado) para o resto do app.

## Fora do escopo deste módulo
Merge e persistência do progresso em si — isso é [[CORE-SYNC]]. Este módulo só cuida de entrar/sair.

## Interface pública
- Evento global consumido por outros módulos: `supabase.auth.onAuthStateChange(callback)`.
- Função exposta: `getSession()` → sessão atual ou `null`.
- UI: botão no header (`#ring`, reaproveitado) que abre modal de login (reaproveita `.sheet`/`.panel`) quando deslogado; mostra avatar/e-mail + opção "Sair" quando logado.

## Dependências
`CORE-UI` (tokens, `.sheet`/`.btn`), cliente Supabase configurado ([[05-CONTRACTS]]).

## Arquivos (ownership)
`index.html` — bloco de script de inicialização do cliente Supabase e o markup/handlers do modal de login (seção nova, isolada do restante do `<script>`).

## Estados
- **Deslogado** (padrão hoje): botão "Entrar" no header.
- **Aguardando e-mail**: campo de e-mail + botão "Enviar link".
- **Link enviado**: mensagem "Confira seu e-mail" + opção de reenviar.
- **Logado**: e-mail do usuário visível, botão "Sair".
- **Erro** (e-mail inválido, rate limit do Supabase): mensagem de erro inline, sem perder o valor digitado.

## Critérios de aceite
- [ ] Botão de login abre modal reaproveitando `.sheet`/`.panel` existentes (sem CSS novo fora de tokens).
- [ ] `signInWithOtp` disparado só com e-mail válido (validação de formato antes de chamar a API).
- [ ] `onAuthStateChange` atualiza o header sem precisar recarregar a página.
- [ ] Logout chama `supabase.auth.signOut()` e volta ao estado deslogado, sem apagar `localStorage`.
- [ ] Nenhum erro de rede quebra o restante do app (falha no login não impede uso offline).

## Riscos / decisões pendentes
- Falta confirmar com o usuário a **Project URL** e a **anon key** do Supabase (bloqueante para ligar o cliente de verdade).
- Falta confirmar o **Redirect URL** cadastrado no painel do Supabase apontando para o domínio do GitHub Pages.
