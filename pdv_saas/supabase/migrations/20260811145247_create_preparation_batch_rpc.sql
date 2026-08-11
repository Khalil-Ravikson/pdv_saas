create or replace function produce_preparation_batch(
  p_preparation_id uuid,
  p_quantity_produced numeric
)
returns setof preparations_with_stock
language plpgsql
security definer
set search_path = public
as $$
declare
  v_user_id uuid := auth.uid();
  v_preparation preparations%rowtype;
  v_ingredient record;
begin
  if v_user_id is null then
    raise exception 'Sessão inválida. Faça login novamente.' using errcode = 'PDV09';
  end if;

  select * into v_preparation from preparations where id = p_preparation_id for update;
  if not found then
    raise exception 'Preparação não encontrada.' using errcode = 'PDV10';
  end if;

  if not is_org_member(v_preparation.organization_id, v_preparation.location_id) then
    raise exception 'Você não tem permissão para produzir esta preparação.' using errcode = 'PDV11';
  end if;

  if p_quantity_produced is null or p_quantity_produced <= 0 then
    raise exception 'Informe uma quantidade produzida válida.' using errcode = 'PDV12';
  end if;

  -- Consome cada ingrediente da receita, proporcional ao produzido.
  for v_ingredient in
    select ingredient_id, quantity_per_unit
    from preparation_ingredients
    where preparation_id = p_preparation_id
  loop
    insert into ingredient_movements (organization_id, location_id, ingredient_id, type, quantity, created_by)
    values (
      v_preparation.organization_id, v_preparation.location_id, v_ingredient.ingredient_id,
      'consumption', -(v_ingredient.quantity_per_unit * p_quantity_produced), v_user_id
    );
  end loop;

  insert into preparation_movements (organization_id, location_id, preparation_id, type, quantity, created_by)
  values (v_preparation.organization_id, v_preparation.location_id, p_preparation_id, 'production', p_quantity_produced, v_user_id);

  return query select * from preparations_with_stock where id = p_preparation_id;
end;
$$;

comment on function produce_preparation_batch(uuid, numeric) is
  'Registra um lote de produção de uma preparação: grava a movimentação de produção (soma ao estoque, calculado via preparations_with_stock) e desconta, na mesma transação, o consumo de cada ingrediente da receita (preparation_ingredients) via ingredient_movements. SECURITY DEFINER porque não há policy de INSERT de tipo consumption/production para clientes. Chamável por qualquer membro ativo da organização/unidade (owner ou employee — produção de lote é operação rotineira de cozinha).';

revoke all on function produce_preparation_batch(uuid, numeric) from public;
grant execute on function produce_preparation_batch(uuid, numeric) to authenticated;
