create table ingredient_movements (
  id uuid primary key default gen_random_uuid(),
  organization_id uuid not null references organizations(id) on delete restrict,
  location_id uuid not null references locations(id) on delete restrict,
  ingredient_id uuid not null references ingredients(id) on delete restrict,
  type text not null check (type in ('purchase', 'consumption', 'adjustment', 'loss', 'initial_balance')),
  quantity numeric(12,3) not null check (quantity <> 0),
  reason text,
  created_by uuid not null references auth.users(id) on delete restrict,
  created_at timestamptz not null default now(),
  constraint ingredient_movements_sign_chk check (
    (type in ('purchase', 'initial_balance') and quantity > 0)
    or (type in ('consumption', 'loss') and quantity < 0)
    or (type = 'adjustment')
  ),
  constraint ingredient_movements_reason_chk check (
    type not in ('adjustment', 'loss') or (reason is not null and char_length(trim(reason)) > 0)
  )
);
create index ingredient_movements_ingredient_id_idx on ingredient_movements(ingredient_id);
create index ingredient_movements_created_at_idx on ingredient_movements(created_at);

create table preparation_movements (
  id uuid primary key default gen_random_uuid(),
  organization_id uuid not null references organizations(id) on delete restrict,
  location_id uuid not null references locations(id) on delete restrict,
  preparation_id uuid not null references preparations(id) on delete restrict,
  type text not null check (type in ('production', 'sale', 'adjustment', 'loss', 'initial_balance')),
  quantity numeric(12,3) not null check (quantity <> 0),
  reason text,
  created_by uuid not null references auth.users(id) on delete restrict,
  created_at timestamptz not null default now(),
  constraint preparation_movements_sign_chk check (
    (type in ('production', 'initial_balance') and quantity > 0)
    or (type in ('sale', 'loss') and quantity < 0)
    or (type = 'adjustment')
  ),
  constraint preparation_movements_reason_chk check (
    type not in ('adjustment', 'loss') or (reason is not null and char_length(trim(reason)) > 0)
  )
);
create index preparation_movements_preparation_id_idx on preparation_movements(preparation_id);
create index preparation_movements_created_at_idx on preparation_movements(created_at);

alter table ingredient_movements enable row level security;
alter table preparation_movements enable row level security;

create policy ingredient_movements_select_members on ingredient_movements
  for select using (is_org_member(organization_id, location_id));

-- Só 'purchase' é inserível direto pelo client (entrada de estoque); 'consumption'
-- só vem da função produce_preparation_batch; 'adjustment'/'loss' owner-only
-- (seção 8: inventory.adjust); 'sale' fica sem policy até Vendas existir.
create policy ingredient_movements_insert_purchase_member on ingredient_movements
  for insert with check (
    type = 'purchase' and created_by = auth.uid() and is_org_member(organization_id, location_id)
  );
create policy ingredient_movements_insert_adjustment_owner on ingredient_movements
  for insert with check (
    type in ('adjustment', 'loss') and created_by = auth.uid() and is_org_owner(organization_id, location_id)
  );

create policy preparation_movements_select_members on preparation_movements
  for select using (is_org_member(organization_id, location_id));

-- 'production' só vem da função produce_preparation_batch; 'adjustment'/'loss'
-- owner-only; 'sale' fica sem policy até Vendas existir.
create policy preparation_movements_insert_adjustment_owner on preparation_movements
  for insert with check (
    type in ('adjustment', 'loss') and created_by = auth.uid() and is_org_owner(organization_id, location_id)
  );

-- Estoque atual = saldo das movimentações (nunca uma coluna redundante nas
-- tabelas de catálogo — mesmo padrão de cash_registers na Fase 5).
-- security_invoker garante que a RLS das tabelas base seja respeitada por
-- quem consulta a view, não pelo dono da view.
create view ingredients_with_stock
  with (security_invoker = true) as
  select
    i.*,
    coalesce(sum(m.quantity), 0)::numeric(12,3) as current_quantity
  from ingredients i
  left join ingredient_movements m on m.ingredient_id = i.id
  group by i.id;

create view preparations_with_stock
  with (security_invoker = true) as
  select
    p.*,
    coalesce(sum(m.quantity), 0)::numeric(12,3) as current_quantity
  from preparations p
  left join preparation_movements m on m.preparation_id = p.id
  group by p.id;
