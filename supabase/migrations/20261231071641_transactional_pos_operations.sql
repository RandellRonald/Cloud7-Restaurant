-- Transactional POS operations. Backend-only execution; browser roles cannot call these functions.
alter table public.staff_members drop constraint if exists staff_members_role_check;
alter table public.staff_members add constraint staff_members_role_check check (role in ('owner','manager','editor','viewer','waiter','kitchen','cashier'));

create or replace function private.get_or_create_dining_session(
  p_restaurant_id uuid, p_table_id uuid, p_actor uuid, p_source text default 'customer'
) returns public.table_dining_sessions
language plpgsql security definer set search_path = pg_catalog, public, private
as $$
declare v_session public.table_dining_sessions%rowtype; v_role text;
begin
  if p_source not in ('customer','waiter') then raise exception using errcode='22023', message='Invalid order source'; end if;
  if p_source='waiter' then
    select role into v_role from public.staff_members where restaurant_id=p_restaurant_id and user_id=p_actor;
    if v_role is null or v_role not in ('owner','manager','waiter') then raise exception using errcode='42501', message='Waiter permission required'; end if;
  end if;
  perform pg_advisory_xact_lock(hashtextextended(p_table_id::text, 702));
  select * into v_session from public.table_dining_sessions where table_id=p_table_id and status='open' for update;
  if found then return v_session; end if;
  insert into public.table_dining_sessions(restaurant_id,table_id,opened_by) values(p_restaurant_id,p_table_id,p_actor) returning * into v_session;
  return v_session;
end; $$;

create or replace function private.create_bill_atomic(p_session_id uuid, p_actor uuid, p_discount_paise integer default 0, p_tax_paise integer default 0)
returns public.bills language plpgsql security definer set search_path = pg_catalog, public, private as $$
declare v_session public.table_dining_sessions%rowtype; v_bill public.bills%rowtype; v_role text; v_subtotal integer;
begin
  select * into v_session from public.table_dining_sessions where id=p_session_id and status='open' for update;
  if not found then raise exception using errcode='42501', message='Open dining session required'; end if;
  select role into v_role from public.staff_members where restaurant_id=v_session.restaurant_id and user_id=p_actor;
  if v_role is null or v_role not in ('owner','manager','cashier') then raise exception using errcode='42501', message='Cashier permission required'; end if;
  if exists(select 1 from public.bills where session_id=p_session_id) then raise exception using errcode='23505', message='Session already has a bill'; end if;
  select coalesce(sum(oi.subtotal_paise),0) into v_subtotal from public.orders o join public.order_items oi on oi.order_id=o.id where o.session_id=p_session_id and o.status <> 'cancelled';
  if p_discount_paise < 0 or p_discount_paise > v_subtotal or p_tax_paise < 0 then raise exception using errcode='22023', message='Invalid bill amounts'; end if;
  insert into public.bills(restaurant_id,session_id,bill_reference,subtotal_paise,discount_paise,tax_paise,created_by) values(v_session.restaurant_id,p_session_id,'C7-'||upper(substr(replace(gen_random_uuid()::text,'-',''),1,10)),v_subtotal,p_discount_paise,p_tax_paise,p_actor) returning * into v_bill;
  insert into public.bill_items(bill_id,order_item_id,dish_name,unit_price_paise,quantity) select v_bill.id,oi.id,oi.dish_name,oi.unit_price_paise,oi.quantity from public.orders o join public.order_items oi on oi.order_id=o.id where o.session_id=p_session_id and o.status <> 'cancelled';
  return v_bill;
end; $$;

create or replace function private.settle_payment_atomic(p_bill_id uuid, p_actor uuid, p_method text, p_amount_paise integer)
returns public.bills language plpgsql security definer set search_path = pg_catalog, public, private as $$
declare v_bill public.bills%rowtype; v_role text;
begin
  if p_method not in ('cash','upi','card') or p_amount_paise <= 0 then raise exception using errcode='22023', message='Invalid payment'; end if;
  select * into v_bill from public.bills where id=p_bill_id for update;
  if not found or v_bill.status <> 'open' then raise exception using errcode='42501', message='Open bill required'; end if;
  select role into v_role from public.staff_members where restaurant_id=v_bill.restaurant_id and user_id=p_actor;
  if v_role is null or v_role not in ('owner','manager','cashier') then raise exception using errcode='42501', message='Cashier permission required'; end if;
  if p_amount_paise <> v_bill.total_paise then raise exception using errcode='22023', message='Payment must equal bill total'; end if;
  insert into public.payments(bill_id,method,amount_paise,recorded_by) values(p_bill_id,p_method,p_amount_paise,p_actor);
  update public.bills set status='settled', settled_at=now() where id=p_bill_id returning * into v_bill;
  update public.table_dining_sessions set status='closed', closed_at=now(), closed_by=p_actor where id=v_bill.session_id and status='open';
  return v_bill;
end; $$;

revoke all on function private.get_or_create_dining_session(uuid,uuid,uuid,text) from public, anon, authenticated;
revoke all on function private.create_bill_atomic(uuid,uuid,integer,integer) from public, anon, authenticated;
revoke all on function private.settle_payment_atomic(uuid,uuid,text,integer) from public, anon, authenticated;
grant execute on function private.get_or_create_dining_session(uuid,uuid,uuid,text) to service_role;
grant execute on function private.create_bill_atomic(uuid,uuid,integer,integer) to service_role;
grant execute on function private.settle_payment_atomic(uuid,uuid,text,integer) to service_role;
