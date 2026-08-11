create table sales (
  id uuid primary key default gen_random_uuid(),
  organization_id uuid not null references organizations(id) on delete restrict,
  location_id uuid not null references locations(id) on delete restrict,
  status text not null default 'completed' check (status in ('draft', 'completed', 'cancelled', 'pending_sync')),
  subtotal numeric(12,2) not null check (subtotal >= 0),
  discount_amount numeric(12,2) not null default 0 check (discount_amount >= 0),
  total numeric(12,2) not null check (total >= 0),
  cash_register_id uuid references cash_registers(id) on delete restrict,
  client_operation_id uuid not null,
  created_by uuid not null references auth.users(id) on delete restrict,
  created_at timestamptz not null default now(),
  cancelled_by uuid references auth.users(id) on delete restrict,
  cancelled_at timestamptz,
  cancel_reason text,
  constraint sales_cancel_fields_chk check (
    (status <> 'cancelled' and cancelled_by is null and cancelled_at is null and cancel_reason is null)
    or
    (status = 'cancelled' and cancelled_by is not null and cancelled_at is not null
       and cancel_reason is not null and char_length(trim(cancel_reason)) > 0)
  ),
  unique (organization_id, client_operation_id)
);
create index sales_organization_id_idx on sales(organization_id);
create index sales_location_id_idx on sales(location_id);
create index sales_cash_register_id_idx on sales(cash_register_id);
create index sales_created_by_idx on sales(created_by);
create index sales_created_at_idx on sales(created_at);
create index sales_status_idx on sales(status);

create table sale_items (
  id uuid primary key default gen_random_uuid(),
  sale_id uuid not null references sales(id) on delete restrict,
  product_id uuid not null references products(id) on delete restrict,
  product_name_snapshot text not null check (char_length(trim(product_name_snapshot)) > 0),
  unit_price numeric(12,2) not null check (unit_price >= 0),
  quantity numeric(12,3) not null check (quantity > 0),
  line_total numeric(12,2) not null check (line_total >= 0)
);
create index sale_items_sale_id_idx on sale_items(sale_id);
create index sale_items_product_id_idx on sale_items(product_id);

alter table sales enable row level security;
alter table sale_items enable row level security;

create policy sales_select_members on sales
  for select using (is_org_member(organization_id, location_id));

create policy sale_items_select_members on sale_items
  for select using (
    exists (
      select 1 from sales s
      where s.id = sale_items.sale_id
        and is_org_member(s.organization_id, s.location_id)
    )
  );

-- Sem policy de INSERT/UPDATE/DELETE para clientes em nenhuma das duas
-- tabelas: total/subtotal, snapshot de preço e baixa de estoque associada
-- nunca podem ser calculados/gravados pelo client (CLAUDE.md seção 7/9 —
-- "o client nunca é a fonte de verdade do total final"). Mesmo padrão de
-- audit_logs/cash_registers (fechamento): toda escrita passa pelas funções
-- SECURITY DEFINER complete_sale/cancel_sale.
