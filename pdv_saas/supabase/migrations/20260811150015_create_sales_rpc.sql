-- complete_sale: cria uma venda completa de forma atômica e autoritativa no
-- servidor. Preço/nome de produto vêm sempre do cadastro atual (nunca do
-- client); total é recalculado; desconto de funcionário é limitado por
-- organization_settings.max_discount_amount; pagamentos precisam somar
-- exatamente o total; baixa de estoque (ingrediente/preparação) é aplicada
-- para itens com stock_controlled, seguindo a composição do produto
-- (product_compositions), sem bloquear em estoque insuficiente (CLAUDE.md
-- seção 9 — "estoque negativo não é bloqueado no banco no MVP").
create or replace function complete_sale(
  p_client_operation_id uuid,
  p_location_id uuid,
  p_cash_register_id uuid,
  p_items jsonb,
  p_discount_amount numeric,
  p_payments jsonb
)
returns setof sales
language plpgsql
security definer
set search_path = public
as $$
declare
  v_user_id uuid := auth.uid();
  v_organization_id uuid;
  v_is_owner boolean;
  v_existing_sale_id uuid;
  v_sale_id uuid;
  v_item jsonb;
  v_payment jsonb;
  v_product products%rowtype;
  v_composition record;
  v_quantity numeric;
  v_unit_price numeric;
  v_line_total numeric;
  v_subtotal numeric := 0;
  v_total numeric;
  v_max_discount numeric;
  v_payments_total numeric := 0;
  v_cash_total numeric := 0;
  v_method text;
  v_amount numeric;
  v_register cash_registers%rowtype;
  v_consumed numeric;
begin
  if v_user_id is null then
    raise exception 'Sessão inválida. Faça login novamente.' using errcode = 'PDV13';
  end if;

  select organization_id into v_organization_id from locations where id = p_location_id;
  if not found or not is_org_member(v_organization_id, p_location_id) then
    raise exception 'Unidade não encontrada ou você não tem acesso a ela.' using errcode = 'PDV14';
  end if;

  v_is_owner := is_org_owner(v_organization_id, p_location_id);

  -- Idempotência: reenvio do mesmo client_operation_id retorna a venda já criada,
  -- sem duplicar (CLAUDE.md seção 9/16).
  select id into v_existing_sale_id
    from sales
    where organization_id = v_organization_id and client_operation_id = p_client_operation_id;
  if found then
    return query select * from sales where id = v_existing_sale_id;
    return;
  end if;

  if p_items is null or jsonb_array_length(p_items) = 0 then
    raise exception 'A venda precisa ter ao menos um item.' using errcode = 'PDV15';
  end if;

  v_sale_id := gen_random_uuid();

  for v_item in select * from jsonb_array_elements(p_items)
  loop
    v_quantity := (v_item->>'quantity')::numeric;
    if v_quantity is null or v_quantity <= 0 then
      raise exception 'Quantidade inválida para um dos itens da venda.' using errcode = 'PDV15';
    end if;

    select * into v_product from products
      where id = (v_item->>'product_id')::uuid
        and organization_id = v_organization_id
        and location_id = p_location_id
      for update;
    if not found or not v_product.active then
      raise exception 'Produto indisponível ou não encontrado.' using errcode = 'PDV15';
    end if;

    v_subtotal := v_subtotal + (v_product.price * v_quantity);
  end loop;

  if p_discount_amount is null or p_discount_amount < 0 or p_discount_amount > v_subtotal then
    raise exception 'Valor de desconto inválido.' using errcode = 'PDV16';
  end if;

  if not v_is_owner then
    select coalesce(max_discount_amount, 0) into v_max_discount
      from organization_settings where organization_id = v_organization_id;
    v_max_discount := coalesce(v_max_discount, 0);
    if p_discount_amount > v_max_discount then
      raise exception 'Desconto não permitido: excede o limite autorizado para funcionários.' using errcode = 'PDV17';
    end if;
  end if;

  v_total := v_subtotal - p_discount_amount;

  if p_payments is null or jsonb_array_length(p_payments) = 0 then
    raise exception 'Informe ao menos uma forma de pagamento.' using errcode = 'PDV18';
  end if;

  for v_payment in select * from jsonb_array_elements(p_payments)
  loop
    v_method := v_payment->>'method';
    v_amount := (v_payment->>'amount')::numeric;
    if v_method not in ('cash', 'card', 'pix') or v_amount is null or v_amount <= 0 then
      raise exception 'Forma de pagamento inválida.' using errcode = 'PDV18';
    end if;
    v_payments_total := v_payments_total + v_amount;
    if v_method = 'cash' then
      v_cash_total := v_cash_total + v_amount;
    end if;
  end loop;

  if v_payments_total <> v_total then
    raise exception 'A soma dos pagamentos não bate com o total da venda.' using errcode = 'PDV18';
  end if;

  if v_cash_total > 0 then
    if p_cash_register_id is null then
      raise exception 'Pagamento em dinheiro exige um caixa aberto.' using errcode = 'PDV19';
    end if;
    select * into v_register from cash_registers where id = p_cash_register_id for update;
    if not found or v_register.organization_id <> v_organization_id
       or v_register.location_id <> p_location_id or v_register.status <> 'open' then
      raise exception 'Caixa inválido ou não está aberto.' using errcode = 'PDV19';
    end if;
  end if;

  insert into sales (
    id, organization_id, location_id, status, subtotal, discount_amount, total,
    cash_register_id, client_operation_id, created_by
  ) values (
    v_sale_id, v_organization_id, p_location_id, 'completed', v_subtotal, p_discount_amount, v_total,
    p_cash_register_id, p_client_operation_id, v_user_id
  );

  for v_item in select * from jsonb_array_elements(p_items)
  loop
    v_quantity := (v_item->>'quantity')::numeric;
    select * into v_product from products where id = (v_item->>'product_id')::uuid;
    v_unit_price := v_product.price;
    v_line_total := v_unit_price * v_quantity;

    insert into sale_items (sale_id, product_id, product_name_snapshot, unit_price, quantity, line_total)
    values (v_sale_id, v_product.id, v_product.name, v_unit_price, v_quantity, v_line_total);

    if v_product.stock_controlled then
      for v_composition in
        select ingredient_id, preparation_id, quantity_per_unit
        from product_compositions
        where product_id = v_product.id
      loop
        v_consumed := v_composition.quantity_per_unit * v_quantity;
        if v_composition.ingredient_id is not null then
          insert into ingredient_movements (organization_id, location_id, ingredient_id, type, quantity, created_by)
          values (v_organization_id, p_location_id, v_composition.ingredient_id, 'consumption', -v_consumed, v_user_id);
        else
          insert into preparation_movements (organization_id, location_id, preparation_id, type, quantity, created_by)
          values (v_organization_id, p_location_id, v_composition.preparation_id, 'sale', -v_consumed, v_user_id);
        end if;
      end loop;
    end if;
  end loop;

  for v_payment in select * from jsonb_array_elements(p_payments)
  loop
    insert into payments (sale_id, method, amount)
    values (v_sale_id, v_payment->>'method', (v_payment->>'amount')::numeric);
  end loop;

  if v_cash_total > 0 then
    insert into cash_movements (organization_id, location_id, cash_register_id, type, amount, created_by)
    values (v_organization_id, p_location_id, p_cash_register_id, 'sale', v_cash_total, v_user_id);
  end if;

  return query select * from sales where id = v_sale_id;
end;
$$;

comment on function complete_sale(uuid, uuid, uuid, jsonb, numeric, jsonb) is
  'Cria uma venda completa de forma atômica: recalcula subtotal/total a partir do preço atual dos produtos (nunca confia no client), valida limite de desconto para não-owner via organization_settings, valida que a soma dos pagamentos bate com o total, valida caixa aberto quando há pagamento em dinheiro, grava sale/sale_items/payments, movimento de caixa tipo sale e a baixa de estoque (ingredient_movements/preparation_movements) por produto com stock_controlled. Idempotente por (organization_id, client_operation_id). SECURITY DEFINER porque sales/sale_items/payments não têm policy de INSERT para clientes.';

revoke all on function complete_sale(uuid, uuid, uuid, jsonb, numeric, jsonb) from public;
grant execute on function complete_sale(uuid, uuid, uuid, jsonb, numeric, jsonb) to authenticated;

-- cancel_sale: cancela uma venda concluída, com estorno de estoque para os
-- itens com controle de estoque. Owner cancela qualquer venda da própria
-- organização; funcionário só cancela venda que ele mesmo registrou
-- (created_by = auth.uid()) — CLAUDE.md seção 8 (desconto/cancelamento por
-- funcionário desabilitado por padrão) combinado com a regra explícita de
-- cash.close (mesmo padrão "owner qualquer, funcionário só o próprio").
create or replace function cancel_sale(
  p_sale_id uuid,
  p_reason text
)
returns void
language plpgsql
security definer
set search_path = public
as $$
declare
  v_user_id uuid := auth.uid();
  v_sale sales%rowtype;
  v_item record;
  v_composition record;
  v_consumed numeric;
  v_cash_total numeric;
begin
  if v_user_id is null then
    raise exception 'Sessão inválida. Faça login novamente.' using errcode = 'PDV20';
  end if;

  if p_reason is null or char_length(trim(p_reason)) = 0 then
    raise exception 'Informe o motivo do cancelamento.' using errcode = 'PDV21';
  end if;

  select * into v_sale from sales where id = p_sale_id for update;
  if not found or not is_org_member(v_sale.organization_id, v_sale.location_id) then
    raise exception 'Venda não encontrada.' using errcode = 'PDV22';
  end if;

  if v_sale.status <> 'completed' then
    raise exception 'Esta venda já está cancelada ou não pode ser cancelada.' using errcode = 'PDV23';
  end if;

  if not (is_org_owner(v_sale.organization_id, v_sale.location_id) or v_sale.created_by = v_user_id) then
    raise exception 'Você não tem permissão para cancelar esta venda.' using errcode = 'PDV24';
  end if;

  update sales set
    status = 'cancelled',
    cancelled_by = v_user_id,
    cancelled_at = now(),
    cancel_reason = p_reason
  where id = v_sale.id;

  -- Estorno de estoque: reverte, para cada item com stock_controlled, o
  -- consumo aplicado em complete_sale, via movimentação de ajuste (entrada)
  -- auditável — nunca uma edição da movimentação original (CLAUDE.md seção 9).
  for v_item in select product_id, quantity from sale_items where sale_id = v_sale.id
  loop
    if exists (select 1 from products where id = v_item.product_id and stock_controlled) then
      for v_composition in
        select ingredient_id, preparation_id, quantity_per_unit
        from product_compositions
        where product_id = v_item.product_id
      loop
        v_consumed := v_composition.quantity_per_unit * v_item.quantity;
        if v_composition.ingredient_id is not null then
          insert into ingredient_movements (organization_id, location_id, ingredient_id, type, quantity, created_by, reason)
          values (v_sale.organization_id, v_sale.location_id, v_composition.ingredient_id, 'adjustment', v_consumed, v_user_id,
                  'Estorno por cancelamento da venda ' || v_sale.id);
        else
          insert into preparation_movements (organization_id, location_id, preparation_id, type, quantity, created_by, reason)
          values (v_sale.organization_id, v_sale.location_id, v_composition.preparation_id, 'adjustment', v_consumed, v_user_id,
                  'Estorno por cancelamento da venda ' || v_sale.id);
        end if;
      end loop;
    end if;
  end loop;

  -- Estorno do dinheiro recebido em caixa: decisão confirmada com o usuário
  -- (2026-08-11) — tipo dedicado 'sale_reversal' em cash_movements.type
  -- (migration 20260811150020_add_sale_reversal_to_cash_movements.sql),
  -- valor negativo, só quando havia caixa vinculado e pagamento em dinheiro.
  select coalesce(sum(amount), 0) into v_cash_total
  from payments
  where sale_id = v_sale.id and method = 'cash';

  if v_cash_total > 0 and v_sale.cash_register_id is not null then
    insert into cash_movements (organization_id, location_id, cash_register_id, type, amount, created_by, reason)
    values (v_sale.organization_id, v_sale.location_id, v_sale.cash_register_id, 'sale_reversal', -v_cash_total, v_user_id,
            'Estorno por cancelamento da venda ' || v_sale.id);
  end if;

  insert into audit_logs (organization_id, location_id, actor_id, event_type, entity_type, entity_id, metadata)
  values (
    v_sale.organization_id, v_sale.location_id, v_user_id,
    'sale.cancelled', 'sale', v_sale.id,
    jsonb_build_object('reason', p_reason, 'total', v_sale.total)
  );
end;
$$;

comment on function cancel_sale(uuid, text) is
  'Cancela uma venda concluída: exige motivo, autoriza owner (qualquer venda da organização) ou o funcionário que registrou a venda (created_by = auth.uid()), estorna o consumo de estoque de itens com stock_controlled via movimentações de ajuste auditáveis, gera cash_movement tipo sale_reversal quando havia pagamento em dinheiro vinculado a caixa, e grava audit_logs (obrigatório por CLAUDE.md seção 9). SECURITY DEFINER porque sales não tem policy de UPDATE para clientes.';

revoke all on function cancel_sale(uuid, text) from public;
grant execute on function cancel_sale(uuid, text) to authenticated;
