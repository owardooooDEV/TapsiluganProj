-- Adds Dine-In / Take-Out order type and End-of-Day cash counts table.

create type public.order_type as enum ('dine_in', 'take_out');

alter table public.orders
  add column if not exists order_type public.order_type not null default 'dine_in';

drop function if exists public.complete_order(jsonb, public.payment_method, numeric, text);

create or replace function public.complete_order(
  p_items           jsonb,
  p_method          public.payment_method,
  p_amount_received numeric default null,
  p_gcash_reference text    default null,
  p_order_type      public.order_type default 'dine_in'
) returns uuid
language plpgsql security definer set search_path = public as $$
declare
  v_order_id uuid := gen_random_uuid();
  v_total    numeric;
  v_received numeric;
  v_bad      int;
begin
  perform public.require_auth();

  if p_items is null or jsonb_array_length(p_items) = 0 then
    raise exception 'Order has no items';
  end if;

  select count(*) into v_bad
  from jsonb_array_elements(p_items) i
  left join public.meals m on m.id = i->>'meal_id' and m.archived_at is null
  where m.id is null or coalesce((i->>'quantity')::int, 0) <= 0;
  if v_bad > 0 then
    raise exception 'Order contains an unknown, archived, or zero-quantity meal';
  end if;

  insert into public.orders (id, order_type) values (v_order_id, coalesce(p_order_type, 'dine_in'));

  insert into public.order_items (order_id, meal_id, meal_name, unit_price, unit_cost, quantity)
  select v_order_id, m.id, m.name, m.price, public.meal_unit_cost(m.id), (i->>'quantity')::int
  from jsonb_array_elements(p_items) i
  join public.meals m on m.id = i->>'meal_id';

  select sum(unit_price * quantity) into v_total
  from public.order_items where order_id = v_order_id;

  v_received := coalesce(p_amount_received, v_total);
  if p_method = 'cash' and v_received < v_total then
    raise exception 'Cash received is less than the total';
  end if;

  update public.orders
     set amount_received = v_received,
         change_given    = greatest(v_received - v_total, 0)
   where id = v_order_id;

  insert into public.order_payments (order_id, method, amount, gcash_reference)
  values (v_order_id, p_method, v_total,
          case when p_method = 'gcash' then nullif(p_gcash_reference, '') end);

  perform public.apply_meal_deltas(
    v_order_id,
    (select jsonb_agg(jsonb_build_object('meal_id', i->>'meal_id',
                                         'quantity_delta', (i->>'quantity')::int))
       from jsonb_array_elements(p_items) i),
    (select string_agg(m.name || ' ×' || (i->>'quantity'), ', ')
       from jsonb_array_elements(p_items) i
       join public.meals m on m.id = i->>'meal_id')
  );

  return v_order_id;
end $$;

revoke all on function public.complete_order(jsonb, public.payment_method, numeric, text, public.order_type) from public, anon;
grant execute on function public.complete_order(jsonb, public.payment_method, numeric, text, public.order_type) to authenticated;

create table if not exists public.cash_counts (
  id            uuid primary key default gen_random_uuid(),
  business_day  date not null default ((now() at time zone 'Asia/Manila')::date),
  expected_cash numeric(10,2) not null,
  counted_cash  numeric(10,2) not null,
  difference    numeric(10,2) not null,
  created_at    timestamptz not null default now()
);
create index if not exists cash_counts_day_idx on public.cash_counts (business_day desc, created_at desc);

alter table public.cash_counts enable row level security;
create policy "shop full access" on public.cash_counts
  for all to authenticated using (true) with check (true);
