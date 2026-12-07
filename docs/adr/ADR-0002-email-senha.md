---
id: ADR-0002
versao: 1.0
atualizado_em: 2026-12-07
atualizado_por: TL-00
status: vigente
---

# ADR-0002 — Login por e-mail + senha, substituindo Magic Link

## Contexto
[[ADR-0001-supabase-magic-link]] escolheu Magic Link por ser o fluxo de menor fricção. Na prática, o serviço de e-mail nativo do Supabase (o usuário optou por **não** configurar SMTP próprio — ver `DECISIONS-LOG`) tem um limite baixo de envio (~2–4 e-mails/hora), e Magic Link manda um e-mail em **todo** login — não só no cadastro. Isso estourou o limite durante o uso normal (erro "rate limit exceeded").

## Opções consideradas
1. **Manter Magic Link** e configurar SMTP próprio (Resend/Gmail) — usuário já recusou essa rota.
2. **E-mail + senha** — e-mail só é enviado no cadastro (confirmação, opcional) e em "esqueci minha senha"; login do dia a dia não depende de e-mail.

## Decisão
**E-mail + senha.** Confirmado pelo usuário em 2026-12-07.

## Consequências
- `index.html` (CORE-AUTH) agora tem 4 telas no mesmo modal (`.sheet`/`.panel`): entrar, criar conta, esqueci minha senha, escolher nova senha — reaproveitando os componentes existentes (`.ainput`, `.btn`, nova classe `.linklike` para os links de troca de modo, usando apenas tokens já existentes).
- Cadastro: se "Confirm email" estiver ativo no Supabase (padrão), o usuário recebe um e-mail de confirmação antes de poder entrar — ainda consome a cota do rate limit, mas só uma vez por conta, não a cada login. Se o usuário desativar essa opção no painel do Supabase, cadastro fica instantâneo, sem e-mail nenhum.
- "Esqueci minha senha" usa `resetPasswordForEmail` + evento `PASSWORD_RECOVERY` do Supabase Auth para mostrar a tela de nova senha quando o usuário volta pelo link do e-mail.
- `supabase.sql` e a tabela `progresso` **não mudam** — a mudança é só no método de autenticação, CORE-SYNC continua igual.
- Trocar de volta para Magic Link ou para OAuth exige novo ADR.
