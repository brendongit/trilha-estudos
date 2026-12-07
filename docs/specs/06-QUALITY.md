---
id: 06-QUALITY
versao: 1.0
atualizado_em: 2026-12-07
atualizado_por: TL-00
status: vigente
depende_de: [01-SCOPE]
---

## Definition of Done desta fase (login + Supabase)
- [ ] Usuário consegue criar conta, logar com e-mail+senha e recuperar a senha (link de e-mail → tela de nova senha).
- [ ] Logout funciona e não apaga o progresso local.
- [ ] Progresso feito deslogado, ao logar, é mesclado (não sobrescrito) com o progresso remoto.
- [ ] Progresso sincroniza entre dois dispositivos logados com a mesma conta (testado manualmente).
- [ ] App continua funcionando 100% offline/deslogado, sem erros no console.
- [ ] RLS da tabela `progresso` testada: um usuário não consegue ler/gravar o registro de outro (`auth.uid() != user_id`).
- [ ] Nenhuma chave secreta (`service_role`) exposta no cliente.
- [ ] Sem erro/warning no console.
- [ ] Responsivo nos mesmos breakpoints já usados (`1099px`, `760px`, `600px`).
- [ ] Acessível: modal de login navegável por teclado, foco visível, `label`/`aria` corretos (mesmo padrão do `.sheet` atual).
- [ ] `STATE.md` e specs afetadas atualizados no mesmo ciclo.
