create table products (
  id uuid primary key default gen_random_uuid(),
  organization_id uuid not null references organizations(id) on delete restrict,
  location_id uuid not null references locations(id) on delete restrict,
  category_id uuid references categories(id) on delete restrict,
  name text not null check (char_length(trim(name)) > 0),
  price numeric(12,2) not null check (price > 0),
  stock_controlled boolean not null default false,
  active boolean not null default true,
  created_at timestamptz not null default now()
);
create index products_organization_id_idx on products(organization_id);
create index products_location_id_idx on products(location_id);
create index products_category_id_idx on products(category_id);

alter table products enable row level security;

create policy products_select_members on products
  for select using (is_org_member(organization_id, location_id));

create policy products_insert_owner on products
  for insert with check (is_org_owner(organization_id, location_id));

create policy products_update_owner on products
  for update using (is_org_owner(organization_id, location_id)) with check (is_org_owner(organization_id, location_id));
