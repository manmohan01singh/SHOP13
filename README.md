# SHOP13 — Premium Fashion & Lifestyle Store

A premium animated e-commerce platform for a local clothing & lifestyle
retailer, built with **Flutter** (Android, iOS, responsive Web) and
**Supabase/PostgreSQL**.

**Wear the everyday, beautifully.** Men, Women and Kids departments with
context-sensitive categories, a warm cream/terracotta design system, a
signature fly-to-cart folding animation, an order-packing animation, and a
store-owner admin dashboard.

## Quick start (demo mode — no backend needed)

```bash
flutter pub get
flutter run            # or: flutter run -d chrome
```

Demo mode uses a local seed catalogue (22 products), clearly labelled in
the UI. Demo OTP: `123456`. Coupons to try: `WELCOME10`, `FESTIVE15`.

## Run with Supabase backend

1. Create a Supabase project and apply the schema + seed
   (`supabase/migrations/`, `supabase/seed.sql`) — full steps in
   [docs/backend-setup.md](docs/backend-setup.md).
2. Configure Phone OTP (SMS provider) and Google OAuth in Supabase.
3. Run with your project keys:

```bash
flutter run \
  --dart-define=SUPABASE_URL=https://your-ref.supabase.co \
  --dart-define=SUPABASE_PUBLISHABLE_KEY=sb_publishable_...
```

The publishable key is safe to ship (Row Level Security protects data).
**Never** put the secret/service-role key in the app.

## What's inside

- **Customer app:** glass-blur welcome, phone OTP + Google sign-in,
  department home (Men/Women/Kids), dynamic categories, search, filters,
  sorting, product gallery with size/colour/quantity, wishlist, bag with
  coupons, checkout (Cash on Delivery), animated order tracking, profile.
- **Animations:** fly-to-cart folding product, packing-box order sequence,
  hero transitions, staggered entrances, skeleton loading, reduced-motion
  support.
- **Admin dashboard:** overview stats + sales chart, product add/edit/
  archive, order status management, category enable/disable, coupons and
  banners. Demo-labelled until an admin account is connected.
- **Backend:** 18-table PostgreSQL schema, RLS policies, storage buckets,
  secure `place_order` / `update_order_status` RPCs, seed data.

## Testing

```bash
flutter analyze        # clean
flutter test           # unit + widget tests
flutter build web --release --no-web-resources-cdn
```

## Deployment

- **Web:** deploy `build/web` to any static host (Vercel/Netlify/Cloudflare
  Pages). Configure SPA fallback to `index.html` so deep links refresh.
- **Android:** `flutter build appbundle --release` (signing config required).
- **iOS:** `flutter build ipa --release` (Apple Developer account required).

## Docs

- [Architecture](docs/architecture.md)
- [Backend setup](docs/backend-setup.md)
- [Supabase schema notes](supabase/README.md)
- Demo image provenance: `assets/images/PROVENANCE.md`
  (replace with the retailer's own photography before launch)
