-- PROPOSED ONLY: coordinated variant ordering release; requires approval.
-- Apply after 20261231140000_order_item_variant_snapshots.sql in the same
-- controlled release, or combine both files into one reviewed migration.

create or replace function private.create_order_atomic(
  p_table_token text, p_idempotency_key uuid, p_items jsonb
) returns public.orders
language plpgsql security definer set search_path = pg_catalog, public, private
as $$
declare
  v_table public.restaurant_tables%rowtype; v_existing public.orders%rowtype;
  v_order public.orders%rowtype; v_item jsonb; v_dish public.menu_dishes%rowtype;
  v_variant public.menu_dish_variants%rowtype; v_qty integer; v_total integer := 0;
begin
  if p_table_token is null or length(p_table_token)<16 or jsonb_typeof(p_items)<>'array'
     or jsonb_array_length(p_items)<1 or jsonb_array_length(p_items)>50 then
    raise exception using errcode='22023',message='Invalid order request';
  end if;
  perform pg_advisory_xact_lock(hashtextextended(p_idempotency_key::text,701));
  select * into v_table from public.restaurant_tables where token_hash=encode(extensions.digest(convert_to(p_table_token,'utf8'),'sha256'),'hex') and is_active limit 1;
  if not found then raise exception using errcode='42501',message='Invalid or inactive table token'; end if;
  select * into v_existing from public.orders where restaurant_id=v_table.restaurant_id and idempotency_key=p_idempotency_key;
  if found then return v_existing; end if;
  for v_item in select value from jsonb_array_elements(p_items) loop
    v_qty=(v_item->>'quantity')::integer; if v_qty is null or v_qty<1 or v_qty>50 then raise exception using errcode='22023',message='Invalid quantity'; end if;
    select * into v_dish from public.menu_dishes where id=(v_item->>'dish_id')::uuid and restaurant_id=v_table.restaurant_id and is_published and is_available;
    if not found then raise exception using errcode='22023',message='Dish unavailable'; end if;
    if v_item ? 'variant_id' then
      select * into v_variant from public.menu_dish_variants where id=(v_item->>'variant_id')::uuid and dish_id=v_dish.id and restaurant_id=v_table.restaurant_id and is_available;
      if not found then raise exception using errcode='22023',message='Variant unavailable'; end if;
      v_total:=v_total+v_variant.price_paise*v_qty;
    else v_total:=v_total+v_dish.price_paise*v_qty; end if;
  end loop;
  insert into public.orders(restaurant_id,table_id,idempotency_key,status,total_paise) values(v_table.restaurant_id,v_table.id,p_idempotency_key,'received',v_total) returning * into v_order;
  for v_item in select value from jsonb_array_elements(p_items) loop
    select * into v_dish from public.menu_dishes where id=(v_item->>'dish_id')::uuid and restaurant_id=v_table.restaurant_id;
    if v_item ? 'variant_id' then
      select * into v_variant from public.menu_dish_variants where id=(v_item->>'variant_id')::uuid and dish_id=v_dish.id and restaurant_id=v_table.restaurant_id;
      insert into public.order_items(order_id,dish_id,variant_id,variant_name,variant_code,dish_name,unit_price_paise,quantity) values(v_order.id,v_dish.id,v_variant.id,v_variant.display_name,v_variant.variant_code,v_dish.name,v_variant.price_paise,(v_item->>'quantity')::integer);
    else insert into public.order_items(order_id,dish_id,dish_name,unit_price_paise,quantity) values(v_order.id,v_dish.id,v_dish.name,v_dish.price_paise,(v_item->>'quantity')::integer); end if;
  end loop;
  insert into public.order_status_history(order_id,from_status,to_status) values(v_order.id,null,'received'); return v_order;
end; $$;

create or replace function private.create_waiter_order_atomic(p_session_id uuid,p_actor uuid,p_idempotency_key uuid,p_items jsonb)
returns public.orders language plpgsql security definer set search_path=pg_catalog,public,private as $$
declare v_session public.table_dining_sessions%rowtype; v_order public.orders%rowtype; v_dish public.menu_dishes%rowtype; v_variant public.menu_dish_variants%rowtype; v_item jsonb; v_role text; v_qty integer; v_total integer:=0;
begin
 select * into v_session from public.table_dining_sessions where id=p_session_id and status='open' for update; if not found then raise exception using errcode='42501',message='Open dining session required'; end if;
 select role into v_role from public.staff_members where restaurant_id=v_session.restaurant_id and user_id=p_actor; if v_role is null or v_role not in('owner','manager','waiter') then raise exception using errcode='42501',message='Waiter permission required'; end if;
 perform pg_advisory_xact_lock(hashtextextended(p_idempotency_key::text,703)); select * into v_order from public.orders where restaurant_id=v_session.restaurant_id and idempotency_key=p_idempotency_key; if found then return v_order; end if;
 for v_item in select value from jsonb_array_elements(p_items) loop v_qty=(v_item->>'quantity')::integer; select * into v_dish from public.menu_dishes where id=(v_item->>'dish_id')::uuid and restaurant_id=v_session.restaurant_id and is_published and is_available; if not found then raise exception using errcode='22023',message='Dish unavailable'; end if; if v_item ? 'variant_id' then select * into v_variant from public.menu_dish_variants where id=(v_item->>'variant_id')::uuid and dish_id=v_dish.id and restaurant_id=v_session.restaurant_id and is_available; if not found then raise exception using errcode='22023',message='Variant unavailable'; end if; v_total:=v_total+v_variant.price_paise*v_qty; else v_total:=v_total+v_dish.price_paise*v_qty; end if; end loop;
 insert into public.orders(restaurant_id,table_id,session_id,idempotency_key,status,total_paise,order_source,created_by) values(v_session.restaurant_id,v_session.table_id,p_session_id,p_idempotency_key,'received',v_total,'waiter',p_actor) returning * into v_order;
 for v_item in select value from jsonb_array_elements(p_items) loop select * into v_dish from public.menu_dishes where id=(v_item->>'dish_id')::uuid and restaurant_id=v_session.restaurant_id; if v_item ? 'variant_id' then select * into v_variant from public.menu_dish_variants where id=(v_item->>'variant_id')::uuid and dish_id=v_dish.id and restaurant_id=v_session.restaurant_id; insert into public.order_items(order_id,dish_id,variant_id,variant_name,variant_code,dish_name,unit_price_paise,quantity) values(v_order.id,v_dish.id,v_variant.id,v_variant.display_name,v_variant.variant_code,v_dish.name,v_variant.price_paise,(v_item->>'quantity')::integer); else insert into public.order_items(order_id,dish_id,dish_name,unit_price_paise,quantity) values(v_order.id,v_dish.id,v_dish.name,v_dish.price_paise,(v_item->>'quantity')::integer); end if; end loop;
 insert into public.order_status_history(order_id,to_status,changed_by) values(v_order.id,'received',p_actor); return v_order; end; $$;

revoke all on function private.create_order_atomic(text,uuid,jsonb),private.create_waiter_order_atomic(uuid,uuid,uuid,jsonb) from public,anon,authenticated;
grant execute on function private.create_order_atomic(text,uuid,jsonb),private.create_waiter_order_atomic(uuid,uuid,uuid,jsonb) to service_role;
