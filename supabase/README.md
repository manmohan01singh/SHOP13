# SHOP13 — Supabase backend

PostgreSQL schema, Row Level Security, secure order RPCs and demonstration
seed data for the SHOP13 Flutter fashion/lifestyle store. Full provisioning
steps (project creation, Phone OTP, Google OAuth, admin promotion) live in
[`../docs/backend-setup.md`](../docs/backend-setup.md).

## Files

| File | Purpose |
| --- | --- |
| `migrations/202612190001_initial_schema.sql` | Enums, 18 tables, indexes, triggers, RLS policies, `place_order()` / `update_order_status()` RPCs, storage buckets + policies |
| `seed.sql` | Store settings, Men/Women/Kids departments, 24 categories, 18 demo products (INR) with images, variants, inventory, 3 banners, `WELCOME10` / `FESTIVE15` coupons |

Run the migration first, then the seed. The seed is idempotent
(deterministic ids, `ON CONFLICT DO NOTHING`), so it can be re-run safely;
coupon validity windows refresh on re-run.

## Data model

```
departments ──< categories (parent_id = subcategory, same department)
     │                │
     └──────< products ┘  (trigger enforces category.department = product.department)
                  ├──< product_images   (storage paths, one primary)
                  ├──< product_variants (size × colour, price_delta)
                  │         └── inventory (1:1, quantity/reserved)
                  ├──< wishlists >── profiles ──< addresses
                  └──< reviews   >── profiles
profiles ──< carts ──< cart_items >── product_variants
profiles ──< orders ──< order_items (price/name snapshots)
                  └──< order_status_history
coupons, banners, store_settings (singleton row id = 1)
```

Key decisions:

- **Money is `numeric(12,2)` INR everywhere** — never float. Order totals and
  item prices are snapshots, so catalogue price changes never rewrite history.
- **Department-scoped categories**: `categories.slug` is unique *per
  department*, so `jackets` exists separately under Men, Women and Kids, and
  a trigger rejects a product whose category belongs to another department.
- **One active cart per user** and **one default address per user** are
  partial unique indexes, not app conventions.
- **Review aggregates** (`products.rating_avg/rating_count`) are maintained by
  a trigger over approved reviews.

## Security model (RLS on every table)

- **Public (anon + authenticated)** can only `SELECT` active departments,
  categories, products, product images, product variants, in-window banners,
  store settings and approved reviews.
- **Customers** CRUD only their own profile (role changes blocked by the
  `profiles_prevent_role_change` trigger), carts/cart items (via cart
  ownership), wishlist, addresses; they can `SELECT`/`INSERT` their own
  orders and read order items/history through their own orders. There is
  **no customer UPDATE on orders, inventory or prices**, and a trigger
  rejects direct order inserts from the client role so totals can only ever
  come from `place_order()`.
- **Admins** (`profiles.role = 'admin'`, checked by the security-definer
  `is_admin()` helper) manage catalogue, inventory, orders, coupons, banners
  and store settings. Hiding admin UI in Flutter is never the security layer.
- **Coupons and inventory are not publicly readable.** Coupon codes are
  validated inside `place_order()`; stock is checked/decremented there too.
- **Storage**: buckets `product-images` and `banners` are public-read,
  admin-write (policies on `storage.objects`).
- The Flutter app receives only the **publishable (anon) key**. The
  secret/service-role key must never ship in mobile or web code.

## RPCs (the only supported write path for orders)

```dart
// Place an order: validates cart/address ownership, locks inventory,
// recomputes totals from variant prices, applies coupon, decrements stock,
// snapshots items + address, writes history, clears the cart.
final orderId = await supabase.rpc('place_order', params: {
  'p_cart_id': cartId,
  'p_address_id': addressId,
  'p_payment_method': 'cod', // 'cod' | 'upi' | 'razorpay'
  'p_coupon_code': 'WELCOME10', // optional / nullable
});

// Admin only: validates the status transition, restocks on cancellation,
// writes order_status_history.
await supabase.rpc('update_order_status', params: {
  'p_order_id': orderId,
  'p_status': 'packing',
});
```

Order status flow: `placed → confirmed → packing → ready_to_ship → shipped →
out_for_delivery → delivered`, with `cancelled` allowed up to
`ready_to_ship`. `payment_status` starts `pending` for every method; COD is
collected on delivery, and UPI/Razorpay must only be marked `paid` by a
verified server-side webhook (see backend-setup doc) — never by the client.

## Notes / caveats

- This SQL targets Supabase (it references `auth.users` and
  `storage.buckets`/`storage.objects`); it will not run unchanged on a bare
  PostgreSQL instance.
- Seed image values are storage paths such as
  `products/men-oversized-hoodie.jpg`. Upload real photos to those paths in
  the `product-images` bucket or update the rows — nothing else changes.
- A new Supabase Auth user automatically gets a `customer` profile via the
  `on_auth_user_created` trigger. Promoting the first admin is a deliberate
  SQL step documented in `docs/backend-setup.md`.
