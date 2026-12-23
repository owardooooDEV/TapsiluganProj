-- =============================================================================
-- Tapsihan POS - initial schema (single shop, shared login, always online)
-- Apply with the Supabase CLI (`supabase db push`) or paste into the SQL editor.
-- =============================================================================

-- ---------------------------------------------------------------------------
-- Enums (values match the Dart enums in lib/data/models)
-- ---------------------------------------------------------------------------
create type public.meal_category as enum ('silog', 'noodles', 'rice_meals', 'extras');
create type public.stock_unit as enum ('pcs', 'kg', 'servings');
create type public.payment_method as enum ('cash', 'gcash');
create type public.inventory_tx_type as enum ('order_deduction', 'manual_adjustment');

-- ---------------------------------------------------------------------------
-- Catalog
-- ---------------------------------------------------------------------------
create table public.inventory_items (
  id                  text primary key,                 -- slug, e.g. 'beef_tapa'
  name                text not null,
  unit                public.stock_unit not null,
  quantity            numeric(12,3) not null default 0 check (quantity >= 0),
  low_stock_threshold numeric(12,3) not null default 0 check (low_stock_threshold >= 0),
  cost_per_unit       numeric(10,2) check (cost_per_unit is null or cost_per_unit >= 0),
  archived_at         timestamptz,                      -- "Delete Item" = archive
  created_at          timestamptz not null default now()
);

create table public.meals (
  id          text primary key,                         -- slug, e.g. 'tapsilog'
  name        text not null,
  price       numeric(10,2) not null check (price > 0),
  category    public.meal_category not null,
  photo_path  text,                                     -- asset path or storage path
  sold_out    boolean not null default false,           -- manual "Sold out" switch
  sort_order  int not null default 0,
  archived_at timestamptz,                              -- "Delete Meal" = archive
  created_at  timestamptz not null default now()
);

create table public.meal_ingredients (
  meal_id           text not null references public.meals(id) on delete cascade,
  inventory_item_id text not null references public.inventory_items(id) on delete restrict,
  qty_per_meal      numeric(12,3) not null check (qty_per_meal > 0),
  primary key (meal_id, inventory_item_id)
);

-- ---------------------------------------------------------------------------
-- Orders (totals are derived from lines, never stored)
-- ---------------------------------------------------------------------------
create sequence public.order_number_seq start 101;

create table public.orders (
  id              uuid primary key default gen_random_uuid(),
  order_number    int not null unique default nextval('public.order_number_seq'),
  created_at      timestamptz not null default now(),
  amount_received numeric(10,2),
  change_given    numeric(10,2)
);
create index orders_created_at_idx on public.orders (created_at desc);

create table public.order_items (
  order_id   uuid not null references public.orders(id) on delete cascade,
  meal_id    text not null references public.meals(id) on delete restrict,
  meal_name  text not null,                             -- snapshot
  unit_price numeric(10,2) not null,                    -- snapshot
  unit_cost  numeric(10,2) not null default 0,          -- snapshot (0 when cost not set)
  quantity   int not null check (quantity > 0),
  primary key (order_id, meal_id)
);

-- Positive amount = payment, negative amount = refund.
create table public.order_payments (
  id              uuid primary key default gen_random_uuid(),
  order_id        uuid not null references public.orders(id) on delete cascade,
  method          public.payment_method not null,
  amount          numeric(10,2) not null check (amount <> 0),
  gcash_reference text,
  created_at      timestamptz not null default now()
);
create index order_payments_order_idx on public.order_payments (order_id);

create table public.order_edit_log (
  id          uuid primary key default gen_random_uuid(),
  order_id    uuid not null references public.orders(id) on delete cascade,
  description text not null,
  created_at  timestamptz not null default now()
);
create index order_edit_log_order_idx on public.order_edit_log (order_id);

-- ---------------------------------------------------------------------------
-- Stock log
-- ---------------------------------------------------------------------------
create table public.inventory_transactions (
  id                uuid primary key default gen_random_uuid(),
  created_at        timestamptz not null default now(),
  inventory_item_id text not null references public.inventory_items(id) on delete restrict,
  item_name         text not null,                      -- snapshot
  unit              public.stock_unit not null,         -- snapshot
  delta             numeric(12,3) not null,
  previous_quantity numeric(12,3) not null,
  new_quantity      numeric(12,3) not null,
  type              public.inventory_tx_type not null,
  order_id          uuid references public.orders(id) on delete set null,
  note              text
);
create index inventory_tx_created_idx on public.inventory_transactions (created_at desc);

create table public.app_settings (
  key   text primary key,                               -- e.g. 'gcash_qr_path'
  value text
);

-- ---------------------------------------------------------------------------
-- Derived totals
-- ---------------------------------------------------------------------------
create view public.order_totals with (security_invoker = true) as
select
  o.id as order_id,
  coalesce(sum(oi.unit_price * oi.quantity), 0)::numeric(12,2) as total_amount,
  coalesce(sum(oi.unit_cost  * oi.quantity), 0)::numeric(12,2) as total_cost,
  (select coalesce(sum(p.amount), 0) from public.order_payments p where p.order_id = o.id)::numeric(12,2) as amount_paid
from public.orders o
left join public.order_items oi on oi.order_id = o.id
group by o.id;

-- ---------------------------------------------------------------------------
-- Helper functions
-- ---------------------------------------------------------------------------
create or replace function public.require_auth() returns void
language plpgsql as $$
begin
  if auth.uid() is null then
    raise exception 'Not signed in' using errcode = '28000';
  end if;
end $$;

-- Ingredient cost of one serving; items with no cost set count as 0.
create or replace function public.meal_unit_cost(p_meal_id text) returns numeric
language sql stable as $$
  select coalesce(sum(mi.qty_per_meal * coalesce(ii.cost_per_unit, 0)), 0)
  from public.meal_ingredients mi
  join public.inventory_items ii on ii.id = mi.inventory_item_id
  where mi.meal_id = p_meal_id;
$$;

-- Deducts (positive quantity_delta) or returns (negative) ingredients for
-- meal quantity changes: [{"meal_id": "...", "quantity_delta": 2}, ...]
-- Stock never goes below 0. One log row per affected inventory item.
create or replace function public.apply_meal_deltas(
  p_order_id uuid, p_deltas jsonb, p_note text
) returns void
language plpgsql security definer set search_path = public as $$
declare
  r      record;
  v_prev numeric;
  v_new  numeric;
begin
  for r in
    select mi.inventory_item_id as item_id,
           sum(mi.qty_per_meal * (d->>'quantity_delta')::numeric) as used
    from jsonb_array_elements(p_deltas) d
    join public.meal_ingredients mi on mi.meal_id = d->>'meal_id'
    group by mi.inventory_item_id
    having sum(mi.qty_per_meal * (d->>'quantity_delta')::numeric) <> 0
  loop
    select quantity into v_prev
    from public.inventory_items where id = r.item_id for update;

    v_new := greatest(v_prev - r.used, 0);
    continue when v_new = v_prev;

    update public.inventory_items set quantity = v_new where id = r.item_id;

    insert into public.inventory_transactions
      (inventory_item_id, item_name, unit, delta, previous_quantity,
       new_quantity, type, order_id, note)
    select ii.id, ii.name, ii.unit, v_new - v_prev, v_prev, v_new,
           'order_deduction', p_order_id, p_note
    from public.inventory_items ii where ii.id = r.item_id;
  end loop;
end $$;

-- ---------------------------------------------------------------------------
-- complete_order: order + lines + payment + stock deduction, all-or-nothing.
-- p_items: [{"meal_id": "tapsilog", "quantity": 2}, ...]  (one entry per meal)
-- Prices and costs come from the database, never from the client.
-- ---------------------------------------------------------------------------
create or replace function public.complete_order(
  p_items           jsonb,
  p_method          public.payment_method,
  p_amount_received numeric default null,
  p_gcash_reference text    default null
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

  insert into public.orders (id) values (v_order_id);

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

-- ---------------------------------------------------------------------------
-- edit_order: replace the item list, adjust stock by the difference, record a
-- balance-due payment or a refund, and append to the edit log.
-- p_payment_amount: positive = balance paid now, negative = refund, null = none.
-- ---------------------------------------------------------------------------
create or replace function public.edit_order(
  p_order_id        uuid,
  p_items           jsonb,
  p_method          public.payment_method default null,
  p_payment_amount  numeric               default null,
  p_gcash_reference text                  default null
) returns void
language plpgsql security definer set search_path = public as $$
declare
  v_deltas jsonb;
  v_desc   text;
  v_bad    int;
begin
  perform public.require_auth();
  perform 1 from public.orders where id = p_order_id for update;
  if not found then raise exception 'Order not found'; end if;

  if p_items is null or jsonb_array_length(p_items) = 0 then
    raise exception 'An order must keep at least one item';
  end if;

  select count(*) into v_bad
  from jsonb_array_elements(p_items) i
  left join public.meals m on m.id = i->>'meal_id'
  where m.id is null or coalesce((i->>'quantity')::int, 0) <= 0;
  if v_bad > 0 then raise exception 'Order contains an unknown or zero-quantity meal'; end if;

  -- What changed, per meal.
  with old_q as (
    select meal_id, quantity from public.order_items where order_id = p_order_id
  ), new_q as (
    select i->>'meal_id' as meal_id, (i->>'quantity')::int as quantity
    from jsonb_array_elements(p_items) i
  ), diff as (
    select coalesce(n.meal_id, o.meal_id) as meal_id,
           coalesce(o.quantity, 0) as old_qty,
           coalesce(n.quantity, 0) as new_qty
    from new_q n full join old_q o on o.meal_id = n.meal_id
  )
  select jsonb_agg(jsonb_build_object('meal_id', d.meal_id,
                                      'quantity_delta', d.new_qty - d.old_qty)),
         string_agg(
           case when d.old_qty = 0 then 'Added '   || m.name || ' ×' || d.new_qty
                when d.new_qty = 0 then 'Removed ' || m.name || ' ×' || d.old_qty
                else 'Changed ' || m.name || ' ×' || d.old_qty || ' → ×' || d.new_qty
           end, '; ')
    into v_deltas, v_desc
  from diff d
  join public.meals m on m.id = d.meal_id
  where d.old_qty <> d.new_qty;

  if v_deltas is not null then
    delete from public.order_items
     where order_id = p_order_id
       and meal_id not in (select i->>'meal_id' from jsonb_array_elements(p_items) i);

    update public.order_items oi
       set quantity = (i->>'quantity')::int
      from jsonb_array_elements(p_items) i
     where oi.order_id = p_order_id and oi.meal_id = i->>'meal_id';

    insert into public.order_items (order_id, meal_id, meal_name, unit_price, unit_cost, quantity)
    select p_order_id, m.id, m.name, m.price, public.meal_unit_cost(m.id), (i->>'quantity')::int
    from jsonb_array_elements(p_items) i
    join public.meals m on m.id = i->>'meal_id'
    where not exists (
      select 1 from public.order_items oi
       where oi.order_id = p_order_id and oi.meal_id = m.id
    );

    perform public.apply_meal_deltas(p_order_id, v_deltas, v_desc);

    insert into public.order_edit_log (order_id, description)
    values (p_order_id, v_desc);
  end if;

  if p_payment_amount is not null and p_payment_amount <> 0 then
    if p_method is null then raise exception 'Payment method is required'; end if;
    insert into public.order_payments (order_id, method, amount, gcash_reference)
    values (p_order_id, p_method, p_payment_amount,
            case when p_method = 'gcash' then nullif(p_gcash_reference, '') end);
  end if;
end $$;

-- ---------------------------------------------------------------------------
-- adjust_stock: manual Add Stock / Reduce with an optional reason.
-- ---------------------------------------------------------------------------
create or replace function public.adjust_stock(
  p_item_id text, p_delta numeric, p_reason text default null
) returns public.inventory_items
language plpgsql security definer set search_path = public as $$
declare
  v_item public.inventory_items;
  v_prev numeric;
  v_new  numeric;
begin
  perform public.require_auth();

  select * into v_item from public.inventory_items where id = p_item_id for update;
  if not found then raise exception 'Inventory item not found'; end if;

  v_prev := v_item.quantity;
  v_new  := greatest(v_prev + p_delta, 0);

  update public.inventory_items set quantity = v_new
   where id = p_item_id returning * into v_item;

  if v_new <> v_prev then
    insert into public.inventory_transactions
      (inventory_item_id, item_name, unit, delta, previous_quantity,
       new_quantity, type, note)
    values (v_item.id, v_item.name, v_item.unit, v_new - v_prev, v_prev, v_new,
            'manual_adjustment', nullif(p_reason, ''));
  end if;

  return v_item;
end $$;

-- ---------------------------------------------------------------------------
-- daily_summary: per Manila-local day. Cash/GCash are net of refunds.
-- ---------------------------------------------------------------------------
create or replace function public.daily_summary(p_from date, p_to date)
returns table (
  day         date,
  order_count int,
  sales       numeric,
  cost        numeric,
  profit      numeric,
  cash        numeric,
  gcash       numeric
)
language sql stable as $$
  with o as (
    select id, (created_at at time zone 'Asia/Manila')::date as day
    from public.orders
    where (created_at at time zone 'Asia/Manila')::date between p_from and p_to
  ),
  c as (select day, count(*)::int as order_count from o group by day),
  l as (
    select o.day,
           sum(oi.unit_price * oi.quantity) as sales,
           sum(oi.unit_cost  * oi.quantity) as cost
    from o join public.order_items oi on oi.order_id = o.id
    group by o.day
  ),
  p as (
    select o.day,
           sum(op.amount) filter (where op.method = 'cash')  as cash,
           sum(op.amount) filter (where op.method = 'gcash') as gcash
    from o join public.order_payments op on op.order_id = o.id
    group by o.day
  )
  select c.day,
         c.order_count,
         coalesce(l.sales, 0),
         coalesce(l.cost, 0),
         coalesce(l.sales, 0) - coalesce(l.cost, 0),
         coalesce(p.cash, 0),
         coalesce(p.gcash, 0)
  from c
  left join l using (day)
  left join p using (day)
  order by c.day desc;
$$;

-- ---------------------------------------------------------------------------
-- Row Level Security: signed-in shop account only.
-- Orders, payments, edit log and stock log are READ-ONLY from the app; every
-- write goes through the functions above.
-- ---------------------------------------------------------------------------
alter table public.inventory_items        enable row level security;
alter table public.meals                  enable row level security;
alter table public.meal_ingredients       enable row level security;
alter table public.app_settings           enable row level security;
alter table public.orders                 enable row level security;
alter table public.order_items            enable row level security;
alter table public.order_payments         enable row level security;
alter table public.order_edit_log         enable row level security;
alter table public.inventory_transactions enable row level security;

create policy "shop full access" on public.inventory_items
  for all to authenticated using (true) with check (true);
create policy "shop full access" on public.meals
  for all to authenticated using (true) with check (true);
create policy "shop full access" on public.meal_ingredients
  for all to authenticated using (true) with check (true);
create policy "shop full access" on public.app_settings
  for all to authenticated using (true) with check (true);

create policy "shop read" on public.orders
  for select to authenticated using (true);
create policy "shop read" on public.order_items
  for select to authenticated using (true);
create policy "shop read" on public.order_payments
  for select to authenticated using (true);
create policy "shop read" on public.order_edit_log
  for select to authenticated using (true);
create policy "shop read" on public.inventory_transactions
  for select to authenticated using (true);

-- Function permissions: nothing is callable by anonymous users.
revoke all on function public.require_auth()                                   from public, anon, authenticated;
revoke all on function public.apply_meal_deltas(uuid, jsonb, text)             from public, anon, authenticated;
revoke all on function public.complete_order(jsonb, public.payment_method, numeric, text)       from public, anon;
revoke all on function public.edit_order(uuid, jsonb, public.payment_method, numeric, text)     from public, anon;
revoke all on function public.adjust_stock(text, numeric, text)                from public, anon;
revoke all on function public.daily_summary(date, date)                        from public, anon;
grant execute on function public.complete_order(jsonb, public.payment_method, numeric, text)   to authenticated;
grant execute on function public.edit_order(uuid, jsonb, public.payment_method, numeric, text) to authenticated;
grant execute on function public.adjust_stock(text, numeric, text)             to authenticated;
grant execute on function public.daily_summary(date, date)                     to authenticated;

-- ---------------------------------------------------------------------------
-- Realtime: other tablets refresh when stock, menu, or orders change.
-- ---------------------------------------------------------------------------
alter publication supabase_realtime add table
  public.meals, public.inventory_items, public.orders,
  public.order_items, public.order_payments;

-- ---------------------------------------------------------------------------
-- Storage: meal photos (public read, signed-in write)
-- ---------------------------------------------------------------------------
insert into storage.buckets (id, name, public)
values ('meal-photos', 'meal-photos', true)
on conflict (id) do nothing;

create policy "shop uploads meal photos" on storage.objects
  for insert to authenticated with check (bucket_id = 'meal-photos');
create policy "shop updates meal photos" on storage.objects
  for update to authenticated using (bucket_id = 'meal-photos');
create policy "shop deletes meal photos" on storage.objects
  for delete to authenticated using (bucket_id = 'meal-photos');
