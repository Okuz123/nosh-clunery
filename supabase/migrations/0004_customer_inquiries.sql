create table if not exists public.inquiries (
  id uuid primary key default gen_random_uuid(),
  user_id uuid references auth.users(id) on delete set null,
  name text not null,
  email text not null default '',
  phone text not null default '',
  subject text not null default 'General enquiry',
  message text not null,
  status text not null default 'new' check (status in ('new','in_progress','resolved','closed')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
alter table public.inquiries enable row level security;
drop policy if exists "public can submit inquiries" on public.inquiries;
create policy "public can submit inquiries" on public.inquiries
  for insert to anon, authenticated with check (
    length(trim(name)) >= 2 and length(trim(message)) >= 5
    and (user_id is null or user_id = (select auth.uid()))
  );
drop policy if exists "staff read inquiries" on public.inquiries;
create policy "staff read inquiries" on public.inquiries
  for select to authenticated using (public.is_nosh_staff());
drop policy if exists "staff update inquiries" on public.inquiries;
create policy "staff update inquiries" on public.inquiries
  for update to authenticated using (public.is_nosh_staff())
  with check (public.is_nosh_staff());
grant insert on public.inquiries to anon, authenticated;
grant select, update on public.inquiries to authenticated;
create index if not exists inquiries_created_at_idx on public.inquiries(created_at desc);
