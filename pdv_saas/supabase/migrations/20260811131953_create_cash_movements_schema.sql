create table cash_movements (
  id uuid primary key default gen_random_uuid(),
  organization_id uuid not null references organizations(id) on delete restrict,
  location_id uuid not null references locations(id) on delete restrict,
  cash_register_id uuid not null references cash_registers(id) on delete restrict,
  type text not null check (type in ('withdrawal', 'supply', 'sale', 'adjustment')),
  amount numeric(12,2) not null check (amount <> 0),
  reason text,
  created_by uuid not null references auth.users(id) on delete restrict,
  created_at timestamptz not null default now(),
  constraint cash_movements_amount_sign_chk check (
    (type = 'withdrawal' and amount < 0)
    or (type in ('supply', 'sale') and amount > 0)
    or (type = 'adjustment')
  ),
  constraint cash_movements_reason_required_chk check (
    type not in ('withdrawal', 'supply', 'adjustment')
    or (reason is not null and char_length(trim(reason)) > 0)
  )
);
create index cash_movements_organization_id_idx on cash_movements(organization_id);
create index cash_movements_location_id_idx on cash_movements(location_id);
create index cash_movements_cash_register_id_idx on cash_movements(cash_register_id);
create index cash_movements_created_at_idx on cash_movements(created_at);

alter table cash_movements enable row level security;

create policy cash_movements_select_members on cash_movements
  for select using (is_org_member(organization_id, location_id));

-- Só sangria/suprimento inseríveis pelo client nesta fase, só por owner.
-- 'sale'/'adjustment' ganham policy própria quando a feature que os usa
-- existir — não precisa alterar isto.
create policy cash_movements_insert_withdrawal_supply_owner on cash_movements
  for insert with check (
    type in ('withdrawal', 'supply')
    and created_by = auth.uid()
    and is_org_owner(organization_id, location_id)
    and exists (
      select 1 from cash_registers r
      where r.id = cash_movements.cash_register_id
        and r.organization_id = cash_movements.organization_id
        and r.location_id = cash_movements.location_id
        and r.status = 'open'
    )
  );

-- Sem UPDATE/DELETE: movimentações são um rastro imutável.
