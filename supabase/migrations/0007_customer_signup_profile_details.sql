alter table public.profiles
  add column if not exists address_line text not null default '',
  add column if not exists locality text not null default '',
  add column if not exists pincode text not null default '',
  add column if not exists landmark text not null default '';

create or replace function public.handle_new_nosh_user()
returns trigger
language plpgsql
security definer
set search_path=''
as $$
begin
  insert into public.profiles(id,full_name,phone,address_line,locality,pincode,landmark)
  values(
    new.id,
    coalesce(new.raw_user_meta_data->>'full_name',''),
    coalesce(new.raw_user_meta_data->>'phone',''),
    coalesce(new.raw_user_meta_data->>'address_line',''),
    coalesce(new.raw_user_meta_data->>'locality',''),
    coalesce(new.raw_user_meta_data->>'pincode',''),
    coalesce(new.raw_user_meta_data->>'landmark','')
  )
  on conflict(id) do update set
    full_name=excluded.full_name,
    phone=excluded.phone,
    address_line=excluded.address_line,
    locality=excluded.locality,
    pincode=excluded.pincode,
    landmark=excluded.landmark;
  return new;
end;
$$;

drop policy if exists "profile select self or staff" on public.profiles;
create policy "profile select self or admin" on public.profiles
for select to authenticated
using(id=(select auth.uid()) or public.is_nosh_admin());

revoke update on public.profiles from authenticated;
grant update(full_name,phone,address_line,locality,pincode,landmark,updated_at) on public.profiles to authenticated;
