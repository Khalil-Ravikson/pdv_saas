-- Configurações da organização usadas por regras de negócio de Vendas
-- (ex.: limite de desconto que funcionário pode aplicar sem ser owner —
-- CLAUDE.md seção 8/17, "sem limite definido" até esta decisão).
create table organization_settings (
  organization_id uuid primary key references organizations(id) on delete restrict,
  max_discount_amount numeric(12,2) not null default 0 check (max_discount_amount >= 0),
  updated_at timestamptz not null default now(),
  updated_by uuid references auth.users(id) on delete restrict
);

-- Upsert (insert/update) é feito diretamente pelo client (não via RPC), então
-- updated_at precisa ser mantido por trigger — o default só cobre o insert.
create or replace function set_organization_settings_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at := now();
  return new;
end;
$$;

create trigger organization_settings_set_updated_at
  before insert or update on organization_settings
  for each row execute function set_organization_settings_updated_at();

alter table organization_settings enable row level security;

create policy organization_settings_select_members on organization_settings
  for select using (is_org_member(organization_id));

-- Só owner define o limite de desconto (regra de negócio sensível).
create policy organization_settings_insert_owner on organization_settings
  for insert with check (is_org_owner(organization_id));

create policy organization_settings_update_owner on organization_settings
  for update using (is_org_owner(organization_id)) with check (is_org_owner(organization_id));
