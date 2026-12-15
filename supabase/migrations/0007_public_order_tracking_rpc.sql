create or replace function public.track_nosh_order(p_order_number bigint,p_tracking_code text)
returns table(order_number bigint,status text,order_type text,created_at timestamptz,updated_at timestamptz,total_amount numeric)
language sql stable security definer set search_path=''
as $$ select o.order_number,o.status,o.order_type,o.created_at,o.updated_at,o.total_amount from public.orders o where o.order_number=p_order_number and o.tracking_code=upper(trim(p_tracking_code)) limit 1; $$;
revoke all on function public.track_nosh_order(bigint,text) from public;
grant execute on function public.track_nosh_order(bigint,text) to anon,authenticated;
