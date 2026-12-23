# Studio — Plataforma de Gestão para Estúdio de Beleza

Sistema de gestão para estúdios de manicure, pedicure e serviços de beleza, com
três ambientes sobre a mesma base de dados: portal público de agendamento,
painel da proprietária e painel individual da manicure.

**Stack:** React 18 + TypeScript + Vite + Tailwind CSS + shadcn/ui · Supabase
(PostgreSQL + Auth + Row Level Security) · Recharts · Vercel.

---

## O que já está pronto (e o que não está)

Leia isto antes de abrir o projeto, para não procurar telas que ainda não existem.

### Pronto e funcionando

| Camada | Entregue |
| --- | --- |
| Banco de dados | 25 tabelas, enums, índices, integridade referencial, `establishment_id` em tudo (pronto para multiempresa) |
| Segurança | Row Level Security em todas as tabelas, helpers de sessão, guardas por trigger, auditoria automática |
| Agenda (regras) | Trava de conflito no banco (`EXCLUDE USING gist`), cálculo de duração pelo serviço, snapshots de preço |
| Portal (backend) | RPCs de disponibilidade, cadastro da cliente e reserva online com controle de concorrência |
| Autenticação | Supabase Auth, login, redirecionamento por perfil, rotas protegidas, tela de "sem acesso" |
| Layout | Sidebar por perfil, cabeçalho, navegação mobile-first, identidade visual própria (nude/rosé) |
| Dashboard da proprietária | Faturamento, despesas, lucro, ticket médio, atendimentos, gráficos e estoque baixo — tudo com dado real |
| Dashboard da manicure | Agenda do dia, próximos atendimentos, faturamento individual, meta mensal, atualização de status |
| Clientes (CRM) | Listagem com busca, histórico, total gasto, cadastro e edição, consentimento LGPD |
| Comissionamento | Regras por profissional/serviço, custo de insumo, taxa de cartão rateada, fechamento por período |
| Comanda | `close_ticket`: venda, itens, múltiplos pagamentos e comissões numa transação só |
| Ficha técnica | Anamnese da cliente: química, coloração, unhas e alergias com alerta |
| Métricas | Taxa de ocupação, taxa de no-show, horários de pico, clientes inativas |
| Temas | Três aparências pelo mesmo código, trocando só tokens CSS |
| Testes | 73 asserções de regra de negócio e isolamento de dados rodando em Postgres real |

### Ainda não implementado

Agenda visual (calendário), Serviços, Equipe, Produtos, Estoque, Financeiro,
Relatórios, Automações de WhatsApp e Configurações. As rotas existem e mostram o
escopo acordado de cada módulo — **sem botão decorativo e sem número inventado**.
O banco e as permissões já suportam todos eles.

O roteiro para continuar, com prompts prontos, está em
[`docs/ROADMAP-PROMPTS.md`](docs/ROADMAP-PROMPTS.md).

---

## Como subir o projeto

### 1. Criar o repositório

**Caminho mais simples (Windows):** dê dois cliques em `subir-no-github.bat`,
que está na raiz do projeto. Ele confere se o Git está instalado, prepara tudo
e envia. Você só precisa colar o endereço de um repositório vazio criado no
GitHub. Nas próximas vezes, rode o mesmo arquivo: ele reenvia só o que mudou.

**Pelo terminal:**

```bash
git init
git add .
git commit -m "feat: fundação da plataforma de gestão do estúdio"
git branch -M main
git remote add origin git@github.com:SEU-USUARIO/studio-nails.git
git push -u origin main
```

### 2. Criar o projeto no Supabase

1. Acesse [supabase.com](https://supabase.com) → **New project**.
2. Escolha a região **South America (São Paulo)** — menor latência no Brasil.
3. Guarde a senha do banco de dados.

### 3. Aplicar as migrations

**Opção A — painel do Supabase (mais simples):**

No **SQL Editor**, cole e execute os arquivos **nesta ordem**:

1. `supabase/migrations/20261123090000_schema.sql`
2. `supabase/migrations/20261123090100_functions.sql`
3. `supabase/migrations/20261123090200_rls.sql`
4. `supabase/migrations/20261123090300_seed.sql`
5. `supabase/migrations/20261215100000_comissoes_ficha_metricas.sql`

> Não execute os arquivos de `supabase/tests/` no Supabase — o shim recria
> objetos que já existem lá.

**Opção B — Supabase CLI:**

```bash
npm install -g supabase
supabase link --project-ref SEU_PROJECT_REF
supabase db push
```

### 4. Criar o primeiro acesso

1. No painel: **Authentication → Users → Add user**. Crie o e-mail da
   proprietária e marque *Auto Confirm User*.
2. No **SQL Editor**, vincule o usuário ao perfil de proprietária:

```sql
select public.bootstrap_profile(
  'dona@seudominio.com',   -- e-mail criado no passo 1
  'Nome da Proprietária',
  'studio-demo',           -- slug do estabelecimento (seed)
  'owner'
);
```

Para cadastrar uma manicure antes do módulo Equipe existir, repita o processo
trocando o último parâmetro por `'manicurist'`.

### 5. Configurar o frontend

```bash
cp .env.example .env
```

Preencha com os valores de **Project Settings → API**:

```
VITE_SUPABASE_URL=https://xxxxxxxx.supabase.co
VITE_SUPABASE_ANON_KEY=eyJhbGciOi...
```

> Use somente a chave **anon/publishable**. A `service_role` dá acesso total ao
> banco e **nunca** entra no frontend nem no repositório.

### 6. Rodar

```bash
npm install
npm run dev     # http://localhost:5173
```

### Modo demonstração (sem Supabase)

Para mostrar o sistema sem ter um projeto do Supabase configurado:

```bash
npm install
npm run demo     # http://localhost:5173
```

O modo demonstração troca o cliente do Supabase por um mock (um substituto com
dados inventados) e abre as telas cheias. Escolha o perfil pela URL:

| URL | O que mostra |
| --- | --- |
| `/login?role=login` | Tela de login |
| `/app/dashboard?role=owner` | Painel da proprietária |
| `/app/clientes?role=owner` | Clientes com histórico e valor gasto |
| `/app/meu-dia?role=manicurist` | Painel da manicure |
| `/app/clientes?role=manicurist` | Clientes, com o acesso restrito da manicure |

Acrescente `&theme=neo` (escuro, aspecto de tecnologia) ou `&theme=neo-light`
(claro, mesma geometria) a qualquer URL acima para ver as outras aparências.

Os dados ficam em `demo/fixtures.ts`, são claramente fictícios e **não** são
importados pelo app real — nada disso chega ao banco. Use só para demonstrar.

---

### 7. Publicar na Vercel

Importe o repositório na Vercel, cadastre as duas variáveis `VITE_*` em
*Environment Variables* e faça o deploy. O `vercel.json` já trata as rotas da SPA.

---

## Scripts

| Comando | O que faz |
| --- | --- |
| `npm run dev` | Servidor de desenvolvimento |
| `npm run demo` | Abre as telas com dados fictícios, sem precisar de Supabase |
| `npm run build` | Checagem de tipos + build de produção |
| `npm run typecheck` | Só a checagem de tipos |
| `npm run db:push` | Aplica as migrations via Supabase CLI |
| `npm run db:types` | Regenera `src/lib/database.types.ts` a partir do banco |
| `./scripts/test-db.sh` | Sobe um Postgres temporário e roda os 73 testes de regra e RLS |

Depois de qualquer mudança no banco, rode `npm run db:types` para manter os
tipos do TypeScript alinhados com o schema.

---

## Como a segurança funciona aqui

A privacidade não depende de esconder menu nem de filtro no frontend. Ela é
aplicada no banco:

- **Row Level Security em todas as tabelas.** Sem policy, nada passa.
- **A manicure** lê apenas os próprios atendimentos, as clientes vinculadas a
  eles e as próprias linhas de faturamento. Vendas, despesas, custos, margens e
  auditoria do estabelecimento não são acessíveis para ela — nem manipulando a
  requisição.
- **A cliente do portal** lê apenas o próprio cadastro e as próprias reservas.
  O catálogo e a disponibilidade vêm de funções que devolvem **só** informação
  de horário: nome, telefone e serviço de outras clientes nunca saem do banco.
- **Triggers** limitam o que cada perfil pode alterar. A manicure muda status e
  observação; horário, valor, cliente e profissional só pela proprietária.
- **Auditoria automática** em agendamentos, vendas, despesas, estoque, serviços,
  produtos, perfis e metas: quem fez, quando, o quê, e os valores antes/depois.

Rode `./scripts/test-db.sh` para ver essas garantias sendo verificadas uma a uma.

---

## Estrutura

```
src/
  components/
    layout/          Sidebar, Header, AdminLayout, navegação por perfil
    ui/              Primitivas (Button, Input, Card, Dialog, Table, StatCard...)
  features/
    auth/            Login e tela de acesso negado
    customers/       CRM: listagem, busca, cadastro e edição
    dashboard/       Painéis da proprietária e da manicure + queries
    placeholder/     Tela de módulo não implementado
  lib/               Cliente Supabase, tipos do banco, formatação, períodos
  themes/            Temas trocáveis por tokens CSS (neo, neo-light)
  providers/         AuthProvider (sessão + perfil), QueryProvider
  routes/            Rotas, redirecionamento por perfil, 404
supabase/
  migrations/        Schema, funções/RPCs, RLS e seed de configuração
  tests/             Shim do Supabase e suíte de testes de regra/RLS
docs/                Arquitetura, modelo de dados e roadmap com prompts
scripts/             Runner dos testes de banco
```

---

## Decisões que valem conhecer

- **Conflito de horário é impedido pelo banco**, não pela tela. Uma
  `EXCLUDE USING gist` garante que duas reservas simultâneas no mesmo horário
  para a mesma profissional nunca coexistam — a segunda recebe erro e a cliente
  vê "este horário acabou de ficar indisponível".
- **Valores históricos são congelados.** Mudar o preço de um serviço hoje não
  altera o que foi cobrado no mês passado: cada atendimento guarda o preço e a
  duração vigentes no momento.
- **Agendamento futuro não é receita.** O faturamento considera apenas vendas
  com status `paid`; o faturamento individual, apenas serviços concluídos e
  atribuídos à profissional.
- **O portal não lê tabelas.** Toda consulta pública passa por funções
  `SECURITY DEFINER` que devolvem exclusivamente disponibilidade.
- **`establishment_id` desde o início**, para virar SaaS multiempresa sem
  remodelar o banco — sem custo de complexidade agora.
