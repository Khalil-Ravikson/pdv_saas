create or replace function create_organization(p_name text)
returns table (organization_id uuid, location_id uuid, role text)
language plpgsql
security definer
set search_path = public
as $$
declare
  v_user_id uuid := auth.uid();
  v_org_id uuid;
  v_location_id uuid;
begin
  if v_user_id is null then
    raise exception 'Usuário não autenticado.' using errcode = 'PDV03';
  end if;

  if exists (select 1 from organization_members where user_id = v_user_id) then
    raise exception 'Usuário já pertence a uma organização.' using errcode = 'PDV01';
  end if;

  if trim(coalesce(p_name, '')) = '' then
    raise exception 'Nome da organização é obrigatório.' using errcode = 'PDV02';
  end if;

  insert into organizations (name, created_by)
  values (trim(p_name), v_user_id)
  returning id into v_org_id;

  insert into locations (organization_id, name)
  values (v_org_id, 'Unidade principal')
  returning id into v_location_id;

  insert into organization_members (organization_id, location_id, user_id, role)
  values (v_org_id, v_location_id, v_user_id, 'owner');

  return query select v_org_id, v_location_id, 'owner'::text;
end;
$$;

comment on function create_organization(text) is
  'Cria organização + location padrão + membership owner para o usuário autenticado (auth.uid()). SECURITY DEFINER porque organizations/locations/organization_members não têm policy de INSERT para clientes — esta função é o único caminho de criação.';

revoke all on function create_organization(text) from public;
grant execute on function create_organization(text) to authenticated;
