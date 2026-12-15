create schema if not exists private;
revoke all on schema private from public;
grant usage on schema private to anon, authenticated;

alter table public.orders
  add column if not exists tracking_code text not null default upper(substr(encode(gen_random_bytes(8),'hex'),1,12)),
  add column if not exists delivery_lat double precision,
  add column if not exists delivery_lng double precision;
create unique index if not exists orders_tracking_code_uidx on public.orders(tracking_code);

drop function if exists public.place_nosh_order(text,text,text,text,text,jsonb);
create function public.place_nosh_order(p_customer_name text,p_phone text,p_order_type text,p_delivery_address text,p_notes text,p_items jsonb,p_delivery_lat double precision default null,p_delivery_lng double precision default null)
returns public.orders language plpgsql security definer set search_path=''
as $$
declare v_uid uuid:=auth.uid(); v_subtotal numeric(10,2); v_lines jsonb; v_order public.orders; v_distance_km double precision;
begin
 if v_uid is null then raise exception 'Please sign in before placing an order.'; end if;
 if jsonb_typeof(p_items)<>'array' or jsonb_array_length(p_items)=0 then raise exception 'Your order is empty.'; end if;
 if length(trim(p_customer_name))<2 or length(trim(p_phone))<7 then raise exception 'Please provide your name and a valid phone number.'; end if;
 if p_order_type not in ('delivery','pickup','dine_in') then raise exception 'Invalid order type.'; end if;
 if p_order_type='delivery' then
  if p_delivery_lat is null or p_delivery_lng is null or length(trim(coalesce(p_delivery_address,'')))<5 then raise exception 'For delivery, share your location and enter your full address.'; end if;
  if p_delivery_lat not between -90 and 90 or p_delivery_lng not between -180 and 180 then raise exception 'Invalid delivery location.'; end if;
  v_distance_km:=6371*acos(least(1,greatest(-1,sin(radians(33.73738))*sin(radians(p_delivery_lat))+cos(radians(33.73738))*cos(radians(p_delivery_lat))*cos(radians(p_delivery_lng-75.15018)))));
  if v_distance_km>5 then raise exception 'This address is outside the current 5 km delivery area. Please call NOSH to confirm options.'; end if;
 end if;
 with requested as(select (x->>'id')::uuid item_id,greatest(1,least(50,(x->>'quantity')::int)) quantity from jsonb_array_elements(p_items) x),
 priced as(select m.id,m.name,m.price,r.quantity from requested r join public.menu_items m on m.id=r.item_id where m.available=true)
 select coalesce(sum(price*quantity),0),coalesce(jsonb_agg(jsonb_build_object('id',id,'name',name,'quantity',quantity,'unit_price',price,'line_total',price*quantity)),'[]'::jsonb) into v_subtotal,v_lines from priced;
 if jsonb_array_length(v_lines)=0 then raise exception 'No currently available menu items were found.'; end if;
 if (select count(*) from jsonb_array_elements(p_items))<>jsonb_array_length(v_lines) then raise exception 'One or more items are no longer available. Refresh the menu.'; end if;
 insert into public.orders(user_id,customer_name,phone,order_type,delivery_address,notes,items,subtotal,total_amount,status,delivery_lat,delivery_lng)
 values(v_uid,trim(p_customer_name),trim(p_phone),p_order_type,coalesce(p_delivery_address,''),coalesce(p_notes,''),v_lines,v_subtotal,v_subtotal,'pending',case when p_order_type='delivery' then p_delivery_lat else null end,case when p_order_type='delivery' then p_delivery_lng else null end)
 returning * into v_order; return v_order;
end; $$;
revoke all on function public.place_nosh_order(text,text,text,text,text,jsonb,double precision,double precision) from public,anon;
grant execute on function public.place_nosh_order(text,text,text,text,text,jsonb,double precision,double precision) to authenticated;
create or replace function private.track_nosh_order(p_order_number bigint,p_tracking_code text)
returns table(order_number bigint,status text,order_type text,created_at timestamptz,updated_at timestamptz,total_amount numeric)
language sql stable security definer set search_path=''
as $$ select o.order_number,o.status,o.order_type,o.created_at,o.updated_at,o.total_amount from public.orders o where o.order_number=p_order_number and o.tracking_code=upper(trim(p_tracking_code)) limit 1; $$;
revoke all on function private.track_nosh_order(bigint,text) from public;
grant execute on function private.track_nosh_order(bigint,text) to anon,authenticated;
drop policy if exists "public can submit table requests" on public.reservations;
create policy "public can submit table requests" on public.reservations for insert to anon with check(user_id is null and length(trim(name))>=2 and length(trim(phone))>=7);
grant insert on public.reservations to anon;
