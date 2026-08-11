create table preparations (
  id uuid primary key default gen_random_uuid(),
  organization_id uuid not null references organizations(id) on delete restrict,
  location_id uuid not null references locations(id) on delete restrict,
  name text not null check (char_length(trim(name)) > 0),
  unit_of_measure text not null check (unit_of_measure in ('g', 'ml', 'un')),
  active boolean not null default true,
  created_at timestamptz not null default now()
);
create index preparations_organization_id_idx on preparations(organization_id);
create index preparations_location_id_idx on preparations(location_id);
create unique index preparations_org_location_name_active_uidx
  on preparations (organization_id, location_id, lower(name)) where active;

alter table preparations enable row level security;

create policy preparations_select_members on preparations
  for select using (is_org_member(organization_id, location_id));

create policy preparations_insert_owner on preparations
  for insert with check (is_org_owner(organization_id, location_id));

create policy preparations_update_owner on preparations
  for update using (is_org_owner(organization_id, location_id)) with check (is_org_owner(organization_id, location_id));

-- Sem coluna de saldo aqui também — ver preparations_with_stock na
-- migration de movimentações.
