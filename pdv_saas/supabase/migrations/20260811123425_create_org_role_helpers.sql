create or replace function is_org_member(p_organization_id uuid, p_location_id uuid default null)
returns boolean
language sql stable security definer set search_path = public
as $$
  select exists (
    select 1 from organization_members m
    where m.organization_id = p_organization_id
      and (p_location_id is null or m.location_id = p_location_id)
      and m.user_id = auth.uid() and m.active
  );
$$;

create or replace function is_org_owner(p_organization_id uuid, p_location_id uuid default null)
returns boolean
language sql stable security definer set search_path = public
as $$
  select exists (
    select 1 from organization_members m
    where m.organization_id = p_organization_id
      and (p_location_id is null or m.location_id = p_location_id)
      and m.user_id = auth.uid() and m.active and m.role = 'owner'
  );
$$;

comment on function is_org_member(uuid, uuid) is
  'auth.uid() é membro ativo (qualquer papel) da organização/unidade indicada. SECURITY DEFINER para reuso em RLS de qualquer tabela multi-tenant.';
comment on function is_org_owner(uuid, uuid) is
  'auth.uid() é membro ativo com papel owner da organização/unidade indicada. SECURITY DEFINER para RLS que restringe escrita a owner.';

revoke all on function is_org_member(uuid, uuid) from public;
revoke all on function is_org_owner(uuid, uuid) from public;
grant execute on function is_org_member(uuid, uuid) to authenticated;
grant execute on function is_org_owner(uuid, uuid) to authenticated;
