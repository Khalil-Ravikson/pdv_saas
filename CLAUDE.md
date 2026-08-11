# CLAUDE.md — PDV SaaS para Restaurantes

Este arquivo é a memória permanente e o contrato técnico do projeto. Leia-o **antes** de propor ou aplicar qualquer alteração. Qualquer mudança de regra aqui deve ser feita conscientemente, nunca como efeito colateral de uma tarefa não relacionada.

---

## 1. Identidade do projeto

- **Nome provisório:** PDV SaaS (pacote Flutter atual: `pdv_saas`).
- **Objetivo:** Sistema de PDV mobile para restaurantes, evoluindo para uma plataforma SaaS multi-tenant de gestão (vendas, caixa, estoque, funcionários, relatórios, mesas/comandas, compras, manutenção, múltiplas unidades).
- **Público-alvo:** Donos e funcionários de restaurantes, lanchonetes, bares e cafeterias — incluindo usuários com baixa familiaridade tecnológica. A interface deve ser utilizável por qualquer faixa etária.
- **Tipo de sistema:** Aplicativo mobile (Flutter) + backend Supabase (Postgres, Auth, Storage, Edge Functions), multi-tenant, com evolução planejada para cobrança SaaS.
- **Stack tecnológica:**
  - Flutter / Dart (mobile-first, responsivo para tablets)
  - Supabase Auth, Postgres, Row Level Security, Storage, Edge Functions
  - Riverpod para gerenciamento de estado
  - Material 3 para UI
  - Figma para prototipação
  - Git para versionamento
  - Claude Code como assistente de desenvolvimento

**Estado atual do repositório:** projeto Flutter recém-criado (`flutter create`), sem código de domínio implementado. Este CLAUDE.md define arquitetura e regras **antes** da primeira feature ser codificada.

---

## 2. Princípios de desenvolvimento

1. Priorizar simplicidade operacional para o usuário final — cada tela deve favorecer poucos passos e clareza sobre sofisticação visual.
2. Manter a arquitetura modular por feature (ver Seção 3); não misturar módulos.
3. Nunca misturar regra de negócio com UI. Widgets não decidem preço, permissão, total de venda ou disponibilidade de estoque.
4. Nunca acessar Supabase diretamente a partir de widgets ou de `application/`. Todo acesso passa por `data/repositories`, implementando uma interface definida em `domain/repositories`.
5. Nunca ignorar tratamento de erros. Toda chamada assíncrona a Supabase deve tratar falha de rede, erro de permissão (RLS) e erro de validação, propagando exceções de domínio (Seção 5).
6. Não implementar funcionalidades fora do escopo do MVP (Seção "Escopo do MVP" abaixo) sem aprovação explícita do usuário.
7. Não alterar regras de negócio (cálculo de total, regras de caixa, regras de estoque, RBAC) silenciosamente — qualquer mudança deve ser sinalizada e confirmada.
8. Preferir código testável: lógica de negócio em `domain/` e `application/`, sem dependência de `BuildContext` ou do SDK do Supabase.
9. Segurança multi-tenant é inegociável: toda entidade operacional carrega `organization_id` (e `location_id` quando aplicável), e a filtragem correta deve existir tanto no RLS quanto nas queries.
10. Migrations são a única forma de alterar o schema. Nunca alterar tabelas manualmente pelo painel do Supabase em ambientes compartilhados.

---

## 3. Estrutura de pastas

```text
lib/
  core/
    config/        # Configuração de ambiente, chaves públicas do Supabase, flavors
    constants/      # Constantes globais (não regras de negócio)
    errors/         # Exceções e failures compartilhadas (AppException, Failure)
    extensions/      # Extensions utilitárias (BuildContext, String, DateTime)
    permissions/     # Permission, Role, PermissionChecker, UserAccess (RBAC client-side)
    routing/         # go_router (ou similar) e guards de navegação
    theme/           # ThemeData Material 3, design tokens
    utils/           # Helpers puros (formatação de moeda, datas)
    widgets/         # Widgets compartilhados (botões grandes, estados de loading/erro/vazio)

  features/
    auth/            # Login, logout, recuperação de senha, sessão
    organization/    # Cadastro de organização, membros, convites
    dashboard/       # Dashboard do proprietário
    sales/           # Carrinho, venda, itens, pagamentos, histórico
    cash_register/   # Abertura/fechamento de caixa, movimentações
    products/        # Categorias, produtos, preços
    inventory/       # Estoque, movimentações, ajustes
    employees/       # Cadastro e gestão de funcionários, papéis
    reports/         # Relatórios
    settings/        # Configurações da organização/unidade

  main.dart
```

Cada feature segue a separação em camadas descrita na Seção 5. Nem toda feature precisa de todas as subpastas desde o início — crie apenas o que a feature realmente usa (evitar pastas vazias "para o futuro").

---

## 4. Convenções de código

- **Arquivos:** `snake_case.dart`. Um widget/classe pública principal por arquivo sempre que razoável.
- **Classes/Enums/Tipos:** `UpperCamelCase`. Sufixos consistentes: `...Repository` (interface e impl), `...Notifier` (Riverpod), `...UseCase` (opcional, ver Seção 5), `...Dto` (mapeamento de dados), `...Entity` só quando necessário para desambiguar de DTO.
- **Métodos e variáveis:** `lowerCamelCase`. Booleans com prefixo `is`/`has`/`can` (`isActive`, `canApplyDiscount`).
- **Tabelas do banco:** `snake_case`, plural (`sales`, `sale_items`, `cash_registers`). Colunas `snake_case`.
- **Enums do banco:** `snake_case` para os valores (`draft`, `completed`, `cancelled`); no Dart, mapear para `enum` fortemente tipado com um método de conversão explícito (não usar `.name` cru para persistir/ler sem um mapeamento controlado).
- **Formatação:** `dart format` obrigatório antes de qualquer commit. `dart analyze` deve rodar sem erros (ver `analysis_options.yaml`; usar lints recomendados + regras adicionais de null-safety estrita).
- **Null safety:** sem `!` não justificado; preferir `late` apenas quando a inicialização é garantida e documentável; evitar `dynamic`.
- **Exceções:** lançar exceções de domínio tipadas (`DomainException` subclasses) na camada `domain`/`application`; a camada `data` traduz erros do Supabase (`PostgrestException`, `AuthException`) para essas exceções. `presentation` nunca captura exceções cruas do Supabase.
- **Imports:** ordenar `dart:` → `package:flutter` → `package:` externos → imports relativos do projeto. Usar imports relativos dentro da mesma feature, absolutos (`package:pdv_saas/...`) entre features/core.
- **Repositories:** interface em `domain/repositories`, implementação em `data/repositories`, nomeada `<Nome>RepositoryImpl` ou `Supabase<Nome>Repository`. Métodos retornam `Future<Result<T, Failure>>` ou lançam exceções de domínio — escolher uma estratégia e manter consistente em todo o projeto (recomendação: exceções tipadas + tratamento centralizado na camada `application`).
- **Use cases:** uma classe por operação de negócio relevante (ex.: `CompleteSaleUseCase`), com método único `call(...)`. Não criar use case para operações CRUD triviais sem regra — nesses casos o repository já basta.
- **Providers (Riverpod):** um arquivo por notifier/provider relevante dentro de `application/providers` ou `application/notifiers`. Nome descritivo do estado que expõem (`cashRegisterNotifierProvider`, não `provider1`).

---

## 5. Regras de arquitetura

**Fluxo de dependências (de fora para dentro):**

```
presentation → application → domain
                    ↓
                  data → domain (implementa interfaces)
```

- `domain` não importa `data`, `application` nem `presentation`, nem Flutter, nem o SDK do Supabase. É Dart puro.
- `data` implementa interfaces definidas em `domain/repositories` e depende do SDK do Supabase.
- `application` orquestra `domain` (entidades, use cases) e expõe estado para `presentation` via Riverpod. Não deve conter SQL, nem strings de nomes de tabelas/colunas.
- `presentation` só conhece `application` (providers/notifiers) e `domain` (entidades para exibição). Nunca importa `data` diretamente.
- **Regra de importação estrita:** se um arquivo em `presentation/` importar algo de `data/`, é uma violação de arquitetura — pare e sinalize.
- **DTOs vs Entidades:** DTOs (em `data/dto`) espelham o formato do banco/JSON e fazem `fromJson`/`toJson`. Entidades (em `domain/entities`) representam o conceito de negócio e não têm conhecimento de serialização. A conversão DTO→Entidade acontece no repository.
- **Chamadas assíncronas:** sempre `Future`/`async`/`await`; erros tratados com `try/catch` na camada `data` (tradução de erro) e propagados como exceções de domínio; `application` decide como isso vira estado de UI (`AsyncValue` do Riverpod é o padrão recomendado: `loading` / `data` / `error`).
- **Estado:** cada domínio de estado (autenticação, organização atual, permissões, caixa aberto, carrinho de venda, sincronização, loading, erro) tem seu próprio provider — não um estado global único. Não criar providers "genéricos" para múltiplas responsabilidades.

---

## 6. Regras de banco

- **Multi-tenancy:** toda tabela operacional tem `organization_id uuid not null references organizations(id)`. Quando o dado pode variar por unidade (produtos, estoque, caixas, vendas, funcionários, configurações), também tem `location_id uuid not null references locations(id)`.
- **Isolamento:** nenhuma query do app filtra manualmente por `organization_id` como única defesa — RLS é a barreira real; o filtro no client é apenas otimização/UX.
- **Soft delete:** entidades com histórico relevante (produtos, funcionários) usam desativação lógica (`active boolean` / `status`), nunca `DELETE` físico quando há vendas ou movimentações associadas. Categorias e outras entidades auxiliares podem seguir o mesmo padrão por consistência.
- **Migrations:** versionadas em `supabase/migrations/`, uma migration por mudança lógica de schema (não agrupar mudanças não relacionadas). Nome com timestamp + descrição (`20260101120000_create_sales_tables.sql`). Nunca editar uma migration já aplicada em ambiente compartilhado — criar uma nova.
- **Índices:** obrigatórios em toda FK usada em filtro (`organization_id`, `location_id`, `product_id`, `sale_id`, `cash_register_id`), em colunas de data usadas em relatórios (`created_at`), e em `status` quando usado para filtrar volumes grandes.
- **Foreign keys:** sempre explícitas, com `ON DELETE RESTRICT` como padrão para dados financeiros/históricos (vendas, pagamentos, movimentações); `ON DELETE CASCADE` só para dados estritamente dependentes e não históricos (ex.: itens de um carrinho em rascunho, se aplicável). Avaliar caso a caso e documentar na migration.
- **Auditoria:** ver estrutura `audit_logs` (Seção 9). Toda operação sensível listada ali deve gravar um registro.
- **Valores monetários:** `numeric(12,2)` no Postgres (nunca `float`/`double`). No Dart, `lib/core/utils/money.dart` define `Money` (decisão tomada na Fase 4/`products`, primeira feature com preço): guarda o valor em centavos (`int`), nunca `double`; conversão para exibição via `NumberFormat.currency` do pacote `intl` (locale `pt_BR`, símbolo `R$`); escrita no banco via `toPostgresNumeric()`, que monta a string decimal a partir dos centavos sem depender de formatação de `double`.
- **Fuso horário:** todas as colunas de timestamp usam `timestamptz`, armazenadas em UTC. Conversão para o fuso da organização (`organizations.timezone`) acontece na camada de apresentação/relatórios, nunca no armazenamento.
- **RLS:** habilitada em toda tabela que contenha dado de organização. Nenhuma tabela multi-tenant fica com RLS desabilitada, nem mesmo temporariamente durante desenvolvimento.
- **Policies:** baseadas na relação do usuário autenticado (`auth.uid()`) com `organization_members` (organização, unidade, papel, status ativo). Nunca policies `USING (true)` em tabelas com dado de organização.
- **Funções do banco:** funções auxiliares (`SECURITY DEFINER` quando necessário) usadas para lógica que precisa rodar com privilégio elevado de forma controlada (ex.: checar permissão dentro de uma policy). Documentar cada função com propósito e quem pode chamá-la.
- **Edge Functions:** usadas para operações privilegiadas que não podem depender só de RLS (ex.: fechamento de caixa com recálculo server-side, operações que exigem `service_role`). O app Flutter nunca guarda `service_role`.

---

## 7. Regras de segurança

- **Validar organização:** toda operação de escrita/leitura sensível verifica que o usuário autenticado pertence à `organization_id` do recurso, via RLS (fonte da verdade) e, defensivamente, também na camada `application`.
- **Validar unidade:** quando a entidade tem `location_id`, a policy também restringe por unidade conforme o vínculo em `organization_members.location_id` (ou tabela de vínculo many-to-many, se essa flexibilidade for aprovada — ver decisões pendentes).
- **Verificar permissões:** via `PermissionChecker.can(Permission.x)` na UI (Seção 8) e via policy/Edge Function no backend. As duas camadas são obrigatórias — nenhuma delas sozinha é suficiente.
- **O que pode ser feito no cliente:** validações de UX (formato de campo, feedback imediato), ocultar ações que o usuário não pode ver, cálculo local para exibição (ex.: subtotal do carrinho antes de confirmar).
- **O que deve ser feito no servidor:** cálculo final e autoritativo de totais, verificação de saldo de caixa, verificação de estoque, aplicação de descontos além do permitido, qualquer operação irreversível (fechamento de caixa, cancelamento de venda).
- **Proteção de operações críticas:** idempotência via identificador (`client_operation_id` ou UUID gerado no client) para evitar duplicidade em reenvios/retentativas.
- **Teste de isolamento entre organizações:** para cada tabela multi-tenant, existe teste que confirma que um usuário da organização A não lê/escreve dados da organização B (ver Seção 15, "Testes de segurança").
- **Proibição de service role no app:** a `service_role key` do Supabase nunca é incluída no bundle do Flutter, nunca em `.env` versionado, nunca em client code. Uso exclusivo em Edge Functions/backend.
- **Sem segredos no código:** chaves e URLs sensíveis vêm de configuração de ambiente (`--dart-define`, arquivo `.env` não versionado), nunca hardcoded.

---

## 8. RBAC

**Papéis do MVP:**

```text
owner
employee
```

**Papéis futuros previstos (não implementar agora, mas não bloquear):**

```text
manager
cashier
stock_operator
maintenance_operator
kitchen_operator
```

**Permissões (catálogo inicial):**

```text
sales.create, sales.read, sales.cancel, sales.apply_discount
cash.open, cash.read, cash.close, cash.withdraw, cash.supply
categories.create, categories.read, categories.update, categories.delete
products.create, products.read, products.update, products.delete
ingredients.create, ingredients.read, ingredients.update, ingredients.delete
preparations.create, preparations.read, preparations.update, preparations.delete
stock.purchase, stock.produce, stock.adjust
employees.read, employees.create, employees.update, employees.disable
reports.read
settings.read, settings.update
```

**Matriz inicial (MVP):**

| Permissão | Owner | Employee |
|---|---|---|
| sales.create | Sim | Sim |
| sales.read | Sim | Configurável (padrão: apenas próprias vendas) |
| sales.cancel | Sim, qualquer venda da organização | Sim, mas apenas a venda que o próprio funcionário registrou (`created_by = auth.uid()`) — **Decisão confirmada (Fase 7)** |
| sales.apply_discount | Sim, sem limite | Sim, até o limite `max_discount_amount` configurável pelo owner (`organization_settings`, valor em R$ por venda) — **Decisão confirmada (Fase 7)** |
| cash.open | Sim | Sim |
| cash.read | Sim | Sim (próprio caixa) |
| cash.close | Sim, qualquer caixa da organização | Sim, mas apenas o caixa que o próprio funcionário abriu (`opened_by = auth.uid()`) |
| cash.withdraw | Sim | Não por padrão |
| cash.supply | Sim | Não por padrão |
| categories.create/update/delete | Sim | Não |
| categories.read | Sim | Sim |
| products.create/update/delete | Sim | Não |
| products.read | Sim | Sim |
| ingredients.create/update/delete | Sim | Não |
| ingredients.read | Sim | Sim |
| preparations.create/update/delete | Sim | Não |
| preparations.read | Sim | Sim |
| stock.purchase (entrada de ingrediente) | Sim | Sim |
| stock.produce (lote de preparação) | Sim | Sim (operação rotineira de cozinha) |
| stock.adjust (ajuste/perda) | Sim | Não |
| employees.* | Sim | Não |
| reports.read | Sim | Não por padrão |
| settings.* | Sim | Não |

Este é o padrão inicial; a granularidade fina ("configurável") depende de decisões pendentes na Seção "Dúvidas e decisões pendentes" e não deve ser implementada com um valor fixo sem confirmação.

**Como adicionar um novo papel:** adicionar ao enum `Role`, definir seu conjunto de permissões padrão em uma única fonte (`RolePermissions` ou tabela `role_permissions` se a matriz for editável pelo dono), atualizar policies do banco que dependem de papel, e atualizar esta seção do CLAUDE.md.

**Como adicionar uma nova permissão:** adicionar ao enum `Permission`, decidir a quais papéis ela se aplica por padrão, atualizar `PermissionChecker`, atualizar policies relevantes, documentar aqui.

**Como a UI consulta permissões:**

```dart
if (permissionChecker.can(Permission.productsUpdate)) {
  // mostrar ação
}
```

Nunca:

```dart
if (user.role == 'owner') { ... }
```

**Como o backend reforça permissões:** policies de RLS derivam o papel/permissão do usuário a partir de `organization_members` (via função auxiliar `SECURITY DEFINER`, ex. `has_permission(permission text)`), e Edge Functions replicam a mesma checagem antes de executar operações privilegiadas. A UI ocultar um botão nunca é tratado como controle de acesso — é apenas conveniência.

---

## 9. Regras do domínio

**Vendas (`sales` / `sale_items` / `payments`):**
- Estados: `draft`, `completed`, `cancelled`, `pending_sync`.
- Venda concluída não é apagada fisicamente.
- Cancelamento é registrado (quem, quando, motivo) e nunca é uma edição silenciosa do registro original.
- Cancelamento de venda com baixa de estoque gera estorno (movimento de entrada) automaticamente.
- Nome e preço do produto são gravados como snapshot em `sale_items` (`product_name_snapshot`, `unit_price`) — alterações posteriores de cadastro não afetam vendas passadas.
- Total é recalculado e validado no servidor (RPC `SECURITY DEFINER`, mesmo padrão de `close_cash_register`/`produce_preparation_batch`); o client nunca é a fonte de verdade do total final.
- `client_operation_id` (ou UUID gerado no client) evita vendas duplicadas em reenvio/retry.
- Uma venda pode ter múltiplas formas de pagamento (`payments`); soma dos pagamentos deve bater com o total.
- **Formas de pagamento no MVP — Decisão confirmada (Fase 7):** `cash` (dinheiro), `card` (débito/crédito, registrado manualmente, sem integração de maquininha) e `pix` (registrado manualmente, sem integração automática). Pagamento em dinheiro gera `cash_movement` do tipo `sale` no caixa aberto da unidade; `card`/`pix` não movimentam caixa físico.
- **Desconto e cancelamento por funcionário — Decisão confirmada (Fase 7), substitui a assunção provisória da Seção 17:**
  - `sales.apply_discount`: owner sem limite; funcionário limitado a `organization_settings.max_discount_amount` (valor em R$, configurável pelo owner, padrão inicial `0`/sem desconto até o owner configurar). Validado no servidor pela RPC de venda — a UI só evita exibir o campo além do limite.
  - `sales.cancel`: owner cancela qualquer venda da organização; funcionário cancela apenas a venda que ele mesmo criou (`created_by = auth.uid()`), mesmo padrão de `cash.close`.
- **Baixa de estoque na venda:** ao completar uma venda com produtos `stock_controlled`, a RPC percorre `product_compositions` de cada item e grava `ingredient_movements` (tipo `consumption`) ou `preparation_movements` (tipo `sale`) conforme a linha referencie ingrediente ou preparação — mesma transação do cálculo de total. **Estoque negativo não é bloqueado no MVP** (consistente com a Seção 9/Estoque, Fase 6): a venda não falha por falta de estoque, fica como validação de UX a reforçar depois. Cancelamento gera o estorno correspondente (movimento de entrada) nas mesmas tabelas.

**Produtos (`products` / `categories`):**
- Produto inativo não pode ser adicionado a novas vendas.
- Produto com histórico de venda não é apagado fisicamente — apenas desativado.
- Mudança de preço não retroage sobre vendas já registradas (snapshot em `sale_items`).
- Produto pode ou não controlar estoque (`stock_controlled`); se não controla, não gera `stock_movements`.
- Alteração de preço por funcionário exige a permissão correspondente (não existe hoje na matriz — ver pendências; até decisão, só `owner` altera preço).

**Caixa (`cash_registers` / `cash_movements`):**
- Uma unidade não deve ter mais de um caixa aberto simultaneamente. **Decisão confirmada (Fase 5): caixa é por unidade (`location_id`), não por funcionário** — qualquer membro ativo da unidade (owner ou employee) pode abrir quando não houver caixa aberto; a exclusividade é garantida por índice único parcial (`cash_registers`, `status = 'open'`, por `location_id`).
- Venda em dinheiro precisa estar vinculada a um caixa aberto.
- Fechamento calcula `expected_balance` a partir das movimentações; `actual_balance` é informado pelo operador; `difference` é armazenado, nunca escondido.
- Fechamento: owner fecha qualquer caixa aberto da própria organização; funcionário fecha apenas o caixa que ele mesmo abriu (`opened_by = auth.uid()`). A autoridade real está na função `close_cash_register` (SECURITY DEFINER); a UI replica a mesma checagem apenas por conveniência (CLAUDE.md seção 7).
- Sangria (`withdrawal`) e suprimento (`supply`) exigem motivo (`reason` obrigatório).
- Caixa fechado não é editado diretamente — qualquer ajuste posterior é uma nova movimentação (`adjustment`) auditada.

**Estoque (`ingredients` / `preparations` / `ingredient_movements` / `preparation_movements`):**

**Decisão confirmada (Fase 6):** o MVP modela estoque em três camadas — **ingredientes** (insumo cru comprado, ex.: arroz cru, fraldinha crua) → **preparações** (lote de cozinha, ex.: arroz cozido, vinagrete, carne assada) → **produtos vendáveis** (ex.: marmita, composta de porções de preparações e/ou ingredientes). Isso substitui a ideia original de "baixa de estoque" simples por produto (mais rico, reflete como o restaurante realmente opera) — "ficha técnica/ingredientes" sai da lista de itens fora do MVP (seção 14) por essa decisão.

- Toda alteração de quantidade passa por uma movimentação (`ingredient_movements`/`preparation_movements`: `purchase`/`production`, `consumption`, `adjustment`, `loss`, `initial_balance`, e `sale` reservado para quando a feature de Vendas existir) — nunca um `UPDATE` direto de quantidade. Não existe coluna de saldo redundante em `ingredients`/`preparations`; o estoque atual é sempre a soma das movimentações (views `ingredients_with_stock`/`preparations_with_stock`), mesmo padrão de `cash_registers` (Fase 5).
- Preparações só são feitas de ingredientes (`preparation_ingredients`), sem grafo recursivo (preparação-de-preparação fica para quando for realmente necessário).
- Produzir um lote de preparação (`produce_preparation_batch`, `SECURITY DEFINER`) é atômico e servidor-autoritativo: soma a quantidade produzida ao estoque da preparação e desconta, na mesma transação, o consumo de cada ingrediente da receita — nunca calculado/confiado no client (seção 7).
- Composição de um produto vendável (`product_compositions`) referencia um ingrediente OU uma preparação (nunca os dois) por item. A baixa de estoque na venda de um produto composto é conectada quando a feature de Vendas existir — o schema já está pronto, sem reescrita.
- Ajuste manual e perda exigem motivo (`reason` obrigatório).
- Histórico de movimentações nunca é apagado.
- Estoque negativo não é bloqueado no banco no MVP (fica como validação de UX, não constraint) — reavaliar quando Vendas gerar baixa automática.

**Auditoria (`audit_logs`):**
- Registrar no mínimo: cancelamento de venda, alteração de preço, alteração manual de estoque, fechamento de caixa, criação/desativação de funcionário, alteração de permissões, alterações críticas de configuração.
- Não armazenar dados sensíveis desnecessários (ex.: não duplicar senha, dados de pagamento sensíveis) no log.

---

## 10. UX

- Base visual: Material 3, com tema definido em `core/theme`.
- Botões grandes, alto contraste, texto legível — pensado para uso por qualquer faixa etária e em ambiente de restaurante (mãos ocupadas, pressa, telas pequenas).
- Todo fluxo assíncrono tem estado de loading visível; toda lista tem estado vazio tratado (não apenas tela em branco); todo erro tem mensagem compreensível para o funcionário, não uma stack trace ou código técnico.
- Operações destrutivas (cancelar venda, sangria, desativar funcionário, fechar caixa com diferença) exigem confirmação explícita.
- Responsivo para celular e tablet; navegação principal do funcionário: `Vender / Pedidos / Caixa / Produtos / Mais` (ajustar "Pedidos" conforme escopo do MVP — mesas/comandas são pós-MVP).
- Interface do dono (área gerencial/dashboard) é distinta da interface operacional do funcionário — não é apenas a mesma tela com mais botões visíveis.

---

## 11. Processo de desenvolvimento

- **Iniciar o projeto:** `cd pdv_saas && flutter pub get`.
- **Executar localmente:** `flutter run --dart-define-from-file=config/env.local.json` (decidido na Fase 2/`auth`). `config/env.local.json` é gitignored e contém `SUPABASE_URL`/`SUPABASE_ANON_KEY`; o formato está documentado em `config/env.example.json` (versionado, com valores placeholder) e lido por `lib/core/config/app_config.dart`.
- **Migrations:** aplicadas via Supabase CLI, instalado como devDependency Node (`package.json` na raiz do app Flutter) e executado via `npx supabase ...` (decidido na Fase 2/`auth`) — evita instalação global. `npx supabase init` já foi rodado (`supabase/config.toml`); novas mudanças de schema usam `npx supabase migration new <nome>`.
- **Testes:** `flutter test` para unitários/widget; testes de integração/RLS rodam contra um projeto Supabase de teste (nunca contra produção).
- **Lint:** `flutter analyze` deve passar sem erros antes de qualquer commit relevante.
- **Criar uma feature:** seguir a estrutura da Seção 3/5 (data/domain/application/presentation), começando pelas entidades e interfaces de repository em `domain`, depois `data`, depois `application`, depois `presentation`.
- **Revisão de código:** toda mudança de schema, RLS ou regra de negócio deve ser explicitamente sinalizada no resumo da tarefa, mesmo que pequena.
- **Decisões arquiteturais:** mudanças que alterem algo definido neste CLAUDE.md devem ser discutidas com o usuário e, uma vez aprovadas, o próprio CLAUDE.md deve ser atualizado na mesma tarefa.

---

## 12. Definition of Done

Uma tarefa só é considerada concluída quando:

- [ ] Código formatado (`dart format`).
- [ ] `flutter analyze` sem erros.
- [ ] Testes relevantes criados (unitário e/ou integração conforme o caso).
- [ ] Regras de autorização verificadas (permissão na UI **e** RLS/Edge Function no backend).
- [ ] RLS considerada explicitamente para qualquer tabela nova ou alterada.
- [ ] Estados de loading, vazio e erro implementados na UI afetada.
- [ ] Interface validada em tela pequena (mobile).
- [ ] Nenhum segredo (chave, senha, token) no código.
- [ ] Migration criada quando houve mudança de schema.
- [ ] Este CLAUDE.md atualizado se alguma regra/arquitetura documentada aqui mudou.
- [ ] Critérios de aceite da tarefa/fase atendidos.

---

## 13. Regras para uso do Claude Code

1. Leia este `CLAUDE.md` antes de modificar qualquer arquivo do projeto.
2. Analise o código existente antes de propor alterações — não presuma estrutura que ainda não existe.
3. Não reescreva arquivos inteiros quando uma edição pontual resolve.
4. Não crie abstrações prematuras (interfaces, camadas extras, generalizações) para casos hipotéticos.
5. Não adicione dependências ao `pubspec.yaml` sem justificar a escolha e o custo.
6. Não altere o schema do banco sem criar a migration correspondente.
7. Não desabilite RLS para "facilitar" desenvolvimento ou debug, nem mesmo temporariamente.
8. Não inclua chaves secretas, tokens ou credenciais no código-fonte.
9. Não implemente funcionalidades fora do escopo combinado (MVP ou fase atual) sem aprovação.
10. Faça mudanças pequenas e verificáveis; prefira múltiplos commits/etapas claras a uma mudança monolítica.
11. Execute testes e análise estática após alterações relevantes.
12. Informe quais arquivos foram alterados ao final de cada tarefa.
13. Informe riscos e decisões técnicas tomadas durante a implementação, mesmo que pequenas.
14. Pare e peça confirmação quando uma decisão de negócio estiver indefinida (ver lista de decisões pendentes, mantida fora deste arquivo enquanto ainda em aberto).
15. Nunca trate "esconder um botão na UI" como equivalente a autorização real.
16. Sempre considere o isolamento entre organizações (e entre unidades, quando aplicável) em qualquer query, policy ou Edge Function nova.

---

## 14. Escopo do MVP

**Dentro do MVP:**
1. Cadastro da empresa (organização).
2. Login e recuperação de senha.
3. Cadastro de produtos.
4. Cadastro de categorias.
5. Cadastro de funcionários.
6. Abertura de caixa.
7. Registro de vendas.
8. Registro de formas de pagamento.
9. Fechamento de caixa.
10. Histórico de vendas.
11. Baixa de estoque — modelo completo ingredientes → preparações → produtos (ficha técnica), não só "baixa por produto". **Decisão confirmada (Fase 6)**: expandido conscientemente a partir do escopo original porque reflete como o restaurante realmente opera (compra insumo cru, cozinha transforma em preparações em lote, produtos vendáveis são compostos de porções de preparações). Cadastro de ingredientes/preparações e registro de lotes de produção já implementados; a baixa automática por venda é conectada quando a feature de Vendas existir.
12. Permissões para dono e funcionário (papéis `owner`/`employee`).
13. Dashboard simples para o proprietário.

**Fora do MVP (planejado, não implementar sem aprovação explícita):**
Mesas, comandas, pedidos para cozinha, impressão, compras (nota fiscal de fornecedor), fornecedores, manutenção de equipamentos, escalas, comissões, relatórios avançados, múltiplas unidades operando simultaneamente, integrações de pagamento, NFC-e/fiscal, cobrança SaaS.

A arquitetura (multi-tenant, `location_id`, permissões granulares, feature flags) deve permitir essas evoluções sem reescrita, mesmo que não implementadas agora.

---

## 15. Estratégia de testes

**Unitários:** cálculo de subtotal/desconto/total, validação de soma de pagamentos, `PermissionChecker`, regras de estoque (não permitir negativo por padrão), regras de caixa (cálculo de saldo esperado), transições de estado de venda.

**Integração:** login, criação de organização, criação de produto, criação de venda completa, baixa de estoque associada, abertura/fechamento de caixa, cancelamento de venda com estorno, policies de RLS, Edge Functions.

**Interface (widget/e2e):** login, fluxo completo de venda, seleção de pagamento, erro de conexão, usuário sem permissão tentando ação restrita, tentativa de venda com caixa fechado, produto sem estoque.

**Segurança:** para cada tabela multi-tenant — dono acessa a própria organização; funcionário acessa a própria organização; usuário de outra organização não acessa; usuário desativado não opera; funcionário sem permissão é bloqueado; usuário não autenticado não acessa dado protegido.

---

## 16. Offline

**Recomendação para o MVP:** conexão obrigatória (Estratégia A), pela simplicidade e porque valida o produto principal mais rápido. A arquitetura já incorpora, desde o início, os elementos que tornam uma evolução futura para offline (Estratégia B) viável sem reescrita:

- UUIDs gerados no client para toda entidade que pode ser criada offline no futuro (vendas, itens, movimentações).
- `client_operation_id` para idempotência.
- Separação clara entre estado local (UI/carrinho em edição) e estado remoto (persistido no Supabase).
- Registro de autor e horário em toda operação (`created_by`, `created_at`).
- Campo de status (`draft`, `pending_sync`, `completed`) já modelado em `sales`, mesmo que `pending_sync` não seja usado ativamente no MVP.

Esta é uma **recomendação**, não uma decisão travada — ver Seção 17.

---

## 17. Decisões definidas, assunções e pendências

**Decisão definida:** Riverpod para estado; Material 3; multi-tenant desde o schema inicial; RLS obrigatória; migrations versionadas; valores monetários em `numeric`, nunca `float`/`double` no banco, com `Money` (centavos + `intl`) do lado Dart (`lib/core/utils/money.dart`, decidido na Fase 4/`products`); MVP com conexão obrigatória (offline fica para fase futura); caixa é por unidade, não por funcionário (Fase 5/`cash_register`); estoque negativo não é bloqueado no MVP (Fase 6/`inventory`); formas de pagamento no MVP são `cash`/`card`/`pix`, todas registradas manualmente sem integração de maquininha; funcionário pode aplicar desconto até um limite configurável (`organization_settings.max_discount_amount`) e cancelar apenas a própria venda (Fase 7/`sales`); `Money` (`lib/core/utils/money.dart`) ganhou `operator +`/`operator -` na Fase 7, necessários para somar itens do carrinho e pagamentos para exibição no client (nunca fonte de verdade do total, sempre recalculado no servidor); as tabelas `sales`, `sale_items` e `payments` não têm policy de INSERT/UPDATE/DELETE para `authenticated` — toda escrita passa pelas RPCs `SECURITY DEFINER` `complete_sale`/`cancel_sale`, mesmo padrão de proteção usado para totais/estoque nas Fases 5/6 (fechamento de caixa e produção de lote); `cash_movements.type` ganhou o valor `sale_reversal` (Fase 7) para o estorno automático em `cancel_sale` quando a venda cancelada tinha pagamento em dinheiro vinculado a caixa — tipo dedicado em vez de reaproveitar `adjustment`, para manter o histórico do caixa auditável e distinguir estornos automáticos de ajustes manuais.

**Assunções provisórias (podem mudar sem grande impacto arquitetural):**
- Um funcionário pertence a uma única organização/unidade no MVP (arquitetura permite N:N no futuro via `organization_members`).
- Apenas uma unidade (`location`) por organização é operada ativamente no MVP, embora o schema já suporte múltiplas.

**Decisões pendentes (não implementar até resposta):** ver documento de planejamento (etapas 5 e 8 da análise inicial) — cobre modelo de restaurante, convite de funcionários, PIN/senha para operações sensíveis, e modelo de cobrança SaaS futuro.

Ao encontrar qualquer uma dessas indefinições durante a implementação, **parar e perguntar** em vez de assumir um comportamento.
