-- Allow the existing owner console to use its documented superowner role safely.
-- Keep owners/superowners protected from ordinary profile role edits.
alter table public.profiles
  drop constraint if exists profiles_role_check;

alter table public.profiles
  add constraint profiles_role_check
  check (role = any (array['customer','staff','admin','owner','superowner']::text[]));

create or replace function private.is_nosh_owner()
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1
    from public.profiles p
    where p.id = (select auth.uid())
      and p.role in ('owner', 'superowner')
  );
$$;

revoke all on function private.is_nosh_owner() from public, anon;
grant execute on function private.is_nosh_owner() to authenticated;

drop policy if exists "owner can update staff roles" on public.profiles;
create policy "owner can update staff roles"
  on public.profiles
  for update
  to authenticated
  using (
    private.is_nosh_owner()
    and role not in ('owner', 'superowner')
  )
  with check (
    private.is_nosh_owner()
    and role not in ('owner', 'superowner')
  );
