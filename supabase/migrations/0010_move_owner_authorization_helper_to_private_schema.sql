create schema if not exists private;
revoke all on schema private from public, anon;
grant usage on schema private to authenticated;

create or replace function private.is_nosh_owner()
returns boolean
language sql
stable
security definer
set search_path=''
as $$
  select exists (
    select 1 from public.profiles p
    where p.id = (select auth.uid()) and p.role = 'owner'
  );
$$;
revoke all on function private.is_nosh_owner() from public, anon;
grant execute on function private.is_nosh_owner() to authenticated;

drop policy if exists "owner can update staff roles" on public.profiles;
create policy "owner can update staff roles" on public.profiles
  for update to authenticated
  using (private.is_nosh_owner())
  with check (private.is_nosh_owner());

drop function if exists public.is_nosh_owner();
