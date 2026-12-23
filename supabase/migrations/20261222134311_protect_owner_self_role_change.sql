-- Prevent an owner/superowner from demoting their own account through profile edits.
-- Owner-to-superowner promotion remains available only through the owner-console Edge Function.
create or replace function public.prevent_self_role_escalation()
returns trigger
language plpgsql
set search_path = 'public', 'private', 'pg_temp'
as $$
begin
  if auth.uid() is not null
     and new.role is distinct from old.role
     and (
       new.id = (select auth.uid())
       or not private.is_nosh_owner()
     )
  then
    raise exception 'Only an authorised NOSH owner can change another account role; owner accounts cannot change their own role';
  end if;
  return new;
end;
$$;
