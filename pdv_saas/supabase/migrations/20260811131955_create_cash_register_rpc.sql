create or replace function close_cash_register(
  p_cash_register_id uuid,
  p_actual_balance numeric
)
returns setof cash_registers
language plpgsql
security definer
set search_path = public
as $$
declare
  v_user_id uuid := auth.uid();
  v_register cash_registers%rowtype;
  v_expected numeric(12,2);
begin
  if v_user_id is null then
    raise exception 'Sessão inválida. Faça login novamente.' using errcode = 'PDV04';
  end if;

  select * into v_register from cash_registers where id = p_cash_register_id for update;
  if not found then
    raise exception 'Caixa não encontrado.' using errcode = 'PDV05';
  end if;

  if v_register.status = 'closed' then
    raise exception 'Este caixa já está fechado.' using errcode = 'PDV06';
  end if;

  if not (
    is_org_owner(v_register.organization_id, v_register.location_id)
    or v_register.opened_by = v_user_id
  ) then
    raise exception 'Você não tem permissão para fechar este caixa.' using errcode = 'PDV07';
  end if;

  if p_actual_balance is null or p_actual_balance < 0 then
    raise exception 'Informe um valor de fechamento válido.' using errcode = 'PDV08';
  end if;

  select v_register.opening_balance + coalesce(sum(m.amount), 0)
    into v_expected
    from cash_movements m
    where m.cash_register_id = v_register.id;

  update cash_registers set
    status = 'closed',
    closed_by = v_user_id,
    closed_at = now(),
    expected_balance = v_expected,
    actual_balance = p_actual_balance,
    difference = p_actual_balance - v_expected
  where id = v_register.id;

  insert into audit_logs (organization_id, location_id, actor_id, event_type, entity_type, entity_id, metadata)
  values (
    v_register.organization_id, v_register.location_id, v_user_id,
    'cash_register.closed', 'cash_register', v_register.id,
    jsonb_build_object(
      'opening_balance', v_register.opening_balance,
      'expected_balance', v_expected,
      'actual_balance', p_actual_balance,
      'difference', p_actual_balance - v_expected
    )
  );

  return query select * from cash_registers where id = v_register.id;
end;
$$;

comment on function close_cash_register(uuid, numeric) is
  'Fecha um caixa aberto: calcula expected_balance a partir de cash_movements (nunca confia no client), grava actual_balance/difference informados pelo operador e registra em audit_logs. Chamável por owner (qualquer caixa da própria organização) ou pelo funcionário que abriu o caixa (opened_by = auth.uid()). SECURITY DEFINER porque cash_registers não tem policy de UPDATE para clientes.';

revoke all on function close_cash_register(uuid, numeric) from public;
grant execute on function close_cash_register(uuid, numeric) to authenticated;
