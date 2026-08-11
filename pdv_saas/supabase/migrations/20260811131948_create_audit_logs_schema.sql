create table audit_logs (
  id uuid primary key default gen_random_uuid(),
  organization_id uuid not null references organizations(id) on delete restrict,
  location_id uuid references locations(id) on delete restrict,
  actor_id uuid not null references auth.users(id) on delete restrict,
  event_type text not null check (char_length(trim(event_type)) > 0),
  entity_type text not null check (char_length(trim(entity_type)) > 0),
  entity_id uuid not null,
  metadata jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now()
);
create index audit_logs_organization_id_idx on audit_logs(organization_id);
create index audit_logs_created_at_idx on audit_logs(created_at);
create index audit_logs_entity_idx on audit_logs(entity_type, entity_id);

alter table audit_logs enable row level security;

-- Sem policy de INSERT/UPDATE/DELETE para clientes — só funções
-- SECURITY DEFINER escrevem aqui (mesmo padrão de organizations/locations).
create policy audit_logs_select_owner on audit_logs
  for select using (is_org_owner(organization_id));
