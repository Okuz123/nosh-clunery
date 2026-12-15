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
  -- Customer actions must never be presented as administrator activity.
  if v_actor is null or not public.is_nosh_staff() then
    if TG_OP = 'DELETE' then return OLD; else return NEW; end if;
  end if;

  if TG_OP <> 'INSERT' then v_old := to_jsonb(OLD); end if;
  if TG_OP <> 'DELETE' then v_new := to_jsonb(NEW); end if;
  v_id := coalesce(v_new->>'id', v_old->>'id', v_new->>'order_number', v_old->>'order_number');

  if TG_OP = 'INSERT' then
    select coalesce(array_agg(key order by key), '{}') into v_fields
    from jsonb_object_keys(v_new) as k(key);
  elsif TG_OP = 'DELETE' then
    select coalesce(array_agg(key order by key), '{}') into v_fields
    from jsonb_object_keys(v_old) as k(key);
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
