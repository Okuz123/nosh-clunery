alter table public.menu_items
  add column if not exists discount_percent numeric(5,2) not null default 0
  check (discount_percent >= 0 and discount_percent <= 100);

create table if not exists public.menu_combos (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  description text not null default '',
  item_names text[] not null default '{}',
  price numeric(10,2) not null check (price >= 0),
  discount_percent numeric(5,2) not null default 0 check (discount_percent >= 0 and discount_percent <= 100),
  available boolean not null default true,
  starts_at timestamptz,
  ends_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
alter table public.menu_combos enable row level security;
drop policy if exists "combos public read available" on public.menu_combos;
create policy "combos public read available" on public.menu_combos
  for select to anon, authenticated using (available or public.is_nosh_staff());
drop policy if exists "combos staff manage" on public.menu_combos;
create policy "combos staff manage" on public.menu_combos
  for all to authenticated using (public.is_nosh_staff()) with check (public.is_nosh_staff());
grant select on public.menu_combos to anon, authenticated;
grant insert, update, delete on public.menu_combos to authenticated;

create or replace function public.is_nosh_owner()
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
revoke all on function public.is_nosh_owner() from public, anon;
grant execute on function public.is_nosh_owner() to authenticated;

drop policy if exists "owner can update staff roles" on public.profiles;
create policy "owner can update staff roles" on public.profiles
  for update to authenticated
  using (public.is_nosh_owner())
  with check (public.is_nosh_owner());
grant update(role) on public.profiles to authenticated;

create or replace function public.log_nosh_admin_activity()
returns trigger
language plpgsql
security definer
set search_path=''
as $$
declare
  v_actor uuid := auth.uid();
  v_old jsonb;
  v_new jsonb;
  v_id text;
  v_fields text[];
begin
  if v_actor is null then
    if TG_OP = 'DELETE' then return OLD; else return NEW; end if;
  end if;
  if TG_OP <> 'INSERT' then v_old := to_jsonb(OLD); end if;
  if TG_OP <> 'DELETE' then v_new := to_jsonb(NEW); end if;
  v_id := coalesce(v_new->>'id', v_old->>'id', v_new->>'order_number', v_old->>'order_number');
  if TG_OP = 'INSERT' then
    select coalesce(array_agg(key order by key), '{}') into v_fields from jsonb_object_keys(v_new) as k(key);
  elsif TG_OP = 'DELETE' then
    select coalesce(array_agg(key order by key), '{}') into v_fields from jsonb_object_keys(v_old) as k(key);
  else
    select coalesce(array_agg(n.key order by n.key), '{}') into v_fields
    from jsonb_each(v_new) n
    full join jsonb_each(v_old) o using (key)
    where n.value is distinct from o.value;
  end if;
  insert into public.admin_activity(actor_id, action, entity_type, entity_id, details)
  values (
    v_actor,
    lower(TG_OP),
    TG_TABLE_NAME,
    v_id,
    jsonb_build_object('changed_fields', to_jsonb(v_fields))
  );
  if TG_OP = 'DELETE' then return OLD; else return NEW; end if;
end;
$$;
revoke all on function public.log_nosh_admin_activity() from public, anon, authenticated;

drop trigger if exists nosh_audit_orders on public.orders;
create trigger nosh_audit_orders after insert or update or delete on public.orders
for each row execute function public.log_nosh_admin_activity();
drop trigger if exists nosh_audit_reservations on public.reservations;
create trigger nosh_audit_reservations after insert or update or delete on public.reservations
for each row execute function public.log_nosh_admin_activity();
drop trigger if exists nosh_audit_inquiries on public.inquiries;
create trigger nosh_audit_inquiries after insert or update or delete on public.inquiries
for each row execute function public.log_nosh_admin_activity();
drop trigger if exists nosh_audit_menu_items on public.menu_items;
create trigger nosh_audit_menu_items after insert or update or delete on public.menu_items
for each row execute function public.log_nosh_admin_activity();
drop trigger if exists nosh_audit_menu_categories on public.menu_categories;
create trigger nosh_audit_menu_categories after insert or update or delete on public.menu_categories
for each row execute function public.log_nosh_admin_activity();
drop trigger if exists nosh_audit_menu_combos on public.menu_combos;
create trigger nosh_audit_menu_combos after insert or update or delete on public.menu_combos
for each row execute function public.log_nosh_admin_activity();
drop trigger if exists nosh_audit_profiles on public.profiles;
create trigger nosh_audit_profiles after insert or update or delete on public.profiles
for each row execute function public.log_nosh_admin_activity();

create index if not exists menu_combos_available_idx on public.menu_combos(available, created_at desc);
create index if not exists admin_activity_created_at_idx on public.admin_activity(created_at desc);
