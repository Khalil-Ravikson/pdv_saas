create table organizations (
  id uuid primary key default gen_random_uuid(),
  name text not null check (char_length(trim(name)) > 0),
  timezone text not null default 'America/Sao_Paulo',
  active boolean not null default true,
  created_by uuid not null references auth.users(id) on delete restrict,
  created_at timestamptz not null default now()
);

create table locations (
  id uuid primary key default gen_random_uuid(),
  organization_id uuid not null references organizations(id) on delete restrict,
  name text not null check (char_length(trim(name)) > 0),
  active boolean not null default true,
  created_at timestamptz not null default now()
);
create index locations_organization_id_idx on locations(organization_id);

create table organization_members (
  id uuid primary key default gen_random_uuid(),
  organization_id uuid not null references organizations(id) on delete restrict,
  location_id uuid not null references locations(id) on delete restrict,
  user_id uuid not null references auth.users(id) on delete restrict,
  role text not null check (role in ('owner', 'employee')),
  active boolean not null default true,
  created_at timestamptz not null default now(),
  unique (user_id)
);
create index organization_members_organization_id_idx on organization_members(organization_id);
create index organization_members_location_id_idx on organization_members(location_id);

alter table organizations enable row level security;
alter table locations enable row level security;
alter table organization_members enable row level security;

-- Sem policy de INSERT/UPDATE/DELETE para clientes em nenhuma das três
-- tabelas: criação acontece exclusivamente pela função create_organization
-- (ver migration seguinte), que roda com SECURITY DEFINER.

create policy organizations_select_members on organizations
  for select using (
    exists (
      select 1 from organization_members m
      where m.organization_id = organizations.id
        and m.user_id = auth.uid() and m.active
    )
  );

create policy locations_select_members on locations
  for select using (
    exists (
      select 1 from organization_members m
      where m.organization_id = locations.organization_id
        and m.user_id = auth.uid() and m.active
    )
  );

create policy organization_members_select_own on organization_members
  for select using (user_id = auth.uid());
