-- SHOP13 initial schema
-- Target: Supabase PostgreSQL (auth + storage schemas are provided by Supabase).
-- Money is always numeric(12,2) INR. Never use floating point for prices/totals.
-- The Flutter app must only ever receive the publishable/anon key. The
-- secret/service-role key belongs exclusively in trusted server environments.

create extension if not exists pgcrypto;

-- ---------------------------------------------------------------------------
-- Enums
-- ---------------------------------------------------------------------------
create type public.user_role as enum ('customer', 'admin');
create type public.order_status as enum (
  'placed', 'confirmed', 'packing', 'ready_to_ship', 'shipped',
  'out_for_delivery', 'delivered', 'cancelled'
);
create type public.payment_method as enum ('cod', 'upi', 'razorpay');
create type public.payment_status as enum ('pending', 'paid', 'failed', 'refunded');
create type public.discount_type as enum ('percent', 'fixed');
create type public.cart_status as enum ('active', 'converted', 'abandoned');

-- ---------------------------------------------------------------------------
-- Shared trigger helpers
-- ---------------------------------------------------------------------------
create or replace function public.set_updated_at()
returns trigger
language plpgsql
set search_path = public, pg_temp
as $$
begin
  new.updated_at := now();
  return new;
end;
$$;

-- ---------------------------------------------------------------------------
-- profiles / store settings
-- ---------------------------------------------------------------------------
create table public.profiles (
  id uuid primary key references auth.users (id) on delete cascade,
  role public.user_role not null default 'customer',
  full_name text,
  phone text unique,
  email text,
  avatar_url text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint profiles_phone_format check (phone is null or phone ~ '^\+[1-9][0-9]{7,14}$'),
  constraint profiles_email_format check (email is null or position('@' in email) > 1)
);

create index profiles_role_idx on public.profiles (role);

create table public.store_settings (
  id integer primary key default 1 check (id = 1),
  store_name text not null default 'SHOP13',
  currency text not null default 'INR' check (currency = 'INR'),
  delivery_fee numeric(12,2) not null default 49.00 check (delivery_fee >= 0),
  free_delivery_threshold numeric(12,2) not null default 999.00
    check (free_delivery_threshold >= 0),
  support_phone text,
  support_email text,
  is_open boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- ---------------------------------------------------------------------------
-- Catalogue taxonomy: department -> category -> (optional subcategory)
-- ---------------------------------------------------------------------------
create table public.departments (
  id uuid primary key default gen_random_uuid(),
  slug text not null unique check (slug ~ '^[a-z0-9]+(-[a-z0-9]+)*$'),
  name text not null,
  description text,
  image_path text,
  sort_order integer not null default 0,
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.categories (
  id uuid primary key default gen_random_uuid(),
  department_id uuid not null references public.departments (id) on delete cascade,
  parent_id uuid references public.categories (id) on delete set null,
  slug text not null check (slug ~ '^[a-z0-9]+(-[a-z0-9]+)*$'),
  name text not null,
  description text,
  image_path text,
  sort_order integer not null default 0,
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint categories_slug_unique_per_department unique (department_id, slug),
  constraint categories_not_own_parent check (parent_id is null or parent_id <> id)
);

create index categories_department_idx
  on public.categories (department_id, is_active, sort_order);
create index categories_parent_idx on public.categories (parent_id);

-- A subcategory must belong to the same department as its parent.
create or replace function public.validate_category_parent()
returns trigger
language plpgsql
set search_path = public, pg_temp
as $$
declare
  v_parent_department uuid;
begin
  if new.parent_id is not null then
    select department_id into v_parent_department
    from public.categories where id = new.parent_id;
    if v_parent_department is distinct from new.department_id then
      raise exception 'Parent category belongs to a different department'
        using errcode = '23514';
    end if;
  end if;
  return new;
end;
$$;

create trigger categories_validate_parent
  before insert or update of department_id, parent_id on public.categories
  for each row execute function public.validate_category_parent();

-- ---------------------------------------------------------------------------
-- Products, images, variants, inventory
-- ---------------------------------------------------------------------------
create table public.products (
  id uuid primary key default gen_random_uuid(),
  department_id uuid not null references public.departments (id) on delete restrict,
  category_id uuid not null references public.categories (id) on delete restrict,
  brand text not null,
  name text not null,
  slug text not null unique check (slug ~ '^[a-z0-9]+(-[a-z0-9]+)*$'),
  description text,
  base_price numeric(12,2) not null check (base_price >= 0),
  compare_at_price numeric(12,2)
    check (compare_at_price is null or compare_at_price >= base_price),
  sku text not null unique,
  is_featured boolean not null default false,
  is_active boolean not null default true,
  rating_avg numeric(3,2) not null default 0 check (rating_avg >= 0 and rating_avg <= 5),
  rating_count integer not null default 0 check (rating_count >= 0),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index products_department_category_idx
  on public.products (department_id, category_id, is_active);
create index products_active_featured_idx
  on public.products (is_active, is_featured, created_at desc);
create index products_price_idx on public.products (base_price) where is_active;

-- A product's category must belong to the product's department. This is what
-- makes Men -> Jackets and Women -> Jackets return different products.
create or replace function public.validate_product_department()
returns trigger
language plpgsql
set search_path = public, pg_temp
as $$
declare
  v_category_department uuid;
begin
  select department_id into v_category_department
  from public.categories where id = new.category_id;
  if v_category_department is distinct from new.department_id then
    raise exception 'Category belongs to a different department'
      using errcode = '23514';
  end if;
  return new;
end;
$$;

create trigger products_validate_department
  before insert or update of department_id, category_id on public.products
  for each row execute function public.validate_product_department();

create table public.product_images (
  id uuid primary key default gen_random_uuid(),
  product_id uuid not null references public.products (id) on delete cascade,
  -- Storage object path inside the product-images bucket, e.g.
  -- 'products/men-oversized-hoodie.jpg'. Full URLs are also tolerated by the
  -- app layer, but paths are preferred so the bucket can move.
  storage_path text not null,
  alt_text text,
  sort_order integer not null default 0,
  is_primary boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint product_images_path_unique_per_product unique (product_id, storage_path)
);

create index product_images_product_idx
  on public.product_images (product_id, sort_order);
create unique index product_images_one_primary_idx
  on public.product_images (product_id) where is_primary;

create table public.product_variants (
  id uuid primary key default gen_random_uuid(),
  product_id uuid not null references public.products (id) on delete cascade,
  sku text not null unique,
  size text,
  colour_name text,
  colour_hex text check (colour_hex is null or colour_hex ~ '^#[0-9A-Fa-f]{6}$'),
  -- Added to products.base_price. May be negative (e.g. smaller size), but
  -- place_order() rejects any variant whose final unit price is negative.
  price_delta numeric(12,2) not null default 0,
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint product_variants_unique_combination
    unique nulls not distinct (product_id, size, colour_name)
);

create index product_variants_product_idx
  on public.product_variants (product_id, is_active);

create table public.inventory (
  id uuid primary key default gen_random_uuid(),
  variant_id uuid not null unique
    references public.product_variants (id) on delete cascade,
  quantity integer not null default 0 check (quantity >= 0),
  reserved integer not null default 0 check (reserved >= 0),
  low_stock_threshold integer not null default 5 check (low_stock_threshold >= 0),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint inventory_reserved_within_quantity check (reserved <= quantity)
);

create index inventory_low_stock_idx
  on public.inventory ((quantity - reserved))
  where quantity - reserved <= low_stock_threshold;

-- ---------------------------------------------------------------------------
-- Customer-owned data: carts, wishlists, addresses
-- ---------------------------------------------------------------------------
create table public.carts (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles (id) on delete cascade,
  status public.cart_status not null default 'active',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index carts_user_idx on public.carts (user_id, status);
create unique index carts_one_active_per_user_idx
  on public.carts (user_id) where status = 'active';

create table public.cart_items (
  id uuid primary key default gen_random_uuid(),
  cart_id uuid not null references public.carts (id) on delete cascade,
  variant_id uuid not null references public.product_variants (id) on delete restrict,
  quantity integer not null default 1 check (quantity > 0 and quantity <= 99),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint cart_items_unique_variant unique (cart_id, variant_id)
);

create index cart_items_cart_idx on public.cart_items (cart_id);

create table public.wishlists (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles (id) on delete cascade,
  product_id uuid not null references public.products (id) on delete cascade,
  created_at timestamptz not null default now(),
  constraint wishlists_unique_user_product unique (user_id, product_id)
);

create index wishlists_user_idx on public.wishlists (user_id, created_at desc);

create table public.addresses (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles (id) on delete cascade,
  label text not null default 'Home',
  full_name text not null,
  phone text not null check (phone ~ '^\+?[1-9][0-9]{7,14}$'),
  line1 text not null,
  line2 text,
  landmark text,
  city text not null,
  state text not null,
  postal_code text not null check (postal_code ~ '^[0-9]{6}$'),
  country text not null default 'India',
  is_default boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index addresses_user_idx on public.addresses (user_id);
create unique index addresses_one_default_per_user_idx
  on public.addresses (user_id) where is_default;

-- ---------------------------------------------------------------------------
-- Coupons (defined before orders so orders can reference them)
-- ---------------------------------------------------------------------------
create table public.coupons (
  id uuid primary key default gen_random_uuid(),
  code text not null unique check (code = upper(code) and length(code) >= 3),
  description text,
  discount_type public.discount_type not null,
  discount_value numeric(12,2) not null check (discount_value > 0),
  min_subtotal numeric(12,2) not null default 0 check (min_subtotal >= 0),
  max_discount numeric(12,2) check (max_discount is null or max_discount > 0),
  starts_at timestamptz,
  expires_at timestamptz,
  usage_limit integer check (usage_limit is null or usage_limit > 0),
  used_count integer not null default 0 check (used_count >= 0),
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint coupons_percent_within_100
    check (discount_type <> 'percent' or discount_value <= 100),
  constraint coupons_valid_window
    check (starts_at is null or expires_at is null or expires_at > starts_at),
  constraint coupons_usage_within_limit
    check (usage_limit is null or used_count <= usage_limit)
);

create index coupons_active_code_idx on public.coupons (code) where is_active;

-- ---------------------------------------------------------------------------
-- Orders. Totals and item prices are snapshots computed server-side by
-- place_order(); later catalogue price changes never rewrite history.
-- ---------------------------------------------------------------------------
create table public.orders (
  id uuid primary key default gen_random_uuid(),
  order_number text not null unique,
  user_id uuid not null references public.profiles (id) on delete restrict,
  address_id uuid references public.addresses (id) on delete set null,
  coupon_id uuid references public.coupons (id) on delete set null,
  status public.order_status not null default 'placed',
  payment_method public.payment_method not null default 'cod',
  payment_status public.payment_status not null default 'pending',
  subtotal numeric(12,2) not null check (subtotal >= 0),
  delivery_fee numeric(12,2) not null default 0 check (delivery_fee >= 0),
  discount numeric(12,2) not null default 0 check (discount >= 0),
  total numeric(12,2) not null check (total >= 0),
  -- Full copy of the delivery address at order time. Editing or deleting the
  -- saved address afterwards must not change where this order was sent.
  address_snapshot jsonb not null,
  customer_name text,
  customer_phone text,
  customer_email text,
  notes text,
  placed_at timestamptz not null default now(),
  delivered_at timestamptz,
  cancelled_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint orders_total_matches_parts
    check (total = subtotal + delivery_fee - discount),
  constraint orders_discount_within_subtotal check (discount <= subtotal)
);

create index orders_user_idx on public.orders (user_id, created_at desc);
create index orders_status_idx on public.orders (status, created_at desc);

create table public.order_items (
  id uuid primary key default gen_random_uuid(),
  order_id uuid not null references public.orders (id) on delete cascade,
  product_id uuid references public.products (id) on delete set null,
  variant_id uuid references public.product_variants (id) on delete set null,
  product_name text not null,
  sku text not null,
  size text,
  colour_name text,
  unit_price numeric(12,2) not null check (unit_price >= 0),
  quantity integer not null check (quantity > 0),
  line_total numeric(12,2) not null check (line_total >= 0),
  created_at timestamptz not null default now(),
  constraint order_items_line_total_matches check (line_total = unit_price * quantity)
);

create index order_items_order_idx on public.order_items (order_id);

create table public.order_status_history (
  id uuid primary key default gen_random_uuid(),
  order_id uuid not null references public.orders (id) on delete cascade,
  status public.order_status not null,
  note text,
  changed_by uuid references public.profiles (id) on delete set null,
  created_at timestamptz not null default now()
);

create index order_status_history_order_idx
  on public.order_status_history (order_id, created_at);

-- ---------------------------------------------------------------------------
-- Banners and reviews
-- ---------------------------------------------------------------------------
create table public.banners (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  subtitle text,
  image_path text not null,
  department_id uuid references public.departments (id) on delete set null,
  category_id uuid references public.categories (id) on delete set null,
  product_id uuid references public.products (id) on delete set null,
  link_url text,
  sort_order integer not null default 0,
  is_active boolean not null default true,
  starts_at timestamptz,
  expires_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint banners_valid_window
    check (starts_at is null or expires_at is null or expires_at > starts_at)
);

create index banners_active_idx on public.banners (is_active, sort_order);

create table public.reviews (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles (id) on delete cascade,
  product_id uuid not null references public.products (id) on delete cascade,
  rating integer not null check (rating >= 1 and rating <= 5),
  title text,
  body text,
  is_approved boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint reviews_unique_user_product unique (user_id, product_id)
);

create index reviews_product_idx
  on public.reviews (product_id, is_approved, created_at desc);

-- Keep products.rating_avg / rating_count in sync with approved reviews.
create or replace function public.refresh_product_rating()
returns trigger
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare
  v_product_id uuid := coalesce(new.product_id, old.product_id);
begin
  update public.products p
  set rating_avg = coalesce((
        select round(avg(r.rating)::numeric, 2)
        from public.reviews r
        where r.product_id = v_product_id and r.is_approved
      ), 0),
      rating_count = (
        select count(*)::integer
        from public.reviews r
        where r.product_id = v_product_id and r.is_approved
      )
  where p.id = v_product_id;
  return coalesce(new, old);
end;
$$;

create trigger reviews_refresh_product_rating
  after insert or update or delete on public.reviews
  for each row execute function public.refresh_product_rating();

-- ---------------------------------------------------------------------------
-- updated_at triggers
-- ---------------------------------------------------------------------------
create trigger profiles_set_updated_at before update on public.profiles
  for each row execute function public.set_updated_at();
create trigger store_settings_set_updated_at before update on public.store_settings
  for each row execute function public.set_updated_at();
create trigger departments_set_updated_at before update on public.departments
  for each row execute function public.set_updated_at();
create trigger categories_set_updated_at before update on public.categories
  for each row execute function public.set_updated_at();
create trigger products_set_updated_at before update on public.products
  for each row execute function public.set_updated_at();
create trigger product_images_set_updated_at before update on public.product_images
  for each row execute function public.set_updated_at();
create trigger product_variants_set_updated_at before update on public.product_variants
  for each row execute function public.set_updated_at();
create trigger inventory_set_updated_at before update on public.inventory
  for each row execute function public.set_updated_at();
create trigger carts_set_updated_at before update on public.carts
  for each row execute function public.set_updated_at();
create trigger cart_items_set_updated_at before update on public.cart_items
  for each row execute function public.set_updated_at();
create trigger addresses_set_updated_at before update on public.addresses
  for each row execute function public.set_updated_at();
create trigger coupons_set_updated_at before update on public.coupons
  for each row execute function public.set_updated_at();
create trigger orders_set_updated_at before update on public.orders
  for each row execute function public.set_updated_at();
create trigger banners_set_updated_at before update on public.banners
  for each row execute function public.set_updated_at();
create trigger reviews_set_updated_at before update on public.reviews
  for each row execute function public.set_updated_at();

-- ---------------------------------------------------------------------------
-- Admin helper + auth profile provisioning
-- ---------------------------------------------------------------------------
-- SECURITY DEFINER so policies can check the caller's role without recursing
-- into profiles RLS. It only ever answers about auth.uid(), never about an
-- arbitrary user id supplied by the client.
create or replace function public.is_admin()
returns boolean
language sql
stable
security definer
set search_path = public, pg_temp
as $$
  select exists (
    select 1 from public.profiles
    where id = auth.uid() and role = 'admin'
  );
$$;

revoke all on function public.is_admin() from public;
grant execute on function public.is_admin() to anon, authenticated;

-- Create a customer profile automatically when a Supabase Auth user appears
-- (phone OTP or Google). Admin promotion is a separate, deliberate SQL step.
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = public, pg_temp
as $$
begin
  insert into public.profiles (id, role, full_name, phone, email, avatar_url)
  values (
    new.id,
    'customer',
    coalesce(new.raw_user_meta_data ->> 'full_name', new.raw_user_meta_data ->> 'name'),
    new.phone,
    new.email,
    new.raw_user_meta_data ->> 'avatar_url'
  )
  on conflict (id) do nothing;
  return new;
end;
$$;

create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();

-- Customers must never promote themselves. RLS alone cannot protect a single
-- column, so this trigger rejects role changes unless the caller is already
-- an admin, or there is no end-user JWT at all (SQL editor / service role,
-- which is how the first admin is promoted -- see docs/backend-setup.md).
create or replace function public.prevent_profile_role_change()
returns trigger
language plpgsql
security definer
set search_path = public, pg_temp
as $$
begin
  if new.role is distinct from old.role
     and auth.uid() is not null
     and not public.is_admin() then
    raise exception 'Only an admin can change a profile role'
      using errcode = '42501';
  end if;
  return new;
end;
$$;

create trigger profiles_prevent_role_change
  before update of role on public.profiles
  for each row execute function public.prevent_profile_role_change();

-- ---------------------------------------------------------------------------
-- Row Level Security: enabled on every table, no exceptions.
-- ---------------------------------------------------------------------------
alter table public.profiles enable row level security;
alter table public.store_settings enable row level security;
alter table public.departments enable row level security;
alter table public.categories enable row level security;
alter table public.products enable row level security;
alter table public.product_images enable row level security;
alter table public.product_variants enable row level security;
alter table public.inventory enable row level security;
alter table public.carts enable row level security;
alter table public.cart_items enable row level security;
alter table public.wishlists enable row level security;
alter table public.addresses enable row level security;
alter table public.coupons enable row level security;
alter table public.orders enable row level security;
alter table public.order_items enable row level security;
alter table public.order_status_history enable row level security;
alter table public.banners enable row level security;
alter table public.reviews enable row level security;

-- Table privileges are the outer gate; RLS policies below are the real rules.
-- Authenticated users get DML privileges broadly because admins are also
-- 'authenticated' -- policies decide who may actually touch which rows.
grant usage on schema public to anon, authenticated;
grant select on public.store_settings, public.departments, public.categories,
  public.products, public.product_images, public.product_variants,
  public.banners, public.reviews to anon, authenticated;
grant select, insert, update, delete on all tables in schema public
  to authenticated;

-- profiles: own row only (role column protected by trigger above); admin all.
create policy profiles_select_own on public.profiles
  for select to authenticated
  using (id = auth.uid() or public.is_admin());
create policy profiles_insert_own on public.profiles
  for insert to authenticated
  with check (id = auth.uid() and role = 'customer');
create policy profiles_update_own on public.profiles
  for update to authenticated
  using (id = auth.uid() or public.is_admin())
  with check (id = auth.uid() or public.is_admin());
create policy profiles_delete_own on public.profiles
  for delete to authenticated
  using (id = auth.uid() or public.is_admin());

-- Public catalogue reads: active rows only. Admin manages everything.
create policy store_settings_public_select on public.store_settings
  for select to anon, authenticated using (true);
create policy store_settings_admin_manage on public.store_settings
  for all to authenticated
  using (public.is_admin()) with check (public.is_admin());

create policy departments_public_select on public.departments
  for select to anon, authenticated using (is_active);
create policy departments_admin_manage on public.departments
  for all to authenticated
  using (public.is_admin()) with check (public.is_admin());

create policy categories_public_select on public.categories
  for select to anon, authenticated
  using (
    is_active and exists (
      select 1 from public.departments d
      where d.id = department_id and d.is_active
    )
  );
create policy categories_admin_manage on public.categories
  for all to authenticated
  using (public.is_admin()) with check (public.is_admin());

create policy products_public_select on public.products
  for select to anon, authenticated using (is_active);
create policy products_admin_manage on public.products
  for all to authenticated
  using (public.is_admin()) with check (public.is_admin());

create policy product_images_public_select on public.product_images
  for select to anon, authenticated
  using (exists (
    select 1 from public.products p
    where p.id = product_id and p.is_active
  ));
create policy product_images_admin_manage on public.product_images
  for all to authenticated
  using (public.is_admin()) with check (public.is_admin());

create policy product_variants_public_select on public.product_variants
  for select to anon, authenticated
  using (
    is_active and exists (
      select 1 from public.products p
      where p.id = product_id and p.is_active
    )
  );
create policy product_variants_admin_manage on public.product_variants
  for all to authenticated
  using (public.is_admin()) with check (public.is_admin());

-- Inventory is never customer-writable and not publicly readable. Stock is
-- validated and decremented only inside place_order(); the admin dashboard
-- reads it through the admin policy.
create policy inventory_admin_manage on public.inventory
  for all to authenticated
  using (public.is_admin()) with check (public.is_admin());

create policy banners_public_select on public.banners
  for select to anon, authenticated
  using (
    is_active
    and (starts_at is null or starts_at <= now())
    and (expires_at is null or expires_at > now())
  );
create policy banners_admin_manage on public.banners
  for all to authenticated
  using (public.is_admin()) with check (public.is_admin());

-- Coupons are admin-only. Customers never list codes; place_order() validates
-- a submitted code server-side.
create policy coupons_admin_manage on public.coupons
  for all to authenticated
  using (public.is_admin()) with check (public.is_admin());

-- Customer-owned rows.
create policy carts_own on public.carts
  for all to authenticated
  using (user_id = auth.uid() or public.is_admin())
  with check (user_id = auth.uid() or public.is_admin());

create policy cart_items_via_own_cart on public.cart_items
  for all to authenticated
  using (
    public.is_admin() or exists (
      select 1 from public.carts c
      where c.id = cart_id and c.user_id = auth.uid()
    )
  )
  with check (
    public.is_admin() or exists (
      select 1 from public.carts c
      where c.id = cart_id and c.user_id = auth.uid()
    )
  );

create policy wishlists_own on public.wishlists
  for all to authenticated
  using (user_id = auth.uid() or public.is_admin())
  with check (user_id = auth.uid() or public.is_admin());

create policy addresses_own on public.addresses
  for all to authenticated
  using (user_id = auth.uid() or public.is_admin())
  with check (user_id = auth.uid() or public.is_admin());

-- Orders: customers read their own and may insert a fresh 'placed' order for
-- themselves, but the app MUST create orders through place_order() so totals
-- and stock are computed server-side. There is deliberately no customer
-- UPDATE/DELETE policy: status changes go through update_order_status().
create policy orders_select_own on public.orders
  for select to authenticated
  using (user_id = auth.uid() or public.is_admin());
create policy orders_insert_own on public.orders
  for insert to authenticated
  with check (
    user_id = auth.uid() and status = 'placed' and payment_status = 'pending'
  );
create policy orders_admin_manage on public.orders
  for all to authenticated
  using (public.is_admin()) with check (public.is_admin());

create policy order_items_select_via_own_order on public.order_items
  for select to authenticated
  using (
    public.is_admin() or exists (
      select 1 from public.orders o
      where o.id = order_id and o.user_id = auth.uid()
    )
  );
create policy order_items_admin_manage on public.order_items
  for all to authenticated
  using (public.is_admin()) with check (public.is_admin());

create policy order_status_history_select_via_own_order
  on public.order_status_history
  for select to authenticated
  using (
    public.is_admin() or exists (
      select 1 from public.orders o
      where o.id = order_id and o.user_id = auth.uid()
    )
  );
create policy order_status_history_admin_manage on public.order_status_history
  for all to authenticated
  using (public.is_admin()) with check (public.is_admin());

-- Reviews: approved reviews are public; authors manage their own.
create policy reviews_public_select on public.reviews
  for select to anon, authenticated using (is_approved);
create policy reviews_insert_own on public.reviews
  for insert to authenticated
  with check (user_id = auth.uid());
create policy reviews_update_own on public.reviews
  for update to authenticated
  using (user_id = auth.uid() or public.is_admin())
  with check (user_id = auth.uid() or public.is_admin());
create policy reviews_delete_own on public.reviews
  for delete to authenticated
  using (user_id = auth.uid() or public.is_admin());

-- The orders INSERT policy above exists for completeness, but a client must
-- never invent its own totals. Direct inserts by the 'authenticated' role
-- are rejected; place_order() runs as the function owner, so legitimate
-- orders pass, and admins may still insert manually.
create or replace function public.prevent_direct_order_insert()
returns trigger
language plpgsql
-- Deliberately NOT security definer: current_user must reflect the caller
-- ('authenticated' for direct inserts, the function owner inside place_order).
set search_path = public, pg_temp
as $$
begin
  if current_user in ('anon', 'authenticated') and not public.is_admin() then
    raise exception 'Orders must be created through place_order()'
      using errcode = '42501';
  end if;
  return new;
end;
$$;

create trigger orders_prevent_direct_insert
  before insert on public.orders
  for each row execute function public.prevent_direct_order_insert();

-- Review authors cannot approve their own review if moderation unapproved it.
create or replace function public.prevent_review_self_approval()
returns trigger
language plpgsql
security definer
set search_path = public, pg_temp
as $$
begin
  if new.is_approved is distinct from old.is_approved
     and auth.uid() is not null
     and not public.is_admin() then
    raise exception 'Only an admin can change review approval'
      using errcode = '42501';
  end if;
  return new;
end;
$$;

create trigger reviews_prevent_self_approval
  before update of is_approved on public.reviews
  for each row execute function public.prevent_review_self_approval();

-- ---------------------------------------------------------------------------
-- place_order(): the only supported way to create an order.
-- Validates ownership, locks inventory, recomputes every total from current
-- variant prices (client-supplied amounts are never trusted), applies a
-- coupon, decrements stock, snapshots items/address, writes history and
-- clears the cart -- all in one transaction. Any failure rolls back fully.
-- ---------------------------------------------------------------------------
create or replace function public.place_order(
  p_cart_id uuid,
  p_address_id uuid,
  p_payment_method text,
  p_coupon_code text default null
)
returns uuid
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare
  v_user_id uuid := auth.uid();
  v_cart public.carts%rowtype;
  v_address public.addresses%rowtype;
  v_coupon public.coupons%rowtype;
  v_item record;
  v_item_count integer := 0;
  v_unit_price numeric(12,2);
  v_subtotal numeric(12,2) := 0;
  v_discount numeric(12,2) := 0;
  v_delivery_fee numeric(12,2) := 49.00;
  v_free_threshold numeric(12,2) := 999.00;
  v_total numeric(12,2);
  v_order_id uuid;
  v_order_number text;
  v_payment_method public.payment_method;
begin
  if v_user_id is null then
    raise exception 'Authentication required' using errcode = '28000';
  end if;

  if p_payment_method not in ('cod', 'upi', 'razorpay') then
    raise exception 'Unsupported payment method: %', p_payment_method
      using errcode = '22023';
  end if;
  v_payment_method := p_payment_method::public.payment_method;

  -- Lock the caller's active cart. Another user's cart is indistinguishable
  -- from a missing one, so existence is never leaked.
  select * into v_cart
  from public.carts
  where id = p_cart_id and user_id = v_user_id and status = 'active'
  for update;
  if not found then
    raise exception 'Active cart not found' using errcode = 'P0002';
  end if;

  select * into v_address
  from public.addresses
  where id = p_address_id and user_id = v_user_id;
  if not found then
    raise exception 'Delivery address not found' using errcode = 'P0002';
  end if;

  select count(*) into v_item_count
  from public.cart_items where cart_id = v_cart.id;
  if v_item_count = 0 then
    raise exception 'Cart is empty' using errcode = 'P0001';
  end if;

  -- Lock every inventory row in a deterministic order to avoid deadlocks
  -- between concurrent checkouts.
  perform 1
  from public.cart_items ci
  join public.inventory inv on inv.variant_id = ci.variant_id
  where ci.cart_id = v_cart.id
  order by ci.variant_id
  for update of inv;

  -- Validate availability and price every line from the database.
  for v_item in
    select ci.variant_id, ci.quantity,
           pv.sku, pv.size, pv.colour_name, pv.price_delta,
           pv.is_active as variant_active,
           p.id as product_id, p.name as product_name, p.base_price,
           p.is_active as product_active,
           inv.quantity as stock_quantity, inv.reserved as stock_reserved
    from public.cart_items ci
    join public.product_variants pv on pv.id = ci.variant_id
    join public.products p on p.id = pv.product_id
    left join public.inventory inv on inv.variant_id = ci.variant_id
    where ci.cart_id = v_cart.id
    order by ci.variant_id
  loop
    if not v_item.product_active or not v_item.variant_active then
      raise exception 'Product is no longer available: %', v_item.product_name
        using errcode = 'P0001';
    end if;
    if v_item.stock_quantity is null
       or (v_item.stock_quantity - v_item.stock_reserved) < v_item.quantity then
      raise exception 'Insufficient stock for % (size %)',
        v_item.product_name, coalesce(v_item.size, 'standard')
        using errcode = 'P0001';
    end if;
    v_unit_price := v_item.base_price + v_item.price_delta;
    if v_unit_price < 0 then
      raise exception 'Invalid price for %', v_item.product_name
        using errcode = 'P0001';
    end if;
    v_subtotal := v_subtotal + (v_unit_price * v_item.quantity);
  end loop;

  -- Optional coupon, validated and consumed server-side.
  if p_coupon_code is not null and length(trim(p_coupon_code)) > 0 then
    select * into v_coupon
    from public.coupons
    where code = upper(trim(p_coupon_code))
    for update;
    if not found
       or not v_coupon.is_active
       or (v_coupon.starts_at is not null and v_coupon.starts_at > now())
       or (v_coupon.expires_at is not null and v_coupon.expires_at <= now())
       or (v_coupon.usage_limit is not null
           and v_coupon.used_count >= v_coupon.usage_limit) then
      raise exception 'Coupon is not valid' using errcode = 'P0001';
    end if;
    if v_subtotal < v_coupon.min_subtotal then
      raise exception 'Coupon requires a minimum subtotal of %',
        v_coupon.min_subtotal using errcode = 'P0001';
    end if;
    if v_coupon.discount_type = 'percent' then
      v_discount := round(v_subtotal * v_coupon.discount_value / 100, 2);
      if v_coupon.max_discount is not null then
        v_discount := least(v_discount, v_coupon.max_discount);
      end if;
    else
      v_discount := v_coupon.discount_value;
    end if;
    v_discount := least(v_discount, v_subtotal);
  end if;

  select delivery_fee, free_delivery_threshold
    into v_delivery_fee, v_free_threshold
  from public.store_settings where id = 1;
  if not found then
    v_delivery_fee := 49.00;
    v_free_threshold := 999.00;
  end if;
  if (v_subtotal - v_discount) >= v_free_threshold then
    v_delivery_fee := 0;
  end if;
  v_total := v_subtotal + v_delivery_fee - v_discount;

  v_order_number := 'S13-' || to_char(now(), 'YYYYMMDD') || '-'
    || upper(substr(replace(gen_random_uuid()::text, '-', ''), 1, 8));

  insert into public.orders (
    order_number, user_id, address_id, coupon_id, status,
    payment_method, payment_status, subtotal, delivery_fee, discount, total,
    address_snapshot, customer_name, customer_phone
  ) values (
    v_order_number, v_user_id, v_address.id, v_coupon.id, 'placed',
    v_payment_method, 'pending', v_subtotal, v_delivery_fee, v_discount, v_total,
    to_jsonb(v_address), v_address.full_name, v_address.phone
  )
  returning id into v_order_id;

  -- Snapshot each line at its checkout price and decrement stock.
  for v_item in
    select ci.variant_id, ci.quantity,
           pv.sku, pv.size, pv.colour_name, pv.price_delta,
           p.id as product_id, p.name as product_name, p.base_price
    from public.cart_items ci
    join public.product_variants pv on pv.id = ci.variant_id
    join public.products p on p.id = pv.product_id
    where ci.cart_id = v_cart.id
    order by ci.variant_id
  loop
    v_unit_price := v_item.base_price + v_item.price_delta;
    insert into public.order_items (
      order_id, product_id, variant_id, product_name, sku, size, colour_name,
      unit_price, quantity, line_total
    ) values (
      v_order_id, v_item.product_id, v_item.variant_id, v_item.product_name,
      v_item.sku, v_item.size, v_item.colour_name,
      v_unit_price, v_item.quantity, v_unit_price * v_item.quantity
    );
    update public.inventory
    set quantity = quantity - v_item.quantity
    where variant_id = v_item.variant_id;
  end loop;

  if v_coupon.id is not null then
    update public.coupons
    set used_count = used_count + 1
    where id = v_coupon.id;
  end if;

  insert into public.order_status_history (order_id, status, note, changed_by)
  values (v_order_id, 'placed', 'Order placed', v_user_id);

  delete from public.cart_items where cart_id = v_cart.id;
  update public.carts set status = 'converted' where id = v_cart.id;

  return v_order_id;
end;
$$;

revoke all on function public.place_order(uuid, uuid, text, text) from public, anon;
grant execute on function public.place_order(uuid, uuid, text, text) to authenticated;

-- ---------------------------------------------------------------------------
-- update_order_status(): admin-only, validates transitions, writes history,
-- restocks inventory when an order is cancelled.
-- ---------------------------------------------------------------------------
create or replace function public.update_order_status(
  p_order_id uuid,
  p_status public.order_status
)
returns uuid
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare
  v_order public.orders%rowtype;
  v_allowed boolean;
begin
  if not public.is_admin() then
    raise exception 'Only an admin can update order status'
      using errcode = '42501';
  end if;

  select * into v_order
  from public.orders where id = p_order_id
  for update;
  if not found then
    raise exception 'Order not found' using errcode = 'P0002';
  end if;

  if v_order.status = p_status then
    return v_order.id;
  end if;

  v_allowed := case v_order.status
    when 'placed' then p_status in ('confirmed', 'cancelled')
    when 'confirmed' then p_status in ('packing', 'cancelled')
    when 'packing' then p_status in ('ready_to_ship', 'cancelled')
    when 'ready_to_ship' then p_status in ('shipped', 'cancelled')
    when 'shipped' then p_status in ('out_for_delivery')
    when 'out_for_delivery' then p_status in ('delivered')
    else false
  end;
  if not v_allowed then
    raise exception 'Invalid order status transition: % -> %',
      v_order.status, p_status using errcode = 'P0001';
  end if;

  if p_status = 'cancelled' then
    update public.inventory inv
    set quantity = inv.quantity + oi.quantity
    from public.order_items oi
    where oi.order_id = v_order.id and oi.variant_id = inv.variant_id;
  end if;

  update public.orders
  set status = p_status,
      delivered_at = case when p_status = 'delivered' then now() else delivered_at end,
      cancelled_at = case when p_status = 'cancelled' then now() else cancelled_at end
  where id = v_order.id;

  insert into public.order_status_history (order_id, status, changed_by)
  values (v_order.id, p_status, auth.uid());

  return v_order.id;
end;
$$;

revoke all on function public.update_order_status(uuid, public.order_status)
  from public, anon;
grant execute on function public.update_order_status(uuid, public.order_status)
  to authenticated;

-- ---------------------------------------------------------------------------
-- Storage buckets: public read, admin write.
-- ---------------------------------------------------------------------------
insert into storage.buckets (id, name, public)
values
  ('product-images', 'product-images', true),
  ('banners', 'banners', true)
on conflict (id) do nothing;

create policy storage_public_read_product_images on storage.objects
  for select to anon, authenticated
  using (bucket_id in ('product-images', 'banners'));

create policy storage_admin_insert_images on storage.objects
  for insert to authenticated
  with check (
    bucket_id in ('product-images', 'banners') and public.is_admin()
  );

create policy storage_admin_update_images on storage.objects
  for update to authenticated
  using (
    bucket_id in ('product-images', 'banners') and public.is_admin()
  )
  with check (
    bucket_id in ('product-images', 'banners') and public.is_admin()
  );

create policy storage_admin_delete_images on storage.objects
  for delete to authenticated
  using (
    bucket_id in ('product-images', 'banners') and public.is_admin()
  );
