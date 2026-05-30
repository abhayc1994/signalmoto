-- ============================================
-- SignalMoto Database Schema for Supabase
-- Paste this into Supabase SQL Editor and run.
-- ============================================

-- ---------- TABLES ----------
create table if not exists categories (
  name text primary key,
  position int default 0
);

create table if not exists brands (
  name text primary key,
  position int default 0
);

create table if not exists products (
  id bigserial primary key,
  name text not null,
  price numeric(10,2) not null check (price >= 0),
  category text references categories(name) on delete set null,
  brand text references brands(name) on delete set null,
  model text default '',
  description text default '',
  images jsonb default '[]'::jsonb,
  created_at timestamptz default now()
);

create table if not exists orders (
  id bigserial primary key,
  customer_name text not null,
  customer_email text not null,
  customer_address text not null,
  total numeric(10,2) not null,
  status text default 'Pending' check (status in ('Pending','Shipped','Delivered','Cancelled')),
  created_at timestamptz default now()
);

create table if not exists order_items (
  id bigserial primary key,
  order_id bigint references orders(id) on delete cascade,
  product_id bigint,
  name text,
  price numeric(10,2),
  qty int
);

-- Mark which auth users are admins by email
create table if not exists admin_emails (
  email text primary key
);

-- Helper: is the current user an admin?
create or replace function is_admin() returns boolean
language sql stable security definer set search_path = public as $$
  select exists (
    select 1 from admin_emails
    where email = auth.jwt() ->> 'email'
  );
$$;

-- ---------- ROW-LEVEL SECURITY ----------
alter table categories enable row level security;
alter table brands enable row level security;
alter table products enable row level security;
alter table orders enable row level security;
alter table order_items enable row level security;
alter table admin_emails enable row level security;

-- Public can READ products/categories/brands
drop policy if exists p_read_products on products;
create policy p_read_products on products for select using (true);
drop policy if exists p_read_categories on categories;
create policy p_read_categories on categories for select using (true);
drop policy if exists p_read_brands on brands;
create policy p_read_brands on brands for select using (true);

-- Only admins can modify products / categories / brands
drop policy if exists p_write_products on products;
create policy p_write_products on products for all using (is_admin()) with check (is_admin());
drop policy if exists p_write_categories on categories;
create policy p_write_categories on categories for all using (is_admin()) with check (is_admin());
drop policy if exists p_write_brands on brands;
create policy p_write_brands on brands for all using (is_admin()) with check (is_admin());

-- Anyone can CREATE an order (place an order). Only admins can view/update/delete.
drop policy if exists p_insert_orders on orders;
create policy p_insert_orders on orders for insert with check (true);
drop policy if exists p_admin_orders on orders;
create policy p_admin_orders on orders for select using (is_admin());
drop policy if exists p_update_orders on orders;
create policy p_update_orders on orders for update using (is_admin()) with check (is_admin());
drop policy if exists p_delete_orders on orders;
create policy p_delete_orders on orders for delete using (is_admin());

drop policy if exists p_insert_oi on order_items;
create policy p_insert_oi on order_items for insert with check (true);
drop policy if exists p_admin_oi on order_items;
create policy p_admin_oi on order_items for select using (is_admin());

-- admin_emails is admin-only
drop policy if exists p_admin_admins on admin_emails;
create policy p_admin_admins on admin_emails for all using (is_admin()) with check (is_admin());

-- ---------- SEED DATA ----------
insert into categories (name, position) values
  ('Front Blinkers', 1), ('Rear Blinkers', 2), ('Full Sets', 3),
  ('Sequential', 4), ('Bullet Style', 5), ('Stalk Style', 6),
  ('Flush Mount', 7), ('Integrated Tail', 8)
on conflict (name) do nothing;

insert into brands (name, position) values
  ('Yamaha', 1), ('Honda', 2), ('Kawasaki', 3), ('Suzuki', 4),
  ('Harley-Davidson', 5), ('Ducati', 6), ('BMW Motorrad', 7),
  ('KTM', 8), ('Triumph', 9), ('Royal Enfield', 10), ('Universal', 11)
on conflict (name) do nothing;

insert into products (name, price, category, brand, model, description, images) values
('Amber Bullet Front Blinkers (Pair)', 39.99, 'Front Blinkers', 'Yamaha', 'MT-07 / MT-09 / R6', 'Chrome bullet-style front turn signals with amber LED. Plug-and-play harness. DOT compliant.', '["https://images.unsplash.com/photo-1558981806-ec527fa84c39?w=800&auto=format&fit=crop","https://images.unsplash.com/photo-1568772585407-9361f9bf3a87?w=800&auto=format&fit=crop"]'::jsonb),
('Sequential Flow LED Set', 89.99, 'Sequential', 'Honda', 'CBR 600RR / 1000RR', 'Smoked lens 4-piece set with sequential flowing turn signals. Built-in resistor.', '["https://images.unsplash.com/photo-1568772585407-9361f9bf3a87?w=800&auto=format&fit=crop","https://images.unsplash.com/photo-1558981806-ec527fa84c39?w=800&auto=format&fit=crop"]'::jsonb),
('Mini Stalk LED Indicators', 24.99, 'Stalk Style', 'Kawasaki', 'Ninja 400 / Z650 / Z900', 'Compact M10 stalk indicators, weatherproof, 12 high-output LEDs each.', '["https://images.unsplash.com/photo-1449426468159-d96dbf08f19f?w=800&auto=format&fit=crop"]'::jsonb),
('Chrome Cruiser Bullets', 54.99, 'Bullet Style', 'Harley-Davidson', 'Sportster / Iron 883 / Forty-Eight', 'Classic chrome bullet blinkers. Pair with mounting brackets included.', '["https://images.unsplash.com/photo-1571068316344-75bc76f77890?w=800&auto=format&fit=crop"]'::jsonb),
('Flush Mount LED Blinkers', 44.99, 'Flush Mount', 'Ducati', 'Panigale V2 / V4', 'Low-profile flush mount blinkers, smoked lens. Race-inspired clean look.', '["https://images.unsplash.com/photo-1568772585407-9361f9bf3a87?w=800&auto=format&fit=crop"]'::jsonb),
('Adventure Bike Front Blinkers', 49.99, 'Front Blinkers', 'BMW Motorrad', 'R 1250 GS / F 850 GS', 'Heavy-duty turn signals for adventure touring. Vibration-resistant.', '["https://images.unsplash.com/photo-1502744688674-c619d1586c9e?w=800&auto=format&fit=crop"]'::jsonb),
('KTM Duke Rear Blinker Pair', 32.99, 'Rear Blinkers', 'KTM', 'Duke 390 / 790 / 890', 'OEM-style rear turn signals with smoked lens.', '["https://images.unsplash.com/photo-1571068316344-75bc76f77890?w=800&auto=format&fit=crop"]'::jsonb),
('Integrated Tail Light + Blinker', 119.99, 'Integrated Tail', 'Suzuki', 'GSX-R 600 / 750 / 1000', 'All-in-one integrated tail with built-in turn signals. Cleans up the rear end.', '["https://images.unsplash.com/photo-1502744688674-c619d1586c9e?w=800&auto=format&fit=crop"]'::jsonb),
('Triumph Bonneville Classic Blinkers', 64.99, 'Bullet Style', 'Triumph', 'Bonneville T100 / T120', 'Vintage-style chrome blinkers matching Bonneville aesthetics. Pair.', '["https://images.unsplash.com/photo-1558981806-ec527fa84c39?w=800&auto=format&fit=crop"]'::jsonb),
('Royal Enfield OEM-Spec Blinkers', 28.99, 'Rear Blinkers', 'Royal Enfield', 'Classic 350 / Meteor / Himalayan', 'Direct fit replacement blinkers, OEM-spec quality.', '["https://images.unsplash.com/photo-1571068316344-75bc76f77890?w=800&auto=format&fit=crop"]'::jsonb),
('Universal LED Mini Blinkers (Pair)', 18.99, 'Front Blinkers', 'Universal', 'Fits most bikes (M10 thread)', 'Budget-friendly universal LED mini blinkers. Sold as a pair.', '["https://images.unsplash.com/photo-1449426468159-d96dbf08f19f?w=800&auto=format&fit=crop"]'::jsonb),
('Complete 4-Piece Sport Bike Set', 99.99, 'Full Sets', 'Yamaha', 'R3 / R6 / R1', 'Front + rear blinker pairs. Smoked lens, sequential mode option.', '["https://images.unsplash.com/photo-1568772585407-9361f9bf3a87?w=800&auto=format&fit=crop"]'::jsonb)
on conflict do nothing;
