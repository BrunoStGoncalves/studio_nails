# Instruções para o Claude Code neste repositório

## Contexto

Plataforma de gestão para estúdio de manicure. Três ambientes sobre a mesma base:
portal público de agendamento, painel da proprietária (acesso total) e painel da
manicure (acesso restrito à própria rotina).

A **fundação está pronta e testada**: banco modelado (25 tabelas), RLS em todas
as tabelas, autenticação, layout por perfil, dashboards com dado real, CRM de
clientes, comissionamento, ficha técnica, métricas de ocupação e no-show, e uma
suíte de 73 testes de regra e isolamento. O que falta é quase todo interface —
ver `docs/ARQUITETURA-SAAS.md` e `docs/ROADMAP-PROMPTS.md`.

## Antes de alterar qualquer arquivo

1. Leia `README.md`, `docs/ARQUITETURA-SAAS.md`, `docs/MODELO-DADOS.md` e as
   migrations em `supabase/migrations/`.
2. Verifique o que já existe antes de criar: tabela, RPC, policy, componente, rota.
3. Se a mudança toca o banco, escreva uma **nova** migration — nunca edite uma já
   aplicada.
4. Apresente o plano (schema, policies, impacto) antes de executar mudanças
   estruturais.

## Regras não negociáveis

- **Não substitua a stack.** React + TS + Vite + Tailwind + shadcn/ui + Supabase.
  Não adicione uma API própria (Nest/Express) entre o frontend e o Postgres: a
  autorização mora nas policies de RLS, e uma camada no meio duplica ou anula
  essa proteção. `docs/ARQUITETURA-SAAS.md` explica quando Next.js entra.
- **Permissão nunca é só no frontend.** Toda regra de acesso precisa de policy RLS
  e, quando limita *quais campos* um perfil pode mudar, de trigger.
- **Nunca exponha dado pessoal em endpoint público.** Consulta pública devolve
  apenas disponibilidade de horário. Nome, telefone, serviço e observação de
  cliente não saem do banco para o portal.
- **Zero dado fictício apresentado como real.** Indicador sem dado mostra estado
  vazio honesto. Nenhum número de enfeite, nenhum gráfico com `mock`.
- **Sem botão decorativo.** Se o módulo não existe, use `ModulePlaceholder` com o
  escopo previsto. Não crie tela que finge funcionar.
- **Credencial privada jamais no frontend.** Apenas `VITE_SUPABASE_URL` e
  `VITE_SUPABASE_ANON_KEY`. Token de WhatsApp e `service_role` vivem em Edge
  Function / variável de servidor.
- **Preserve valor histórico.** Atendimento e venda guardam snapshot de preço,
  nome e duração. Mudar o catálogo hoje não reescreve o passado.
- **Agendamento futuro não é receita.** Faturamento só conta transação `paid`.
- **Não marque mensagem como enviada sem confirmação do provedor.** Sem credencial
  configurada, prepare a estrutura e documente o que falta — não simule envio
  abrindo conversa no WhatsApp.

## Fluxo de trabalho

```bash
npm run dev          # desenvolvimento
npm run typecheck    # obrigatório antes de encerrar qualquer tarefa
npm run build        # typecheck + build
npm run db:types     # SEMPRE após mudar o schema
./scripts/test-db.sh # testes de regra e RLS (exige Postgres 16 local)
```

Ao terminar uma tarefa: `npm run typecheck` tem que passar limpo. Se tocou no
banco, `./scripts/test-db.sh` também — e acrescente teste para a regra nova.

## Convenções de código

- Alias `@/` aponta para `src/`.
- Um módulo por pasta em `src/features/<modulo>/`: página, componentes e
  `<modulo>.api.ts` com os acessos ao Supabase. Componente não chama `supabase`
  direto; chama a camada `.api.ts`.
- Dados de servidor via TanStack Query. Nada de `useEffect` com `fetch` manual.
- Formulários com validação antes do envio; erro de banco traduzido por
  `describeDbError` (`src/lib/supabase.ts`) — adicione a chave nova ao mapa.
- Tudo em `pt-BR`: rota, label, mensagem. Identificadores de banco e código em
  inglês (`customers`, `appointments`).
- Dinheiro, data, duração e telefone sempre por `src/lib/format.ts`.
- Cor **só** por token do tema (`bg-primary`, `text-muted-foreground`,
  `hsl(var(--chart-1))`). Nenhum hex solto. Hex em componente quebra os três
  temas de uma vez.
- Fonte por `font-sans` / `font-display`, que apontam para `--font-sans` e
  `--font-display`. Nunca `font-family` fixo.
- Estado de carregamento com `Skeleton`, estado vazio com `EmptyState`,
  confirmação com `toast` do `sonner`.
- Mobile-first de verdade: teste em 375px de largura.

## Nomenclatura no banco

- Tabela no plural em inglês, coluna em `snake_case`.
- Toda tabela de negócio carrega `establishment_id`.
- Função de sessão: `current_profile_id()`, `current_establishment_id()`,
  `current_user_role()`, `current_customer_id()`, `is_owner()`, `is_staff()`.
  Use-as nas policies — elas são `SECURITY DEFINER` justamente para evitar
  recursão entre policies.
- Trigger: `fn_<acao>` para a função, `trg_<tabela>_<acao>` para o trigger.
- RPC pública: `get_public_*`, `get_available_slots`, `create_online_booking`,
  `register_public_customer`. Toda RPC pública precisa de `revoke all ... from
  public` seguido do `grant execute` mínimo.

## Pegadinhas já resolvidas (não reintroduza)

- **Recursão de policy:** policy de `appointments` não pode consultar `customers`
  com RLS se a policy de `customers` consulta `appointments`. Use
  `current_customer_id()`.
- **Trigger de guarda x RPC:** `fn_guard_appointment_update` libera quando
  `current_profile_id()` é nulo, porque a reserva online roda em `SECURITY
  DEFINER` sem perfil interno e já validou tudo.
- **`weekday`** segue o ISO do Postgres: 1 = segunda … 7 = domingo
  (`extract(isodow from ...)`).
- **Profissional sem grade individual** cadastrada segue o horário do
  estabelecimento — não trate como indisponível.
- **Comissão nunca é recalculada no frontend.** Use `close_ticket`, que faz
  venda, itens, pagamentos e comissão numa transação só.
- **Taxa de cartão é rateada** pela proporção do item na comanda, nunca jogada
  inteira no primeiro serviço.
- **`UNIQUE` não barra duplicata com `NULL`.** A regra de comissão padrão usa
  índice com `coalesce`, não constraint.
