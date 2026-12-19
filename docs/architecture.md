# SHOP13 — Architecture

Premium animated fashion & lifestyle e-commerce platform for a local retailer.
Flutter (Android, iOS, responsive Web) + Supabase/PostgreSQL.

## Stack (verified 19 Dec 2026)

| Layer | Choice | Version |
|---|---|---|
| Flutter / Dart | stable | 3.50.3 / 3.14.3 |
| State | flutter_riverpod (Notifier API) | ^3.5.0 |
| Routing | go_router (URL-addressable, web refresh-safe) | ^18.2.1 |
| Backend client | supabase_flutter (publishable key) | ^2.18.5 |
| Images | cached_network_image + bundled assets | ^4.1.2 |
| Material | material_ui (standalone package) | ^1.1.0 |

## Folder structure (feature-first)

```
lib/
  main.dart                 bootstrap; Supabase only when keys are provided
  app.dart                  one GoRouter, route table, page transitions
  core/
    config/app_config.dart  --dart-define config, mock-mode detection
    theme/app_theme.dart    design tokens: colour, spacing, radius, motion
    services/               AuthService, PaymentService boundaries
    widgets/                shell, product card, fly-to-cart, packing, common
  features/
    catalog/{domain,data}   models, repository interface, mock + Supabase impls, seed
    shop/shop_state.dart    Riverpod state: department, cart, wishlist, orders, admin
    onboarding/ auth/ home/ listing/ product/ wishlist/ cart/
    checkout/ orders/ profile/ admin/
supabase/
  migrations/               schema + RLS + RPCs (18 tables)
  seed.sql                  departments, categories, products, coupons, banners
docs/
  backend-setup.md          exact Supabase/Auth/OAuth/payment setup steps
  architecture.md           this file
```

## Key decisions

- **Mock-first, honestly labelled.** Without `SUPABASE_URL` +
  `SUPABASE_PUBLISHABLE_KEY` the app runs on a local seed catalogue
  (22 products across Men/Women/Kids) and says so in the UI. Demo OTP is
  shown openly; no fake SMS, Google, or payment success is ever simulated.
- **Repository boundary.** Screens depend on `CatalogRepository` only.
  `MockCatalogRepository` ↔ `SupabaseCatalogRepository` swap happens in
  `main.dart` via a Riverpod override.
- **Department integrity in data, not just UI.** Categories belong to a
  department; a database trigger rejects a product whose category belongs
  to another department. Men→Jackets and Women→Jackets are different rows.
- **Money is integer paise in Dart, `numeric(12,2)` in PostgreSQL.**
  Never floating point.
- **Orders are server-computed.** The `place_order` RPC locks inventory,
  recomputes totals from variant prices, validates coupons, decrements
  stock and writes history atomically. Direct client order inserts are
  rejected by trigger. Admin status changes go through
  `update_order_status` (restocks on cancellation).
- **Security.** RLS on all 18 tables; customers see only their own rows;
  catalogue reads are public for active rows; admin writes require
  `profiles.role = 'admin'` checked server-side. The secret/service key
  never ships in the app.
- **Payments.** Cash on Delivery works in the MVP. UPI/Razorpay sit behind
  `PaymentService` and stay disabled until provider keys + verified
  webhook exist (see backend-setup.md). Payment status can only become
  `paid` from a verified webhook.

## Motion system

- **Fly-to-cart:** the tapped product image folds (scaleX oscillation +
  growing radius), arcs along a quadratic bezier to the cart icon and
  shrinks into it; the badge bounces with an elastic curve.
- **Packing sequence:** a CustomPainter scene — garment folds, drops into
  the box, flaps close, tape seals, shipping label stamps, heart seal.
  Stages map to real checkout steps (stock validation → payment
  authorization → order creation), not a decorative timer.
- Hero product images, staggered card entrances, department
  AnimatedSwitcher, wishlist heart pop, press feedback, skeleton loading,
  animated order-tracking timeline.
- **Reduced motion** is respected everywhere (`MediaQuery.disableAnimations`).
- The onboarding glass blur is one small clipped `BackdropFilter` on the
  bottom panel only — no full-screen blur anywhere else.

## Performance notes

- Lazy lists/grids, `cacheWidth`/`memCacheWidth` image decoding, bundled
  demo images (~2.6 MB total, max 1200px), icon tree-shaking in release.
- Riverpod `select` on hot paths (wishlist hearts) to limit rebuilds.
- Release web build verified locally. 60/120 FPS claims require profiling
  on a real device in profile mode (DevTools Performance view) — not yet
  done; do not claim it until measured.

## Routes

`/` welcome · `/auth` · `/home` · `/shop/:department/:category` ·
`/product/:id` · `/wishlist` · `/cart` · `/checkout` · `/orders` ·
`/orders/:id` · `/profile` · `/admin`


## Design upgrade (19 Dec 2026, after 3/10 review)

- `core/widgets/aurora.dart` — warm gradient-light system: animated
  aurora orbs (radial gradients, no full-screen blur), frosted
  `GlassPanel` (clipped backdrop blur + gradient border), gradient
  buttons with terracotta glow, banner shine sweep, gradient text.
- Glass blur now on: welcome panel (sigma 30), home search bar,
  bottom navigation. Gradient light on: department selector, category
  rings, discount badges, add-to-bag buttons, primary CTAs, section
  headers, auth/home aurora backgrounds.
- `core/widgets/delivery_animation.dart` — living delivery scene on
  order tracking: rider on a scooter with your package rides from
  SHOP13 to home through a sunset street (spinning wheels, parallax
  buildings, drifting clouds, pulsing destination pin). Rider position
  is driven by the order's real status; motion loops while shipped /
  out for delivery and respects reduced-motion settings.
