-- SHOP13 seed data (demonstration catalogue, INR).
-- Safe to re-run: deterministic ids + ON CONFLICT DO NOTHING everywhere,
-- except coupons whose validity window is refreshed on re-run.
-- Image values are storage paths inside the 'product-images' / 'banners'
-- buckets (e.g. 'products/men-oversized-hoodie.jpg'). Upload real photos to
-- those paths, or replace the paths -- the app resolves them via Storage.

insert into public.store_settings (id, store_name, delivery_fee, free_delivery_threshold)
values (1, 'SHOP13', 49.00, 999.00)
on conflict (id) do nothing;

-- Departments ----------------------------------------------------------------
insert into public.departments (id, slug, name, description, image_path, sort_order)
values
  (md5('shop13-department-men')::uuid, 'men', 'Men',
   'Jackets, hoodies, shirts and everyday essentials for men.',
   'departments/men.jpg', 1),
  (md5('shop13-department-women')::uuid, 'women', 'Women',
   'Kurtis, dresses, suits, beauty and accessories for women.',
   'departments/women.jpg', 2),
  (md5('shop13-department-kids')::uuid, 'kids', 'Kids',
   'Comfortable clothing and seasonal sets for children.',
   'departments/kids.jpg', 3)
on conflict (slug) do nothing;

-- Categories (slug is unique per department, so 'jackets' exists 3 times) ---
insert into public.categories (id, department_id, slug, name, image_path, sort_order)
select
  md5('shop13-category-' || v.department_slug || '-' || v.slug)::uuid,
  d.id,
  v.slug,
  v.name,
  'categories/' || v.department_slug || '-' || v.slug || '.jpg',
  v.sort_order
from (values
  ('men',   'jackets',     'Jackets',     1),
  ('men',   'hoodies',     'Hoodies',     2),
  ('men',   'shirts',      'Shirts',      3),
  ('men',   't-shirts',    'T-Shirts',    4),
  ('men',   'trousers',    'Trousers',    5),
  ('men',   'jeans',       'Jeans',       6),
  ('men',   'sweatshirts', 'Sweatshirts', 7),
  ('men',   'traditional', 'Traditional', 8),
  ('women', 'jackets',     'Jackets',     1),
  ('women', 'hoodies',     'Hoodies',     2),
  ('women', 'kurtis',      'Kurtis',      3),
  ('women', 'suits',       'Suits',       4),
  ('women', 'dresses',     'Dresses',     5),
  ('women', 'tops',        'Tops',        6),
  ('women', 'sarees',      'Sarees',      7),
  ('women', 'makeup',      'Makeup',      8),
  ('women', 'beauty',      'Beauty',      9),
  ('women', 'accessories', 'Accessories', 10),
  ('kids',  'boys',        'Boys',        1),
  ('kids',  'girls',       'Girls',       2),
  ('kids',  'jackets',     'Jackets',     3),
  ('kids',  'shirts',      'Shirts',      4),
  ('kids',  'sets',        'Sets',        5),
  ('kids',  'seasonal',    'Seasonal',    6)
) as v (department_slug, slug, name, sort_order)
join public.departments d on d.slug = v.department_slug
on conflict (department_id, slug) do nothing;

-- Products -------------------------------------------------------------------
insert into public.products (
  id, department_id, category_id, brand, name, slug, description,
  base_price, compare_at_price, sku, is_featured, rating_avg, rating_count
)
select
  md5('shop13-product-' || v.slug)::uuid,
  d.id,
  c.id,
  v.brand, v.name, v.slug, v.description,
  v.base_price, v.compare_at_price, v.sku, v.is_featured,
  v.rating_avg, v.rating_count
from (values
  ('men', 'hoodies', 'SHOP13 Studio', 'Oversized Hoodie', 'men-oversized-hoodie',
   'Heavyweight brushed fleece hoodie with dropped shoulders and a roomy kangaroo pocket.',
   1499.00, 2199.00, 'S13-M-HOD-001', true, 4.80, 256),
  ('men', 'hoodies', 'SHOP13 Studio', 'Basic Hoodie', 'men-basic-hoodie',
   'Everyday pullover hoodie in soft cotton fleece with ribbed cuffs.',
   999.00, 1499.00, 'S13-M-HOD-002', false, 4.60, 189),
  ('men', 'jackets', 'Northline', 'Street Jacket', 'men-street-jacket',
   'Water-resistant street jacket with matte zips and an insulated lining.',
   2499.00, 3499.00, 'S13-M-JKT-001', true, 4.70, 142),
  ('men', 'shirts', 'Northline', 'Denim Shirt', 'men-denim-shirt',
   'Mid-wash denim shirt with snap buttons and a regular tailored fit.',
   1299.00, 1799.00, 'S13-M-SHT-001', false, 4.50, 98),
  ('men', 't-shirts', 'SHOP13 Basics', 'Casual T-Shirt', 'men-casual-t-shirt',
   'Breathable combed-cotton crew-neck tee for daily wear.',
   599.00, 899.00, 'S13-M-TSH-001', true, 4.40, 421),
  ('men', 'jeans', 'Northline', 'Slim Stretch Jeans', 'men-slim-stretch-jeans',
   'Slim-fit stretch denim with a faded indigo wash.',
   1599.00, 2299.00, 'S13-M-JNS-001', false, 4.60, 167),
  ('women', 'jackets', 'SHOP13 Studio', 'Women''s Winter Jacket', 'women-winter-jacket',
   'Quilted winter jacket with a soft peach lining and stand collar.',
   2799.00, 3999.00, 'S13-W-JKT-001', true, 4.90, 203),
  ('women', 'kurtis', 'Mehfil', 'Premium Kurti', 'women-premium-kurti',
   'Straight-cut kurti with subtle thread embroidery at the neckline.',
   1199.00, 1699.00, 'S13-W-KUR-001', true, 4.80, 312),
  ('women', 'dresses', 'Mehfil', 'Casual Dress', 'women-casual-dress',
   'Flowy midi dress in breathable rayon with side pockets.',
   1699.00, 2399.00, 'S13-W-DRS-001', false, 4.70, 154),
  ('women', 'suits', 'Mehfil', 'Traditional Suit Set', 'women-traditional-suit-set',
   'Three-piece suit set with dupatta, festive border detailing.',
   2999.00, 4499.00, 'S13-W-SUT-001', true, 4.90, 176),
  ('women', 'sarees', 'Mehfil', 'Banarasi Silk Saree', 'women-banarasi-silk-saree',
   'Banarasi-style silk saree with woven zari border and blouse piece.',
   3499.00, 5499.00, 'S13-W-SAR-001', false, 4.80, 89),
  ('women', 'makeup', 'GlowKart', 'Makeup Collection Kit', 'women-makeup-collection-kit',
   'Complete everyday makeup kit: foundation, lipstick, kajal and blush.',
   899.00, 1399.00, 'S13-W-MKP-001', true, 4.50, 540),
  ('women', 'accessories', 'GlowKart', 'Everyday Tote Bag', 'women-everyday-tote-bag',
   'Structured tote with inner zip pocket and magnetic closure.',
   1099.00, 1599.00, 'S13-W-ACC-001', false, 4.60, 121),
  ('kids', 'seasonal', 'Chhota SHOP13', 'Kids'' Hoodie', 'kids-hoodie',
   'Soft fleece hoodie with a cosy lined hood for chilly evenings.',
   799.00, 1199.00, 'S13-K-HOD-001', true, 4.70, 143),
  ('kids', 'jackets', 'Chhota SHOP13', 'Kids'' Winter Jacket', 'kids-winter-jacket',
   'Padded winter jacket with detachable hood and fleece pockets.',
   1399.00, 1999.00, 'S13-K-JKT-001', true, 4.80, 97),
  ('kids', 'sets', 'Chhota SHOP13', 'Kids'' Casual Set', 'kids-casual-set',
   'Two-piece tee and shorts set in breathable cotton.',
   699.00, 999.00, 'S13-K-SET-001', false, 4.50, 210),
  ('kids', 'shirts', 'Chhota SHOP13', 'Kids'' Checked Shirt', 'kids-checked-shirt',
   'Checked flannel shirt with snap buttons, easy to layer.',
   649.00, 949.00, 'S13-K-SHT-001', false, 4.40, 76),
  ('kids', 'girls', 'Chhota SHOP13', 'Girls'' Party Frock', 'kids-girls-party-frock',
   'Twirl-friendly party frock with a satin sash and cotton lining.',
   1199.00, 1799.00, 'S13-K-GRL-001', true, 4.90, 64)
) as v (
  department_slug, category_slug, brand, name, slug, description,
  base_price, compare_at_price, sku, is_featured, rating_avg, rating_count
)
join public.departments d on d.slug = v.department_slug
join public.categories c
  on c.department_id = d.id and c.slug = v.category_slug
on conflict (slug) do nothing;

-- Product images: two storage paths per product (replace with real uploads).
insert into public.product_images (
  id, product_id, storage_path, alt_text, sort_order, is_primary
)
select
  md5('shop13-image-' || p.slug || '-' || n)::uuid,
  p.id,
  'products/' || p.slug || case when n = 1 then '.jpg' else '-' || n || '.jpg' end,
  p.name,
  n,
  n = 1
from public.products p
cross join generate_series(1, 2) as n
where p.sku like 'S13-%'
on conflict (product_id, storage_path) do nothing;

-- Variants: apparel gets S/M/L in two colours; kids get age sizes;
-- makeup/accessories get a single standard variant per colour.
insert into public.product_variants (
  id, product_id, sku, size, colour_name, colour_hex, price_delta
)
select
  md5('shop13-variant-' || p.sku || '-' || v.size || '-' || v.colour_name)::uuid,
  p.id,
  p.sku || '-' || v.size || '-' || upper(left(v.colour_name, 3)),
  case when c.slug in ('makeup', 'beauty', 'accessories') then 'Standard'
       else v.size end,
  v.colour_name,
  v.colour_hex,
  case v.size when 'L' then 100.00 when '9-10Y' then 100.00 else 0.00 end
from public.products p
join public.departments d on d.id = p.department_id
join public.categories c on c.id = p.category_id
cross join (values
  ('S', 'Terracotta', '#D9774E'),
  ('M', 'Terracotta', '#D9774E'),
  ('L', 'Terracotta', '#D9774E'),
  ('S', 'Charcoal',   '#292522'),
  ('M', 'Charcoal',   '#292522'),
  ('L', 'Charcoal',   '#292522'),
  ('5-6Y',  'Peach', '#F8D5BE'),
  ('7-8Y',  'Peach', '#F8D5BE'),
  ('9-10Y', 'Peach', '#F8D5BE'),
  ('5-6Y',  'Sage',  '#9CAF88'),
  ('7-8Y',  'Sage',  '#9CAF88'),
  ('9-10Y', 'Sage',  '#9CAF88')
) as v (size, colour_name, colour_hex)
where p.sku like 'S13-%'
  and (
    (d.slug in ('men', 'women')
      and c.slug not in ('makeup', 'beauty', 'accessories')
      and v.size in ('S', 'M', 'L'))
    or (d.slug = 'kids' and v.size in ('5-6Y', '7-8Y', '9-10Y'))
    or (c.slug in ('makeup', 'beauty', 'accessories')
      and v.size = 'M' and v.colour_name in ('Terracotta', 'Charcoal'))
  )
on conflict (sku) do nothing;

-- Inventory for every seeded variant (deterministic pseudo-stock 12-51).
insert into public.inventory (id, variant_id, quantity, reserved, low_stock_threshold)
select
  md5('shop13-inventory-' || pv.sku)::uuid,
  pv.id,
  12 + (abs(hashtext(pv.sku)) % 40),
  0,
  5
from public.product_variants pv
where pv.sku like 'S13-%'
on conflict (variant_id) do nothing;

-- Banners --------------------------------------------------------------------
insert into public.banners (
  id, title, subtitle, image_path, department_id, sort_order
)
select
  md5('shop13-banner-' || v.title)::uuid,
  v.title, v.subtitle, v.image_path, d.id, v.sort_order
from (values
  ('New Season, Soft Layers', 'Hoodies and jackets from ₹999',
   'banners/men-new-season.jpg', 'men', 1),
  ('Festive Edit', 'Suits, sarees and kurtis for every celebration',
   'banners/women-festive-edit.jpg', 'women', 2),
  ('Little Ones, Big Comfort', 'Kids sets and winter wear from ₹649',
   'banners/kids-comfort.jpg', 'kids', 3)
) as v (title, subtitle, image_path, department_slug, sort_order)
join public.departments d on d.slug = v.department_slug
on conflict (id) do nothing;

-- Coupons --------------------------------------------------------------------
insert into public.coupons (
  id, code, description, discount_type, discount_value,
  min_subtotal, max_discount, starts_at, expires_at, usage_limit
)
values
  (md5('shop13-coupon-WELCOME10')::uuid, 'WELCOME10',
   '10% off your first order, up to ₹300', 'percent', 10.00,
   499.00, 300.00, now(), now() + interval '90 days', 1000),
  (md5('shop13-coupon-FESTIVE15')::uuid, 'FESTIVE15',
   '15% off festive orders above ₹1,499, up to ₹750', 'percent', 15.00,
   1499.00, 750.00, now(), now() + interval '90 days', 500)
on conflict (code) do update
  set starts_at = excluded.starts_at,
      expires_at = excluded.expires_at,
      is_active = true;
