-- Receita de uma preparação: sempre feita de ingredientes (sem grafo
-- recursivo — decisão da Fase 6, preparações não são compostas de outras
-- preparações).
create table preparation_ingredients (
  id uuid primary key default gen_random_uuid(),
  organization_id uuid not null references organizations(id) on delete restrict,
  preparation_id uuid not null references preparations(id) on delete restrict,
  ingredient_id uuid not null references ingredients(id) on delete restrict,
  quantity_per_unit numeric(12,3) not null check (quantity_per_unit > 0),
  unique (preparation_id, ingredient_id)
);
create index preparation_ingredients_preparation_id_idx on preparation_ingredients(preparation_id);

-- Composição de um produto vendável: ingrediente OU preparação (não os dois).
create table product_compositions (
  id uuid primary key default gen_random_uuid(),
  organization_id uuid not null references organizations(id) on delete restrict,
  product_id uuid not null references products(id) on delete restrict,
  ingredient_id uuid references ingredients(id) on delete restrict,
  preparation_id uuid references preparations(id) on delete restrict,
  quantity_per_unit numeric(12,3) not null check (quantity_per_unit > 0),
  constraint product_compositions_component_xor_chk check (
    (ingredient_id is not null and preparation_id is null)
    or (ingredient_id is null and preparation_id is not null)
  ),
  unique (product_id, ingredient_id, preparation_id)
);
create index product_compositions_product_id_idx on product_compositions(product_id);

alter table preparation_ingredients enable row level security;
alter table product_compositions enable row level security;

create policy preparation_ingredients_select_members on preparation_ingredients
  for select using (is_org_member(organization_id));

create policy preparation_ingredients_insert_owner on preparation_ingredients
  for insert with check (is_org_owner(organization_id));

create policy preparation_ingredients_delete_owner on preparation_ingredients
  for delete using (is_org_owner(organization_id));

create policy product_compositions_select_members on product_compositions
  for select using (is_org_member(organization_id));

create policy product_compositions_insert_owner on product_compositions
  for insert with check (is_org_owner(organization_id));

create policy product_compositions_delete_owner on product_compositions
  for delete using (is_org_owner(organization_id));

-- Receita é "recriar do zero" no client (deletar + inserir de novo ao
-- editar), não UPDATE linha a linha — por isso não há policy de update.
