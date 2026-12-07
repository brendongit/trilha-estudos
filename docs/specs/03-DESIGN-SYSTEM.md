---
id: 03-DESIGN-SYSTEM
versao: 1.0
atualizado_em: 2026-12-07
atualizado_por: TL-00
status: vigente
depende_de: [00-CONTEXT]
---

## Tokens já existentes (extraídos do `:root` de `index.html`)
```
--bg:#14161a      fundo
--s1:#1b1e23      superfície 1 (cards, painéis)
--s2:#22262c      superfície 2 (hover, tags)
--line:#2c3138    bordas
--ink:#ddd8cd     texto principal
--mut:#9a978f     texto secundário
--acc:#7cc0b2     acento (verde-água) — ação primária, progresso
--max:#d08c6a / --alta:#8fa7d6 / --mod:#c2b07a   cores de prioridade dos módulos
```
Tipografia: **Manrope** (títulos, 700/800) + **Inter** (corpo, 400–600).

## Regra para o módulo de login (CORE-AUTH)
Nenhum token novo é necessário. O login **reaproveita** os componentes já existentes:
- `.sheet` / `.panel` (o mesmo modal usado no anel de progresso) para o formulário de e-mail.
- `.btn` / `.btn.pri` para o botão "Enviar link de acesso".
- `.ring` (canto superior direito do header) ganha um segundo estado: deslogado mostra ícone de "Entrar"; logado mostra o anel de progresso atual + opção de sair.

Valor hardcoded de cor/espaçamento fora desses tokens nesta feature = rejeição automática (regra do AG-04, Seção 3 do protocolo).
