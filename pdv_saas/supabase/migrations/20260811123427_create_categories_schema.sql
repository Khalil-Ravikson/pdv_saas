create table categories (
  id uuid primary key default gen_random_uuid(),
  organization_id uuid not null references organizations(id) on delete restrict,
  name text not null check (char_length(trim(name)) > 0),
  active boolean not null default true,
  created_at timestamptz not null default now()
);
create index categories_organization_id_idx on categories(organization_id);

-- Impede duas categorias ativas com o mesmo nome (case-insensitive) na
-- mesma organização; libera o nome de novo se a original for desativada.
create unique index categories_org_name_active_uidx
  on categories (organization_id, lower(name)) where active;

alter table categories enable row level security;

create policy categories_select_members on categories
  for select using (is_org_member(organization_id));

create policy categories_insert_owner on categories
  for insert with check (is_org_owner(organization_id));

create policy categories_update_owner on categories
  for update using (is_org_owner(organization_id)) with check (is_org_owner(organization_id));
