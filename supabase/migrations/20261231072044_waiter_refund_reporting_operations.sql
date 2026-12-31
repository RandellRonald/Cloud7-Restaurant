-- Missing POS operations identified from the deployed function inventory.
create or replace function private.create_waiter_order_atomic(p_session_id uuid, p_actor uuid, p_idempotency_key uuid, p_items jsonb)
returns public.orders language plpgsql security definer set search_path = pg_catalog, public, private as $$
declare v_session public.table_dining_sessions%rowtype; v_role text; v_order public.orders%rowtype; v_item jsonb; v_dish public.menu_dishes%rowtype; v_qty integer; v_total integer := 0;
begin
  select * into v_session from public.table_dining_sessions where id=p_session_id and status='open' for update;
  if not found then raise exception using errcode='42501',message='Open dining session required'; end if;
  select role into v_role from public.staff_members where restaurant_id=v_session.restaurant_id and user_id=p_actor;
  if v_role is null or v_role not in ('owner','manager','waiter') then raise exception using errcode='42501',message='Waiter permission required'; end if;
  if p_items is null or jsonb_typeof(p_items)<>'array' or jsonb_array_length(p_items)<1 or jsonb_array_length(p_items)>50 then raise exception using errcode='22023',message='Invalid order items'; end if;
  perform pg_advisory_xact_lock(hashtextextended(p_idempotency_key::text,703));
  if exists(select 1 from public.orders where restaurant_id=v_session.restaurant_id and idempotency_key=p_idempotency_key) then
    select * into v_order from public.orders where restaurant_id=v_session.restaurant_id and idempotency_key=p_idempotency_key;
    return v_order;
  end if;
  for v_item in select value from jsonb_array_elements(p_items) loop
    v_qty := (v_item->>'quantity')::integer;
    if v_qty is null or v_qty<1 or v_qty>50 then raise exception using errcode='22023',message='Invalid quantity'; end if;
    select * into v_dish from public.menu_dishes where id=(v_item->>'dish_id')::uuid and restaurant_id=v_session.restaurant_id and is_available=true and is_published=true;
    if not found then raise exception using errcode='22023',message='Dish unavailable'; end if;
    v_total := v_total + v_dish.price_paise*v_qty;
  end loop;
  insert into public.orders(restaurant_id,table_id,session_id,idempotency_key,status,total_paise,order_source,created_by) values(v_session.restaurant_id,v_session.table_id,p_session_id,p_idempotency_key,'received',v_total,'waiter',p_actor) returning * into v_order;
  for v_item in select value from jsonb_array_elements(p_items) loop
    select * into v_dish from public.menu_dishes where id=(v_item->>'dish_id')::uuid and restaurant_id=v_session.restaurant_id;
    insert into public.order_items(order_id,dish_id,dish_name,unit_price_paise,quantity) values(v_order.id,v_dish.id,v_dish.name,v_dish.price_paise,(v_item->>'quantity')::integer);
  end loop;
  insert into public.order_status_history(order_id,to_status,changed_by) values(v_order.id,'received',p_actor);
  return v_order;
end; $$;

create or replace function private.refund_bill_atomic(p_bill_id uuid,p_actor uuid,p_reason text)
returns public.bills language plpgsql security definer set search_path = pg_catalog, public, private as $$
declare v_bill public.bills%rowtype; v_role text;
begin
  if nullif(trim(p_reason),'') is null then raise exception using errcode='22023',message='Refund reason required'; end if;
  select * into v_bill from public.bills where id=p_bill_id for update;
  if not found or v_bill.status<>'settled' then raise exception using errcode='42501',message='Settled bill required'; end if;
  select role into v_role from public.staff_members where restaurant_id=v_bill.restaurant_id and user_id=p_actor;
  if v_role is null or v_role not in ('owner','manager') then raise exception using errcode='42501',message='Manager authorization required'; end if;
  insert into public.payments(bill_id,method,amount_paise,status,recorded_by) values(p_bill_id,'cash',v_bill.total_paise,'refunded',p_actor);
  update public.bills set status='refunded' where id=p_bill_id returning * into v_bill;
  return v_bill;
end; $$;

create or replace function private.sales_summary(p_restaurant_id uuid,p_from timestamptz,p_to timestamptz)
returns table(sales_day date,bill_count bigint,total_paise bigint)
language sql security definer set search_path = pg_catalog, public, private as $$
  select (b.settled_at at time zone 'UTC')::date, count(*), coalesce(sum(b.total_paise),0)
  from public.bills b where b.restaurant_id=p_restaurant_id and b.status='settled' and b.settled_at>=p_from and b.settled_at<p_to group by 1 order by 1;
$$;

revoke all on function private.create_waiter_order_atomic(uuid,uuid,uuid,jsonb), private.refund_bill_atomic(uuid,uuid,text), private.sales_summary(uuid,timestamptz,timestamptz) from public,anon,authenticated;
grant execute on function private.create_waiter_order_atomic(uuid,uuid,uuid,jsonb), private.refund_bill_atomic(uuid,uuid,text), private.sales_summary(uuid,timestamptz,timestamptz) to service_role;
