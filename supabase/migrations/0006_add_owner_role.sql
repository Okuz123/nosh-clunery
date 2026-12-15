alter table public.profiles drop constraint if exists profiles_role_check;
alter table public.profiles add constraint profiles_role_check check (role in ('customer','staff','admin','owner'));

create or replace function public.is_nosh_staff()
returns boolean language sql stable security definer set search_path=''
as $$ select exists(select 1 from public.profiles p where p.id=(select auth.uid()) and p.role in ('staff','admin','owner')); $$;

create or replace function public.is_nosh_admin()
returns boolean language sql stable security definer set search_path=''
as $$ select exists(select 1 from public.profiles p where p.id=(select auth.uid()) and p.role in ('admin','owner')); $$;

revoke all on function public.is_nosh_staff() from public,anon;
revoke all on function public.is_nosh_admin() from public,anon;
grant execute on function public.is_nosh_staff() to authenticated;
grant execute on function public.is_nosh_admin() to authenticated;
