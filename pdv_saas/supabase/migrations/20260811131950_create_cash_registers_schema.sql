create table cash_registers (
  id uuid primary key default gen_random_uuid(),
  organization_id uuid not null references organizations(id) on delete restrict,
  location_id uuid not null references locations(id) on delete restrict,
  opened_by uuid not null references auth.users(id) on delete restrict,
  opening_balance numeric(12,2) not null check (opening_balance >= 0),
  status text not null default 'open' check (status in ('open', 'closed')),
  opened_at timestamptz not null default now(),
  closed_by uuid references auth.users(id) on delete restrict,
  closed_at timestamptz,
  expected_balance numeric(12,2),
  actual_balance numeric(12,2),
  difference numeric(12,2),
  constraint cash_registers_closed_fields_chk check (
    (status = 'open' and closed_by is null and closed_at is null
       and expected_balance is null and actual_balance is null and difference is null)
    or
    (status = 'closed' and closed_by is not null and closed_at is not null
       and expected_balance is not null and actual_balance is not null and difference is not null)
  )
);
create index cash_registers_organization_id_idx on cash_registers(organization_id);
create index cash_registers_location_id_idx on cash_registers(location_id);
create index cash_registers_status_idx on cash_registers(status);

-- No máximo um caixa "open" por unidade.
create unique index cash_registers_one_open_per_location_uidx
  on cash_registers(location_id) where status = 'open';

alter table cash_registers enable row level security;

create policy cash_registers_select_members on cash_registers
  for select using (is_org_member(organization_id, location_id));

create policy cash_registers_insert_open_member on cash_registers
  for insert with check (
    is_org_member(organization_id, location_id)
    and opened_by = auth.uid()
    and status = 'open'
  );

-- Sem policy de UPDATE: fechamento só via close_cash_register().
