---
id: AGENTS
versao: 1.0
atualizado_em: 2026-12-07
atualizado_por: TL-00
status: vigente
---

# Time de agentes — Trilha TI · Concurso

Perfil detectado: **PWA estática pessoal, evoluindo para "app com backend leve"** (Supabase = backend as a service). Por isso o time base de landing page (Seção 10) foi estendido com AG-09/AG-10 (Seção 11).

| Agente | Missão | Owner de arquivos | Proibido |
|---|---|---|---|
| **TL-00** Tech Leader | Contexto, arquitetura, delegação, aprovação | `docs/**` | Codar feature grande sozinho sem passar pelo pipeline |
| **AG-01** Spec & Context Keeper | Specs 00/01/05, glossário | `docs/specs/00*`, `01*`, `05*` | Gerar spec sem critério de aceite testável |
| **AG-02** Architect | Arquitetura, módulos, ADRs | `docs/specs/02*`, `04*`, `docs/adr/**` | Fixar decisão irreversível sem 2 opções + trade-off |
| **AG-03** Frontend Engineer | UI do modal de login, botão de header | `index.html` (seções de markup/CSS do header e `.sheet`) | Criar token novo; mudar contrato de `S` |
| **AG-04** UI/UX & Design System | Tokens e estados visuais do login | `docs/specs/03*` | Valor hardcoded fora dos tokens |
| **AG-06** QA & Reviewer | Revisar contra spec + DoD, testar fluxo ponta a ponta (2 dispositivos) | `docs/specs/06*` | Aprovar sem testar merge de progresso |
| **AG-08** Sync & Anti-Drift | Comparar código × specs, relatório de drift | — | Declarar DONE sem `STATE.md` atualizado |
| **AG-09** Backend (Supabase) | Cliente Supabase, auth, upsert de progresso | bloco `<script>` de integração Supabase em `index.html` | Colocar `service_role key` no cliente |
| **AG-10** Data | Schema, RLS, policies em `supabase.sql` | `supabase.sql` | Desabilitar RLS |

Não existem AG-05 (Conversion & Forms) e AG-07 (Perf/SEO/A11y dedicados) como papéis ativos nesta fase — não há formulário de conversão nem necessidade de auditoria de SEO; A11y básica é responsabilidade do AG-03/AG-06 dentro do DoD.
