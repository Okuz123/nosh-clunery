create or replace function public.place_nosh_order(p_customer_name text,p_phone text,p_order_type text,p_delivery_address text,p_notes text,p_items jsonb) returns public.orders language plpgsql security definer set search_path='' as $$
declare v_uid uuid:=auth.uid(); v_subtotal numeric(10,2); v_lines jsonb; v_order public.orders;
begin
 if v_uid is null then raise exception 'Sign in to place an online order.'; end if;
 if jsonb_typeof(p_items)<>'array' or jsonb_array_length(p_items)=0 then raise exception 'Your order is empty.'; end if;
 if length(trim(p_customer_name))<2 or length(trim(p_phone))<7 then raise exception 'Please provide your name and a valid phone number.'; end if;
 if p_order_type not in ('delivery','pickup','dine_in') then raise exception 'Invalid order type.'; end if;
 with requested as (select (x->>'id')::uuid item_id,greatest(1,least(50,(x->>'quantity')::int)) quantity from jsonb_array_elements(p_items) x), priced as (select m.id,m.name,m.price,r.quantity from requested r join public.menu_items m on m.id=r.item_id where m.available=true)
 select coalesce(sum(price*quantity),0),coalesce(jsonb_agg(jsonb_build_object('id',id,'name',name,'quantity',quantity,'unit_price',price,'line_total',price*quantity)),'[]'::jsonb) into v_subtotal,v_lines from priced;
 if jsonb_array_length(v_lines)=0 then raise exception 'No currently available menu items were found.'; end if;
 if (select count(*) from jsonb_array_elements(p_items))<>jsonb_array_length(v_lines) then raise exception 'One or more items are no longer available. Refresh the menu.'; end if;
 insert into public.orders(user_id,customer_name,phone,order_type,delivery_address,notes,items,subtotal,total_amount,status) values(v_uid,trim(p_customer_name),trim(p_phone),p_order_type,coalesce(p_delivery_address,''),coalesce(p_notes,''),v_lines,v_subtotal,v_subtotal,'pending') returning * into v_order; return v_order;
end; $$;
revoke all on function public.place_nosh_order(text,text,text,text,text,jsonb) from public,anon; grant execute on function public.place_nosh_order(text,text,text,text,text,jsonb) to authenticated; revoke insert on public.orders from authenticated;