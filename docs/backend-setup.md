# SHOP13 backend setup — Supabase

Exact steps to take the backend in `supabase/` from files to a live project.
Nothing here is live until these steps are actually performed with real
credentials: Phone OTP needs an SMS provider account, Google sign-in needs a
Google Cloud OAuth client, and online payments need a payment provider.
Do not claim any of them work before completing their section.

## 1. Create the Supabase project

1. Sign in at <https://supabase.com/dashboard> and choose **New project**.
2. Name it e.g. `shop13`, pick the region closest to the store's customers
   (for India: **Mumbai (ap-south-1)**), and set a strong database password.
   Store that password in a password manager — it is not recoverable later.
3. Wait for provisioning, then note from **Project Settings → API**:
   - **Project URL** — `https://<project-ref>.supabase.co`
   - **Publishable key** (`sb_publishable_…`; older projects call this the
     anon/public key) — safe for the Flutter app, RLS is the protection.
   - **Secret key** (`sb_secret_…`; older name: service-role key) — server
     only. **Never** put it in Flutter code, `--dart-define`, Git, or a
     screenshot. Anyone holding it bypasses RLS completely.

## 2. Run the migration and seed

### Option A — SQL editor (fastest for the first run)

1. Dashboard → **SQL Editor** → **New query**.
2. Paste the full contents of
   `supabase/migrations/202612190001_initial_schema.sql` and **Run**.
   It creates the schema, RLS policies, RPCs and the two storage buckets.
3. New query → paste `supabase/seed.sql` → **Run**. This loads departments,
   categories, 18 demo products, variants, inventory, banners and coupons.
   The seed is idempotent and safe to re-run.

### Option B — Supabase CLI (recommended once the project is real)

```bash
npm install -g supabase        # or: brew install supabase/tap/supabase
supabase login
supabase link --project-ref <project-ref>
supabase db push               # applies supabase/migrations/*.sql in order
psql "$DATABASE_URL" -f supabase/seed.sql   # seed is data, not a migration
```

`DATABASE_URL` is under **Project Settings → Database → Connection string**
(use the session pooler URI). Treat it as a secret.

Verify afterwards in **Table Editor**: 18 tables exist, RLS shows as enabled
on each, and `products` contains the seeded catalogue. In **Storage**, the
`product-images` and `banners` buckets exist and are public.

## 3. Create the store-owner admin

Admin rights come from `profiles.role = 'admin'`; there is no separate admin
login system, and customers cannot promote themselves (a trigger blocks it).

1. Have the owner sign in once through the app (phone OTP or Google, sections
   4–5), **or** create the user manually: Dashboard → **Authentication →
   Users → Add user** (email + password, auto-confirm). Either way the
   `on_auth_user_created` trigger creates their `customer` profile.
2. Promote them in the SQL editor (this runs without an end-user JWT, which
   is exactly what the role-protection trigger allows):

```sql
update public.profiles
set role = 'admin'
where email = 'owner@example.com';   -- the owner's real email
```

   For a phone-only owner, match on `phone = '+91XXXXXXXXXX'` instead.
3. Confirm: `select id, email, phone, role from public.profiles;`
   The owner must sign out and back in before admin policies apply to their
   session in the app.

## 4. Phone OTP (requires a paid SMS provider)

Supabase does not send SMS by itself. Phone auth **will not work** until an
SMS provider is configured and funded:

1. Create an account with a supported provider — **Twilio** (most common),
   MessageBird, Vonage or Textlocal — and obtain the credentials
   (for Twilio: Account SID, Auth Token, and a Messaging Service SID or
   sender number; Indian DLT registration applies for India-origin SMS).
2. Dashboard → **Authentication → Providers → Phone**: enable it, select the
   provider, paste the credentials, and set the OTP message template,
   expiry (e.g. 300 seconds) and length (6 digits).
3. Under **Authentication → Rate Limits**, review SMS limits to control cost
   and abuse. Add test phone numbers with fixed OTPs in the provider
   settings for development so testing does not burn real SMS credits.
4. App flow: `supabase.auth.signInWithOtp(phone: '+91…')`, then
   `supabase.auth.verifyOTP(phone: …, token: …, type: OtpType.sms)`.
   Always send E.164 format (`+91` + 10 digits for India).

Budget note: every OTP is a paid SMS. Keep the resend timer in the app and
the provider rate limits aligned.

## 5. Google sign-in (OAuth)

1. In **Google Cloud Console** → APIs & Services → Credentials, create an
   **OAuth client ID** of type **Web application**.
2. Add the authorized redirect URI exactly:
   `https://<project-ref>.supabase.co/auth/v1/callback`
3. Dashboard → **Authentication → Providers → Google**: enable it and paste
   the Google **Client ID** and **Client Secret**.
4. Dashboard → **Authentication → URL Configuration**:
   - **Site URL**: the production web URL (e.g. `https://shop13.example.com`)
   - **Redirect URLs** (add every environment):
     - `http://localhost:<port>` for Flutter Web development
     - the production web URL (and preview URLs if used)
     - `shop13://login-callback` for Android/iOS deep linking
5. Flutter side: register the `shop13` URL scheme — Android
   `AndroidManifest.xml` intent-filter on the main activity, iOS
   `Info.plist` `CFBundleURLSchemes` — then call
   `supabase.auth.signInWithOAuth(OAuthProvider.google, redirectTo: 'shop13://login-callback')`
   on mobile and the web origin on Flutter Web. Test the full round trip on
   a real device; a redirect that lands on a blank page almost always means
   the URL is missing from step 4.

## 6. Storage buckets and product images

The migration already creates both buckets and their policies:

- `product-images` — public read, admin write. Seed rows reference paths
  like `products/men-oversized-hoodie.jpg`; upload real photos to those exact
  paths (Dashboard → Storage, or the admin dashboard) and the catalogue
  lights up with no code change.
- `banners` — public read, admin write, same pattern
  (`banners/men-new-season.jpg`, etc.).

In Flutter, resolve a path with
`supabase.storage.from('product-images').getPublicUrl(path)`. Keep uploads
compressed (WebP/JPEG, max ~1600px on the long edge) for fast grids.

## 7. App environment variables

Pass configuration at build/run time — never hardcode keys in source:

```bash
flutter run \
  --dart-define=SUPABASE_URL=https://<project-ref>.supabase.co \
  --dart-define=SUPABASE_PUBLISHABLE_KEY=sb_publishable_…
```

```dart
const supabaseUrl = String.fromEnvironment('SUPABASE_URL');
const supabasePublishableKey =
    String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY');
await Supabase.initialize(url: supabaseUrl, publishableKey: supabasePublishableKey);
```

(Depending on the installed `supabase_flutter` version the parameter may be
named `anonKey`; the value is the same publishable key.) When these are
empty, the app must stay in its clearly-labelled mock-data mode. The secret/
service-role key and the database password never appear in the app, in
`--dart-define`, or in the repo.

## 8. Payments: COD now, UPI/Razorpay later

- **Cash on Delivery (MVP)**: `place_order(..., 'cod', ...)` creates the
  order with `payment_status = 'pending'`; the store collects cash on
  delivery and an admin marks it paid. No provider needed.
- **Razorpay / UPI (future)**: do not trust the client to report success.
  The correct shape is: (1) a Supabase **Edge Function** holding the
  Razorpay key secret creates a Razorpay order for the server-computed
  total; (2) the app opens Razorpay Checkout (UPI is one of its methods);
  (3) a second Edge Function verifies the Razorpay **webhook signature**
  with the webhook secret and only then updates
  `orders.payment_status = 'paid'` using the secret key server-side.
  Until that webhook exists, `upi`/`razorpay` orders stay `pending` and
  must not be treated as paid. Inventory is decremented at order placement,
  so add a job to cancel-and-restock unpaid online orders after a timeout
  (e.g. 30 minutes) via `update_order_status(order_id, 'cancelled')`.

## 9. Sanity checklist before calling it live

- [ ] Migration + seed applied; RLS enabled on all 18 tables
- [ ] Anon key can read active products but cannot read `inventory`,
      `coupons`, or another customer's orders (test in SQL editor with
      `set role anon;` / a second test user)
- [ ] Owner promoted to `admin` and can open the dashboard; a customer
      account cannot
- [ ] Phone OTP received on a real handset (provider configured + funded)
- [ ] Google sign-in round trip works on web and a physical Android/iOS device
- [ ] `place_order` with a real cart decrements stock and clears the cart;
      ordering more than stock raises an error and changes nothing
- [ ] Secret key / DB password exist only in the password manager and
      server-side function secrets
