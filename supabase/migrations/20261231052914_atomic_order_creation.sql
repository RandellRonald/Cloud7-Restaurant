-- Atomic customer order creation. The backend calls this RPC with its
-- server-side service-role client; browser roles cannot execute it.
create or replace function private.create_order_atomic(
  p_table_token text,
  p_idempotency_key uuid,
  p_items jsonb
) returns public.orders
language plpgsql
security definer
set search_path = pg_catalog, public, private
as $$
declare
  v_table public.restaurant_tables%rowtype;
  v_existing public.orders%rowtype;
  v_order public.orders%rowtype;
  v_item jsonb;
  v_dish public.menu_dishes%rowtype;
  v_quantity integer;
  v_total integer := 0;
  v_requested jsonb;
  v_existing_items jsonb;
begin
  if p_table_token is null or length(p_table_token) < 16 then
    raise exception using errcode = '22023', message = 'Invalid table token';
  end if;
  if p_items is null or jsonb_typeof(p_items) <> 'array' or jsonb_array_length(p_items) < 1 or jsonb_array_length(p_items) > 50 then
    raise exception using errcode = '22023', message = 'Order must contain between 1 and 50 items';
  end if;

  -- Serialize retries for the same key before checking or inserting.
  perform pg_advisory_xact_lock(hashtextextended(p_idempotency_key::text, 701));

  select * into v_table
  from public.restaurant_tables
  where token_hash = encode(extensions.digest(convert_to(p_table_token, 'utf8'), 'sha256'), 'hex')
    and is_active = true
  limit 1;
  if not found then raise exception using errcode = '42501', message = 'Invalid or inactive table token'; end if;

  select * into v_existing from public.orders
  where restaurant_id = v_table.restaurant_id and idempotency_key = p_idempotency_key;
  if found then
    select jsonb_agg(jsonb_build_object('dish_id', dish_id::text, 'quantity', quantity) order by dish_id::text)
      into v_existing_items from public.order_items where order_id = v_existing.id;
    select jsonb_agg(jsonb_build_object('dish_id', item.dish_id::text, 'quantity', item.quantity) order by item.dish_id::text)
      into v_requested from jsonb_to_recordset(p_items) as item(dish_id uuid, quantity integer);
    if v_existing.table_id <> v_table.id or v_existing_items <> v_requested then
      raise exception using errcode = '23505', message = 'Idempotency key was already used for a different order';
    end if;
    return v_existing;
  end if;

  for v_item in select value from jsonb_array_elements(p_items) loop
    v_quantity := (v_item->>'quantity')::integer;
    if v_quantity is null or v_quantity < 1 or v_quantity > 50 then
      raise exception using errcode = '22023', message = 'Invalid item quantity';
    end if;
    select * into v_dish from public.menu_dishes
      where id = (v_item->>'dish_id')::uuid
        and restaurant_id = v_table.restaurant_id
        and is_published = true and is_available = true;
    if not found then raise exception using errcode = '22023', message = 'Dish is unavailable'; end if;
    if v_total > 2147483647 - (v_dish.price_paise * v_quantity) then
      raise exception using errcode = '22003', message = 'Order total exceeds supported range';
    end if;
    v_total := v_total + (v_dish.price_paise * v_quantity);
  end loop;

  insert into public.orders (restaurant_id, table_id, idempotency_key, status, total_paise)
    values (v_table.restaurant_id, v_table.id, p_idempotency_key, 'received', v_total)
    returning * into v_order;

  for v_item in select value from jsonb_array_elements(p_items) loop
    select * into v_dish from public.menu_dishes where id = (v_item->>'dish_id')::uuid and restaurant_id = v_table.restaurant_id;
    insert into public.order_items (order_id, dish_id, dish_name, unit_price_paise, quantity)
      values (v_order.id, v_dish.id, v_dish.name, v_dish.price_paise, (v_item->>'quantity')::integer);
  end loop;
  insert into public.order_status_history (order_id, from_status, to_status)
    values (v_order.id, null, 'received');
  return v_order;
end;
$$;

revoke all on function private.create_order_atomic(text, uuid, jsonb) from public, anon, authenticated;
grant execute on function private.create_order_atomic(text, uuid, jsonb) to service_role;
