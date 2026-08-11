create table payments (
  id uuid primary key default gen_random_uuid(),
  sale_id uuid not null references sales(id) on delete restrict,
  method text not null check (method in ('cash', 'card', 'pix')),
  amount numeric(12,2) not null check (amount > 0),
  created_at timestamptz not null default now()
);
create index payments_sale_id_idx on payments(sale_id);

alter table payments enable row level security;

create policy payments_select_members on payments
  for select using (
    exists (
      select 1 from sales s
      where s.id = payments.sale_id
        and is_org_member(s.organization_id, s.location_id)
    )
  );

-- Sem policy de INSERT/UPDATE/DELETE para clientes: pagamentos só são
-- gravados pela função complete_sale, que valida que a soma bate com o
-- total da venda (CLAUDE.md seção 9 — "soma dos pagamentos deve bater com
-- o total").
