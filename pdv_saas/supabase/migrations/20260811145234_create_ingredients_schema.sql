create table ingredients (
  id uuid primary key default gen_random_uuid(),
  organization_id uuid not null references organizations(id) on delete restrict,
  location_id uuid not null references locations(id) on delete restrict,
  name text not null check (char_length(trim(name)) > 0),
  unit_of_measure text not null check (unit_of_measure in ('g', 'ml', 'un')),
  active boolean not null default true,
  created_at timestamptz not null default now()
);
create index ingredients_organization_id_idx on ingredients(organization_id);
create index ingredients_location_id_idx on ingredients(location_id);
create unique index ingredients_org_location_name_active_uidx
  on ingredients (organization_id, location_id, lower(name)) where active;

alter table ingredients enable row level security;

create policy ingredients_select_members on ingredients
  for select using (is_org_member(organization_id, location_id));

create policy ingredients_insert_owner on ingredients
  for insert with check (is_org_owner(organization_id, location_id));

create policy ingredients_update_owner on ingredients
  for update using (is_org_owner(organization_id, location_id)) with check (is_org_owner(organization_id, location_id));

-- Não existe coluna de saldo aqui de propósito — o estoque atual é sempre
-- a soma das movimentações (mesmo padrão de cash_registers na Fase 5, que
-- também não guarda um "saldo atual" redundante). Ver a view
-- ingredients_with_stock na migration de movimentações.
