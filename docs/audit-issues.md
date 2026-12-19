# SHOP13 — Principal Audit: Issue List (evidence-only)

**Date:** 19 Dec 2026, evening IST
**Audited:** Live app https://shop13-two.vercel.app/ (interacted page-by-page: welcome, auth, home Men/Women/Kids, search, listing, filters/sort, product, wishlist, bag, checkout, demo COD order S13-1002 placed, orders, tracking, profile, admin all tabs, bell, hamburger, bottom nav) + code in `~/workspace/shop13` (33 Dart files, 11,430 LOC) + assets + `build/web`.
**Rule followed:** every issue below was observed live in the browser or read in code with file:line evidence. Nothing invented to reach a number. Duplicates across the three passes (live / performance / UX) are merged into one entry; several entries bundle sub-defects, so individual defects exceed the entry count.

**Known gap (counted once, NOT listed as bugs):** mock/demo mode — no live Supabase, real OTP/Google sign-in, SMS, or payment/UPI. Supabase pause-vs-reuse decision still pending with owner.

**Verification limits (honest):**
- Live browser viewport was fixed at **540×1170 portrait** and could not be resized. So true desktop layout and true small-phone width (320–390px) were **not** verified live. Layout findings are at 540px width unless marked code-derived.
- Mobile 390×844 screenshots were taken from the **local build** (`build/web`, headless Chrome): `docs/audit-screenshots/mobile-welcome-loaded.png`, `mobile-welcome-image-not-loaded.png`. Deep links (`/home`, `/cart`, `/profile`, `/admin`, `/wishlist`, `/orders`, `/checkout`) all landed on Welcome in the local build (see P1-17).
- **Version skew:** local code is slightly behind live. Live already has: white bar behind nav removed, "Fashion Store" removed, card blur removed, fly-to-cart restored, nav BackdropFilter removed (commits 1111cea / 34f4a88 / 2177fdf). Those are **not** listed as current issues. Where local code and live behaviour conflict, live wins and the entry says so. One local-only item (welcome BackdropFilter, P1-31) is flagged "verify on live".
- Scroll FPS could not be measured quantitatively in the browser (only intermittent wheel no-ops observed). FPS causes below are code-proven; the owner's phone (scroll 2/10) is the FPS judge.
- `flutter analyze`/tests could not be re-run in this VM (no flutter/dart on PATH).

**Counts: P0 = 25, P1 = 36, P2 = 24. Total 85 merged entries** (100+ individual defects counting bundled sub-items).

---

## P0 — Stability / FPS / broken core flow / trust

**P0-1. Home is one giant non-lazy sliver — zero vertical laziness.**
Evidence: `home_screen.dart:117-125` — entire `_DepartmentContent` (category rail + banner + trust strip + occasion + 4–5 product rails) inside one `SliverToBoxAdapter` + `Column`. CustomScrollView has ~3 slivers; everything builds/lays out on first frame, nothing recycles on scroll. This is the single biggest cause of sticky scroll. Fix: one sliver per section (`SliverToBoxAdapter` per section or `SliverList.builder`), reduce rail `cacheExtent`.

**P0-2. Same product rendered 4 times — 8 products become 19–21 cards.**
Evidence: rails overlap (`home_screen.dart:742,749,755,763-765` New = `isNew||isFeatured`, Trending, Best sellers, Deals = all sorted). Counted from seed flags: Men 19 card instances / 8 unique, Women 21/8, Kids 15/6. Live: same 3–4 products repeat in every rail on every tab. 2.5× image decode, gradients, shadows, text layout for zero benefit; user scrolls past identical cards 4×. Fix: dedupe across rails or cut to 2 rails + grid; cap rail length; "View all" must carry its filter (today all four go to the same unfiltered listing).

**P0-3. Duplicate Hero tags on the same route.**
Evidence: `product_card.dart:53-54` Hero tag `'product-${product.id}'`, and per P0-2 the same product exists 4× on Home. Debug: "multiple heroes share the same tag" assertion; release: flight origin ambiguous, may fly from the wrong card. Fix: Hero on one rail only, rail-id in tag, or drop Hero (fly-to-cart already exists).

**P0-4. Whole-state `ref.watch(shopProvider)` — every small change rebuilds all of Home.**
Evidence: `home_screen.dart:47`, `app_shell.dart:29,297`, cart:30, checkout:51, profile:16, wishlist:15. `ShopState` has no equality (`shop_state.dart:30-90`); every `copyWith` notifies all watchers. Card tap calls `markViewed` (`product_card.dart:36`) → whole Home (19–21 cards) rebuilds before navigation. Wishlist heart, location, department — same. Frame drops exactly at tap/scroll = "hang" feel. Fix: `select()` everywhere (card already does it right, `product_card.dart:30-32` — lift that pattern up); split state into cart/wishlist/user.

**P0-5. Header collapse runs a layout animation during scroll.**
Evidence: `home_screen.dart:70-73` `AnimatedContainer` height 88→0 over 320ms above the scroll viewport — every frame relayouts the whole scroll area; plus `AnimatedSlide`/`AnimatedOpacity` floating buttons (:145-175); scroll listener `setState`s the whole HomeScreen (:29-36). Live: scrolled home loses logo/search/Deliver-to; floating circles overlap discount badges ("-30%" behind bell). Fix: header as overlay (Stack + transform/opacity), never animate height; collapse state in a small isolated widget; sticky compact header with background.

**P0-6. Initial web bundle is heavy, zero code-splitting.**
Evidence: `build/web` 45MB; `main.dart.js` 3,498,036 bytes (~1.1MB gzip); CanvasKit wasm variants ~37MB in folder; `.symbols` files ~8MB also deployed. `grep deferred lib/` = zero. Admin (1,136 LOC), delivery/packing painters, Supabase SDK all in first load. Live: blank white first paint, no splash/branding. Fix: deferred imports for admin + animations; strip symbols from deploy; evaluate `--wasm`/skwasm; load Supabase only when configured; branded splash in `web/index.html`.

**P0-7. Base64 icons baked into JS bundle + `ColorFiltered` saveLayer per icon.**
Evidence: `clothing_icon_data.dart` 168,728 bytes, 27 icons, 168,052 base64 chars inside `main.dart.js`. `clothing_icons.dart:35-67`: every icon = `ClipRRect` + `ColorFiltered` (saveLayer) + `Image.memory` with no `cacheWidth` (220×220 decode for 26–52px display). Home shows ~13 icons (dept 3 + category 6 + occasion 4), each a saveLayer during scroll paint. Fix: asset files or one sprite; bake grayscale version; `cacheWidth: size*2`.

**P0-8. No persistence — refresh loses everything.**
Evidence: `grep SharedPreferences|Hive|persist lib/` = zero. Cart, wishlist, orders, addresses, user, location all in-memory (`shop_state.dart:93-106`, seeded with sample order + demo address). Web refresh/deep-link = empty bag, order gone, sign-in gone. Fix: local persistence for cart/wishlist/address; session restore from Supabase when live.

**P0-9. Admin route unguarded + admin/storefront split-brain.**
Evidence: `app.dart:97` `/admin` → `AdminScreen`, no redirect/role check (also true once Supabase is configured). Live: demo customer reaches full admin via Profile. Admin mutates a separate `adminProvider` copy (`shop_state.dart:248-342`); storefront reads `productsProvider` seed (:14-24) — archive a product, it still sells; change price, customer sees old price. New banner never shows: home takes `firstOrNull` per department (`home_screen.dart:710-712`), admin appends last (`shop_state.dart:340-341`). `AdminNotifier.build()` watches futures, so refresh wipes all edits. Fix: route guard + admin role; single source of truth; admin writes through repository; banner priority field.

**P0-10. Checkout setState-after-dispose crash path.**
Evidence: `checkout_screen.dart:281-372` `_placeOrder` has 5 artificial delays (~3.8s total) and `setState` at :313/330/361/365/367 with no `mounted` checks. Placing overlay does not block AppBar/browser/Android back. Back during placing → crash + half-placed order state (duplicate/confusion). Fix: `if (!mounted) return;` after every await; block back while placing; cut fake delays.

**P0-11. Stock cap bypassable — bag fills, checkout rejects.**
Evidence: `addToCart` has no stock check (`shop_state.dart:119-141`); card `+` (`product_card.dart:264`) and wishlist Add add +1 per tap past stock. Cart tile caps (`cart_screen.dart:201`) but card/wishlist bypass it. Checkout then fails with "just went out of stock" (`checkout_screen.dart:300-310`) — worst possible moment. Fix: cap inside `addToCart`/`updateQuantity` with feedback toast.

**P0-12. Product gallery thumbnails don't change the image. (Live-verified)**
Evidence: `product_screen.dart:185-199` PageView has no `PageController`; thumbnail tap (:239) only updates dots/border. Live: Hoodie 3rd thumbnail selected (border+dot) but main image stayed the beige hoodie; first two thumbnails identical, third is a black T-shirt. Oxford shirt single image, swipe does nothing. Fix: `PageController` + `animateToPage`, sync both ways; remove duplicate/wrong gallery images (m1 gallery includes banner + t-shirt, `seed_data.dart:202-206`).

**P0-13. Bag screen highlights "Orders" in bottom nav; selected icon renders as black disc.**
Evidence: `app.dart:78-82` cart uses `AppShell(index: 3)`; shell routes are `[home, shop, wishlist, orders, profile]` (`app_shell.dart:23-24`), so index 3 = Orders. Live on /cart: Orders icon is a solid black disc with no glyph; "Profile" label truncates to "Profil" at pill edge. `_MobileNav.cartCount` (`app_shell.dart:56-58`) is passed but never rendered — no bag badge in nav. Fix: cart gets no selected tab (or a Bag tab); selected icon keeps white glyph; render badge or drop the param; constrain label widths.

**P0-14. Floating nav hides bottom content on every scroll screen. (Live-verified)**
Evidence: `app_shell.dart:32` `extendBody: true`, floating nav ~86px tall, but bottom padding only ~20px (`wishlist_screen.dart:30`, `profile_screen.dart:20`, `cart_screen.dart:81`). Live: Men/Women/Kids scrolled to "Deals worth grabbing", cards cut behind nav pill, more wheel/drag/PageDown reveals nothing; Profile "Settings"/"Log out" also behind nav. Fix: bottom padding ≥ nav height + safe area on every scroll view, shell-level; test last row fully visible.

**P0-15. Quick-add silently chooses size/colour — and defaults disagree.**
Evidence: card `+`, wishlist Add call `addToCart(product)` → first size/colour (`shop_state.dart:127-129`). Live: wishlist Add put "Size S" in bag with no prompt, while product page preselects M (index 1, `product_screen.dart:56-58`) without telling the user. Colour selection never changes the photo (live: "Denim Blue" selected, photo stayed white/cream tees). Fix: size-picker sheet on quick-add/wishlist; no silent preselect (or label it); per-colour imagery or remove colour options without photos.

**P0-16. Buy Now checks out the whole existing bag, not this item.**
Evidence: `product_screen.dart:131-152` adds to cart then `go('/checkout')` with whatever was already in the bag. User buying one shirt silently orders the old bag too. Fix: isolated buy-now line, or rename to "Add & checkout".

**P0-17. Fake social proof everywhere.**
Evidence: all 22 seed products rated 4.4–4.9, 3,910 total ratings (`seed_data.dart:189-590`); identical two 5★ reviews ("Simran K.", "Arshdeep S.") hard-coded on every product including kids/makeup (`product_screen.dart:576-585`), labelled "verified reviews" (:565); duplicate "4.6" big number + "★4.6". Trust strip claims Free Shipping / Easy Returns / Secure Payment / 24/7 Support (`home_screen.dart:1063-1068`) while checkout is COD-demo; product page promises 2–4 day delivery + 7-day pickup exchange (`product_screen.dart:538-551`). Admin sales chart is hard-coded `[0.42…0.9]` (`admin_screen.dart:262`) under "Today at SHOP13" while stats are all-time; chart has no axis/labels. Fix: hide ratings/reviews until real; only claim policies that exist; chart from real orders or remove.

**P0-18. Duplicate and mismatched product photography; two empty categories.**
Evidence (code + live): `men-hoodie.jpg` is 3 products (m1 hoodie, m7 sweatshirt, w7 women's hoodie) + 3 category tiles; `men-jeans.jpg` = jeans + chino trousers; `women-kurti.jpg` = kurti + suit set; `kids-hoodie.jpg` = hoodie + co-ord set (live: "Sunshine Hoodie" and "Casual Co-ord Set" identical photo, ₹899 vs ₹1,099); `kids-jacket.jpg` byte-identical to `banner-kids.jpg` (md5 `2e7b12f0…`), live photo shows summer shirt+shoes+basketball for "Kids Winter Jacket"; `women-bag.jpg` = `women-handbag.jpg` (same md5); "Oxford shirt" photo is T-shirts on hangers, no collar; "Winter Wrap Coat" photo mostly empty hangers, coat cropped bottom-left. Correct assets `women-hoodie.jpg` (147KB) and `women-bag.jpg` sit unused but bundled. Women Tops and Beauty categories have **zero products** — tapping lands on "No matches found". Category pages often hold 1 product with ~70% empty screen (live: Shirts/Hoodies/Jackets). No people in any photo — that part is correct. Fix: 1 product = own photo, consistent crop/focal point; wire unused assets; hide empty categories.

**P0-19. Kids "Daily Tees" opens the whole Kids collection; bad URLs silently substitute.**
Evidence: `home_screen.dart:801` slug `t-shirts`, but kids category slug is `shirts` (`seed_data.dart:163-168`); `listing_screen.dart:135-140` treats unknown slug as `category == null` → all products, "All" chip selected. Invalid department silently becomes Men (`models.dart:11-14`). Fix: correct slug; unknown slug/dept → not-found state, never silent substitution; add slug validation test.

**P0-20. Loading/error states masquerade as empty; no retry anywhere.**
Evidence: wishlist/cart/checkout use `productsProvider.value ?? []` (`wishlist_screen.dart:16`, `cart_screen.dart:31`, `checkout_screen.dart:52`) — during load/error wishlist says "empty", cart items vanish with ₹0 totals but checkout stays tappable, delivery ₹49 can charge on ₹0 subtotal (`shop_state.dart:325-333`). Home silently drops failed categories/banners (`home_screen.dart:707-712`). Listing/product/home errors have no retry button (`listing_screen.dart:169-173`, `product_screen.dart:37-41`, `home_screen.dart:697-702`). No timeouts on futures. Fix: `AsyncValue.when` everywhere; retry action on every error.

**P0-21. Guest sees someone else's order, address and admin; logout doesn't clear state.**
Evidence: state seeds sample order S13-1001 + "Demo Customer" address (`shop_state.dart:99-117`); profile shows order count/address/admin entry to guests (`profile_screen.dart:94-177`); checkout offers "Use saved Home" pre-login (`checkout_screen.dart:114-141`). Live: after Log out → Browse, Profile "Guest shopper" still shows Orders 2 / Wishlist 1 / In bag 1 / "1 saved · Firozpur". Log out has no confirm. Fix: seed only behind demo flag with visible "Sample" labelling; partition guest vs account data; confirm on logout.

**P0-22. OTP state retained after Change number/resend. (Live-verified)**
Evidence: after wrong code, Change number → Send OTP returned with old digits still in boxes; typing over a filled box did not replace it. Code: resend/change don't clear controllers (`auth_screen.dart:279-322`). Fix: clear OTP controllers on resend/change; select-all-on-focus per box.

**P0-23. Share copies a useless relative path.**
Evidence: `product_screen.dart:331-343` copies `…at SHOP13 (/product/m1)` — not a URL. Live toast claims "Product link copied to clipboard." Fix: full deep link via share sheet.

**P0-24. Delivery price/promise contradictions.**
Evidence: `checkout_screen.dart:185-188` — standard tile shows ₹49 whenever Express is selected, even if the order qualifies for free standard delivery. "Tomorrow" express has no cutoff time/date (:197). Live: checkout Standard "2-4 days" and Help "2-4 days", but order summary/tracking say "Estimated delivery: 3-5 business days". Fix: compute standard price independently; show actual delivery dates; single source of truth for promises.

**P0-25. Product screen state doesn't reset between products.**
Evidence: `product_screen.dart:24-28,56-58` `_size/_colour/_quantity/_imageIndex` mutated with `??=` inside build; no `didUpdateWidget`. Related-product navigation/deep-link can carry a size that doesn't exist on the new product, quantity above stock, imageIndex out of range. Fix: reset in `didUpdateWidget`; no mutation in build.

---

## P1 — Major UX / design / accessibility / architecture

**P1-1. Screen-reader support near-absent.** Only 1 `Semantics` widget in the whole app (`common.dart:102-106`). No labels on card wishlist/add (`product_card.dart:217,262`), collapsed floating buttons (`home_screen.dart:154-170`), department selector + selected state (:543), nav selected state (`app_shell.dart:108`), quantity steppers, gallery dots/thumbnails, rating stars, images (no `semanticLabel`, `common.dart:24-49`), admin switches/dropdowns. Card label is only "name, price" (`product_card.dart:34`); nested buttons inside card `GestureDetector` create conflicting targets. Live: semantics tree on later screens still exposes hidden auth OTP boxes and old search/coupon fields (15 duplicate "Submit" buttons). Fix: label every icon-only control; `selected:` semantics; proper card semantics; dispose routes/controllers so semantics match visible page.

**P1-2. Custom buttons aren't buttons.** `Pressable` (`common.dart:105`) and `GradientButton` (`aurora.dart:224`) are raw `GestureDetector`: no keyboard focus/activation on web, no ripple, no disabled semantics. Disabled payment tiles are `onTap: () {}` (`checkout_screen.dart:430`) — announced tappable, do nothing. Disabled GradientButton icon stays white on `#E7E7E7` (`aurora.dart:249-255`) — invisible. Fix: build on `InkWell`/`FilledButton` with proper states.

**P1-3. Touch targets under 44dp.** Card wishlist 36dp (`product_card.dart:225-245`), card add 38dp (:287-290), category chips 42dp (`listing_screen.dart:231`), wishlist Add 42dp (`wishlist_screen.dart:124`), cart steppers ≈40dp compact (`cart_screen.dart:193,210`), "Deliver to" row ≈25dp tall (`home_screen.dart:305-342`). Fix: min 44×44 hit area via padding.

**P1-4. Text scaling breaks fixed layouts.** No `textScaler` handling anywhere. Fixed heights: home header 88 (`home_screen.dart:68`), product rail 342 (`product_card.dart:312`), category rail 104, occasion 116, listing grid `childAspectRatio: 0.62` (`listing_screen.dart:352`), nav labels 10px (`app_shell.dart:133`). `FittedBox(scaleDown)` on banner/department pill/logo (`home_screen.dart:895,651`; `app_shell.dart:268`) shrinks text when the user enlarges it — opposite of accessibility. Product name `maxLines: 1` ellipsis (`product_card.dart:140-141`). Fix: test at 1.3×/2× scale; flexible heights; 2-line names.

**P1-5. Contrast failures (computed).** White on occasion `#8A8A8A` = 3.45:1, worse at gradient's 55% alpha end (`home_screen.dart:788-802,828`); kids banner subtitle low-contrast over denim (live). `warmGrey #767676` on `peach #F1F1F1` = 4.02:1. Success `#3E7C4F` on `#EAF3EC` = 4.41:1. Gallery inactive dots `peach` on white = 1.13:1 (`product_screen.dart:246`) — invisible. Unselected radio border `#E7E7E7` = 1.24:1 (`checkout_screen.dart:477`). Star `#F2A93B` = 2.0:1. Brand text 9.5px, nav/badge 10px — below readable minimums. Fix: darken greys, ≥11px floor, visible indicators.

**P1-6. Card info strip truncates name and brand. (Live-verified)** Name/brand/price sit over a frosted strip across the lower photo; live truncation: "Oversized Clo…", "Embroidered Festi…", brand "SHOP13 K…", rating cut on peek cards. Strip is a white gradient, not blur (comment admits, `product_card.dart:106-115`) — text contrast depends on photo darkness under the 45% white top edge. Fix: solid info area below image, 2-line name, never truncate brand.

**P1-7. Misleading home chrome. (Live-verified)** Hamburger → Profile, no drawer (`home_screen.dart:154,268`). Bell with permanent red dot → Offers sheet, not notifications (:160,278-297); offer cards are dead taps — no copy/apply/feedback (live). Filter icon opens listing without opening filters (:506-521). Search placeholder mentions "makeup" in Men/Kids and truncates ("Search for clothes, makeup, a…", :489); search is department-scoped ("Search in Kids…") without saying so on the home bar. Desktop search icon doesn't focus search (`app_shell.dart:206-207`). Location picker = 6 hardcoded cities, no PIN/search; choice doesn't affect checkout city (prefilled Firozpur, `checkout_screen.dart:37`) or delivery pricing. Categories nav tab = Men listing, not a category hub (live). Fix: honest icons, tappable/copyable offers, wire location through, label search scope.

**P1-8. Listing/search confusion.** Searching silently ignores category but title/chip still show it (`listing_screen.dart:87-91,140-143`). Filters apply live but button says "Show products" with no result count (:510-512). Size filter sorts alphabetically: 10-11Y, 30, 4-5Y… (:374-376); live filter sheet sizes unsorted "30 32 34 36 L M S XL", colours exclude the white shirt's colour (facets not derived from results). Colour filters text-only, no swatches. No brand/rating/new filters. Sort pill overflows screen live: "Price: Low to H" cut at right edge (:265-318 Row, no Flexible). Category switch via `go` resets query/filters/scroll. Fix: labelled search scope, live count on apply, natural size order, swatches, flexible row, preserve state.

**P1-9. Product page gaps.** No sticky Add/Buy bar on mobile — CTA scrolls away above reviews/related. No image zoom/fullscreen. Size guide shows adult chest/waist for saree, makeup, tote, kids, jeans (`product_screen.dart:587-613`). White check on Cream swatch invisible (:397-403). Stock is global, not per size/colour; low-stock threshold ≤5 (`models.dart:99`) unexplained. Related = first 8 same-department, not same category (:62-69), includes out-of-stock. AppBar title generic "Product". Discount shown 3× (badge + price chip + strikethrough). Fix accordingly.

**P1-10. Cart gaps.** Minus at qty 1 silently deletes item; trash also no confirm/undo (live; `cart_screen.dart:194-200,239-246`); toast has no Undo. No edit size/colour, no save-for-later. Coupon code given away in hint + error ("try WELCOME10", :289,118 — live verified). Applied coupon silently stops discounting below minimum but chip stays "applied" (`models.dart:176-180`). Live: after ordering, new bag showed "WELCOME10" prefilled in coupon field but no discount line, total undiscounted. Empty bag loses "Your Bag" header/back (live). Summary not sticky on mobile. Fix: undo, variant edit, coupon state messaging, clear coupon after order.

**P1-11. Checkout form quality.** No autofill hints, no `textInputAction` chain; validation only on submit. Live: Place Order at bottom → toast only, highlighted name/PIN errors off-screen above (no scroll-to-error); after "Use saved Home" refilled valid values, red errors remained visible (stale errors). PIN accepts `000000`; city/PIN mismatch unchecked; name ≥3 chars, address ≥8. No terms/privacy, no delivery date, no coupon edit at checkout, summary items not tappable. Fix: autofill, inline validation clearing on change, scroll-to-first-error, real dates.

**P1-12. Auth friction.** OTP boxes 6×52=312dp + spacing overflow <360dp screens (`auth_screen.dart:279-322`); no paste-OTP, no `oneTimeCode` autofill; live OTP digits clipped (0 renders like ")", 2/4/6 left-clipped). `maxLength 10` applied to US/UK/UAE codes too (:218); non-IN validation only ≥7 digits. "Welcome back" for brand-new users. Google button uses `Icons.g_mobiledata`, not Google "G" (:264). No terms/privacy line. Huge empty bottom half on auth (live). Fix as stated; centre OTP text, check font metrics.

**P1-13. Wishlist gaps.** Remove = no undo (`wishlist_screen.dart:100-107`). Order is catalogue order, not saved order (Set, `shop_state.dart:151-161`). Row layout squeezes/overflows at 320dp/text-scale. No size/stock/discount info, no move-all/share. Huge empty space below 1 item (live). Fix accordingly.

**P1-14. Profile gaps.** No edit profile; notifications toggle controls nothing (`profile_screen.dart:160-162`); coupons hard-coded duplicate of seed, not copy/apply (:346-378); help sheet has no contact channel (:380-413); address form weaker than checkout (phone/city unvalidated, PIN length-only, label always "Saved", no edit/delete/default, :260-344); sign-out lands on Welcome, not Home (:182-188); stat cards duplicate menu tiles below. Fix accordingly.

**P1-15. Orders/tracking gaps.** List shows no date, ETA, or product names; "1 item(s)" (`orders_screen.dart:50`). Status chip colour only distinguishes delivered. Timeline: 7 statuses, no timestamps, no ETA, "In progress" under current even for Delivered (:513-521). No cancel/return/reorder/invoice/help actions. Confirmation check circle `margin: horizontal 120` (:176) breaks on narrow screens. Orders route drops bottom nav entirely (`app.dart:83-85`, live-verified) while other tabs keep it; back from Orders goes Home even if arrived from Profile. Fix accordingly.

**P1-16. Admin UX/validation gaps.** No search/filter/sort/pagination on products/orders. Archive = no confirm/undo (`admin_screen.dart:411-420`); editing an archived product silently reactivates it (:540,561). Negative/zero price & stock accepted, decimal price rejected with vague toast (:524-545); coupon >100%/negative/duplicate codes accepted, no edit/delete/expiry (:1034-1057); duplicate category name/slug allowed, switch has no label/feedback. New product: rating 0 → displays "0.0 (0)", generic description, category banner as photo, fixed S–XL/Cream (:546-567); no brand/description/compare-at/image/sizes/colours editing. Order status dropdown allows Delivered → Placed backwards, no confirm (:669-682); full address+phone exposed in list; phone formats inconsistent (+91 vs bare, live). Mobile "Promotions" tab truncates; AppBar title row can overflow. Fix: validation ranges, confirmations, search, lifecycle guards.

**P1-17. Navigation inconsistencies; Welcome on every launch and deep link.** Welcome is initial route every launch/refresh (`app.dart:24,38`) — returning users re-onboard. Local-build mobile screenshots: `/home`, `/cart`, `/profile`, `/admin`, `/wishlist`, `/orders`, `/checkout` all land on Welcome. No `ShellRoute`; 42 `context.go` vs push mix — category chips/View bag use `go`, destroying back stack/scroll; home scroll position lost on tab switch; checkout back goes Home, losing bag context (`app_shell.dart:302-308`); listing/categories has no bottom nav. Fix: remember onboarded, `StatefulShellRoute`, push for drill-ins, category change as state not route.

**P1-18. Design-token names lie; warm palette leaks.** `terracotta` = `#111111` black, `peach` = `#F1F1F1` grey, `cream` = white, `softOrange` = `#9E9E9E` (`app_theme.dart:7-17`) — future edits risk reintroducing warm palette by name. Hardcoded `Color(0x…)` outside theme: 83 occurrences / 52 distinct (grep-verified). Warm leaks vs ASOS white/grey/black direction: `surfaceContainerLow #FFF1E6` (:69), aurora `#FFF3E6/#FFD9A0` (`aurora.dart:112,132`), success tint, star amber, delivery/packing warm illustration palette, web splash peach. `ClothingIcon.color` parameter ignored (`clothing_icons.dart:16-17`) — "white icon on selected pill" requests silently do nothing; unknown kind silently falls back to 'more' icon (:24). Logo is a leaf/eco icon (`app_shell.dart:248`) — reads organic/food, not fashion. Fix: rename tokens semantically (ink/surface/muted), purge warm tints, honour or remove color param.

**P1-19. Typography has no system.** Literal `fontSize:` outside theme: 64 occurrences / 21 distinct sizes (9.5–28, half-steps 12.5/13.5/14.5/15.5/16.5). w800/w900 in 50 of 96 weight uses — everything shouts, hierarchy flat. No bundled font (pubspec has none); display font Georgia fallback only (`app_theme.dart:84`), banner separately `fontFamily: 'serif'` italic (`home_screen.dart:912-913`) — renders a different serif per platform. Fix: bundle one sans, 6-step scale, reserve w800 for prices/CTAs.

**P1-20. `ShopImage` fixed `cacheWidth: 320` for every size.** `common.dart:30,40`. Banner/welcome/product gallery (390px CSS × DPR 3 ≈ 1170px needed) upscale from 320 → blurry photos; 52px thumbnails decode 320 → waste. Fix: size-aware `cacheWidth` (card 400, banner 1080, thumb 160).

**P1-21. Fly-to-cart silently fails off Home.** `fly_to_cart.dart:9,24-25` global `cartIconKey`; wishlist/profile/cart screens have no cart icon in tree (shell nav has no cart, P0-13) → animation no-op. On Home collapsed state, target is the hidden header icon. Fix: key on nav bag icon, fallback badge target.

**P1-22. Filter sheet + search rebuild the whole listing per tick/keystroke.** `listing_screen.dart:431,450,475,492,502` sheet `setState` on parent — grid + fuzzy `_apply` scoring every slider tick. Search has no debounce, full `_apply` + sort per keystroke (:201). Fine on 22 products, jank on a real catalogue. Fix: sheet-local state, apply on "Show products"; 200ms search debounce.

**P1-23. Price filter max ₹5,000 hardcoded.** `listing_screen.dart:48,431` `RangeValues(0,5000)` — a ₹5,000+ product (real saree/lehenga) never appears in listing, not even in filter count. Fix: derive max from catalogue.

**P1-24. Archived product still sells via direct link.** Product screen doesn't check `isActive` (`product_screen.dart:44-55`); home/listing do. Fix: check everywhere; archived → unavailable state.

**P1-25. Dialog controllers leak.** Profile add-address 5 controllers (`profile_screen.dart:255-259`); admin product/category/coupon/banner dialogs (`admin_screen.dart:428-434,775,984-987,1069-1070`) — leak per dialog open; `showShopToast(context)` after pop with stale context. Fix: StatefulWidget dialogs or dispose in `.then`.

**P1-26. Orders don't decrement stock; order numbers collide.** `placeOrder` doesn't decrement stock (`shop_state.dart:186-190`) — same stock sells repeatedly, admin stock stale. Order number `1000 + orders.length + 1` (`checkout_screen.dart:337`) collides after deletions/reinstalls; id is millisecond epoch. Fix: decrement stock locally now, server sequence in production.

**P1-27. Supabase repository not production-ready (beyond mock gap).** `supabase_catalog_repository.dart`: all products, no pagination/limit (:48-60); stock = sum of variants, per-size/colour stock lost (:71-95) — out-of-stock size orderable; `is_primary` selected then ignored, first image by sort order (:64-68,115); coupons always `[]` (:163-169) while cart UI says "try WELCOME10" — real mode makes every coupon invalid; only `is_active=true` fetched, so a category switched off in admin can never be switched back on; every row cast `as String` unguarded — one null row crashes the whole catalogue. Fix: pagination, variant stock model, primary image, coupon view, defensive parsing.

**P1-28. Auth session handling missing.** `grep onAuthStateChange|currentSession lib/` = zero. Google OAuth comment claims "auth state listener routes home" (`auth_screen.dart:132-134`) — listener doesn't exist. Profile logout only clears local state (`profile_screen.dart:183`), Supabase `signOut()` never called. Name hardcoded `'SHOP13 Customer'` (`auth_screen.dart:113`). Fix: auth state provider, session restore, real signOut.

**P1-29. Always-running tickers.** Aurora `repeat(reverse:true)` 14s (`aurora.dart:61-64`) runs on auth screen forever; under reduced-motion the controller still runs and `AnimatedBuilder` repaints every frame. Delivery animation `repeat()` 2s (`delivery_animation.dart:39-42`) repaints the whole scene at 60fps even for delivered/static status. Skeleton: every box its own controller (`common.dart:342-345`), home skeleton 9 boxes = 9 tickers. Fix: stop controllers when static/reduced-motion; one shared skeleton ticker.

**P1-30. Non-builder lists everywhere; no keys.** Wishlist/cart/orders/profile/admin tabs use `ListView(children: [for...])` — all items built at once. Admin overview `GridView shrinkWrap` (`admin_screen.dart:179-180`). No `ValueKey` on list items anywhere. Real catalogue size will kill admin scroll. Fix: `.builder` + keys.

**P1-31. Welcome blur + image pop-in.** Local code: `welcome_screen.dart:92-93` blur 30 over half the screen (`aurora.dart:193` BackdropFilter) — comment claims "small", it isn't; low-end phone pays on first frame. **Verify on live:** memory says nav/card BackdropFilters were removed 19 Dec evening; if welcome blur also went, close this half. Live-verified half: Women "Festive Edit" banner initially blank white with hanger placeholder overlapping subtitle, image popped in only after leaving/returning; local mobile screenshot shows welcome hero blank grey with white SHOP13 logo nearly invisible before image loads (`mobile-welcome-image-not-loaded.png`). Fix: blur 16–18 or pre-blurred image; image placeholders/shimmer; logo contrast independent of photo.

**P1-32. Listing grid has no RepaintBoundary; every card carries gradient + shadow.** Rails have boundary (`product_card.dart:318`), grid doesn't (`listing_screen.dart:355-356`). Per card: frosted gradient strip + discount gradient with glow shadow + wishlist Material + add-button gradient (`product_card.dart:63-76,114-132,251-259`). Category/occasion/search tiles also shadowed. Fix: grid boundary; drop badge glow shadow.

**P1-33. Artificial delays dressed as premium feel.** Mock catalogue 250/450ms (`mock_catalog_repository.dart`), checkout ~3.8s, auth 700/600ms. Pull-refresh invalidates three providers (`home_screen.dart:86-92`) → skeleton flash + scroll jump. Live: "Placing your order…" text overlaps "Placing them in the box…". Fix: mock delay behind dev flag; keep old data on refresh.

**P1-34. Toasts cover CTAs.** Live: toasts cover Checkout/Add-to-Bag buttons and colour labels. Add-to-bag toast delayed 650ms after fly animation (`product_card.dart:273-283`) — feedback feels late. Wishlist toggle toast on every tap is noise. Toast action colour grey on charcoal. Fix: offset toasts above CTAs; immediate feedback.

**P1-35. Nested-scroll gesture traps.** Live: wheel scroll intermittently no-ops over horizontal carousels; PageDown doesn't scroll home. Fix: nested-scroll gesture handling; keyboard scroll support on web.

**P1-36. Fake carousel dots + arbitrary category cap.** Banner shows 3-dot carousel indicator for a single banner (`home_screen.dart:943-962`). Category rail arbitrarily `take(5)` (:996) — remaining categories unreachable from home. Occasion tiles flat grey with the same shirt icon for Winter Layers and Festive Kurtas (live). Fix: real carousel or no dots; show all categories or "More" tile; real tile imagery.

---

## P2 — Polish / copy / consistency / maintainability

**P2-1.** Bag vs Cart: UI says Bag everywhere except tooltip "Cart" (`fly_to_cart.dart:213`). Pick Bag.
**P2-2.** Title-case chaos: "Add to Bag / Buy Now / Continue Shopping / Sign In / Log out / View all" mixed. Pick sentence case (ASOS style). "Colour" spelling is consistent — keep.
**P2-3.** Grammar: "1 products" (live, search + listings), "1 item(s)" ×3, "Sold out" (wishlist) vs "Out of stock" (card/product).
**P2-4.** Discount theatre: every product has compare-at price, all discounts 28–33%, nothing ever full price; all prices end ₹…99 (`seed_data.dart` passim).
**P2-5.** Ratings shown as single star + number, not 5-star row (`common.dart:190-220`); "4.8 (256)" unexplained on card.
**P2-6.** Image placeholder identical for loading/error/empty (`common.dart:53-65`) — broken looks like loading.
**P2-7.** Empty-state icon circle 104dp + headline on every empty screen — heavy; home skeleton doesn't match actual layout (search/department already visible above it, `home_screen.dart:1107-1143`).
**P2-8.** Bottom nav 46dp side margins float oddly narrow on tablets <900dp; "Categories" truncates at 320dp.
**P2-9.** Welcome glass panel text charcoal on 52% white over photo — variable contrast; landscape/short screens: panel not scrollable, can overflow.
**P2-10.** Developer copy leaks to users (live): Google error "See docs/backend-setup.md"; checkout "UPI and card payments arrive with the payment gateway integration."; admin category slugs "men-jackets" exposed. Demo disclaimers repeated in different words on auth/welcome/checkout/profile — one consistent demo banner pattern.
**P2-11.** Section headers: gradient bar + serif headline + View all on every rail — repetitive; subtitle only on some.
**P2-12.** Admin overview stat grid 5 cards → orphan row at 2/3 columns; `lowStock` excludes 0 (`models.dart:99`), so a sold-out product gets no alert. Add separate out-of-stock alert.
**P2-13.** Search: synonyms exist (`search.dart`) but no recent searches, suggestions, or "did you mean"; empty result doesn't show the query. `_normalize` strips non-ASCII (`search.dart:38-39`) — Punjabi/Hindi query can never match.
**P2-14.** `formatRupees` drops paise silently and mis-groups negatives (`models.dart:310-325`). Fine while prices are whole rupees; trap later.
**P2-15.** Dead/vestigial code: `FadeSlideIn` no-op wrapper (`common.dart:70-84`), `Pressable` StatefulWidget with no state (:86-103), `ShineSweep`/`GradientText` unused (`aurora.dart:268,356`), `cupertino_icons` in pubspec, zero use in code; `assets/icons/` 916KB + `assets/icons-src/` 592KB dead in repo (not bundled — repo bloat only); `PROVENANCE.md` bundled as an asset.
**P2-16.** `material_ui` fork package imported in 24 files instead of `flutter/material` — unknown-maintenance dependency, first thing to break on Flutter upgrade, duplicate Material code risk in bundle. Evaluate returning to `package:flutter/material.dart`.
**P2-17.** Hardcoded business values scattered: free-delivery ₹999 (`shop_state.dart:331`, `cart_screen.dart:266`), delivery ₹49/₹149, coupon codes in UI copy in 4 places, city list + default Firozpur in 3 places, "2–4 days"/"7-day"/"24/7" claims in code. `cartTotals` comment claims it matches store_settings seed; code never reads settings. Policy change = hunt through 10 files.
**P2-18.** Vercel deploy risks: `vercel.json` serves assets `immutable, max-age=31536000` but filenames are unhashed — replace an image with same name and phones keep the old one for a year (this is exactly what bit the kids photos). `vercel-build.sh` clones Flutter `stable` unpinned — a Flutter update can break the build, not reproducible; images fetched from Pexels at build time — Pexels down/URL change = deploy fails. Rewrite sends everything to index.html, so asset 404s silently become HTML.
**P2-19.** Tests thin: 7 tests, 107 lines (`test/widget_test.dart`) — money, search, welcome/home render. Cart stock cap, checkout, admin guard, duplicate Hero, router, listing filters uncovered. Several P0s above were test-catchable.
**P2-20.** Dialog/form label truncation (live): Add address placeholders "House no, street, ar…", "City (e.g. Firozp…"; Add product floating labels cut by field borders; coupon placeholder truncates "Coupon code (…" hiding the WELCOME10 hint.
**P2-21.** Orders list has no dates (live); date format elsewhere has no time.
**P2-22.** Asset weight: `assets/images` 22 JPGs, 3.0MB, 800–1200px, no WebP, no resolution variants in pubspec; unused images bundled because pubspec lists the whole folder. Explicit asset list + WebP.
**P2-23.** Radius is disciplined (77 calls, 1 literal) but spacing has no token scale — literal paddings throughout (same class of problem as P1-18/19, lower impact).
**P2-24.** Reduced-motion respected in route transition/fly-to-cart/packing but not in tickers (P1-29) — inconsistent; document one motion policy.

---

## Checked and fine (do not re-claim as bugs)

- No people in any product/banner photo, live or local — garment-only as owner wants.
- Only 1 real BackdropFilter in local code (welcome panel); cards/nav use fake gradient — correct call. (Live nav/card blur already removed 19 Dec evening.)
- ProductCard wishlist uses `select()`; rails are `ListView.separated` builder + RepaintBoundary; listing `SliverGrid.builder` is lazy.
- All 5 AnimationControllers disposed; scroll/search/coupon/checkout controllers disposed; auth timer cancelled.
- Money in integer paise; coupon cap + minimum and free-delivery threshold test-covered; Indian digit grouping correct; coupon maths verified live (WELCOME10 −₹130).
- Image placeholder/error fallback on every image; `cacheWidth` mechanism exists (value wrong, P1-20).
- Validation messages work on auth/checkout/admin/address (live); search empty-state + Clear filters work; fuzzy search works ("shrt" → 1 product, live); filters/sort function; express delivery selectable; order confirmation + tracking render; admin tabs open; no crashes observed live.
- Mock mode labelled in UI, not hidden; UPI/Razorpay don't fake success.
- OTP resend timer + change-number exist (state-clearing bug is P0-22); checkout stock re-validation exists (too late, P0-11); back-button fallback to Home on deep links exists (but see P1-17).

## Fix order if only 5 rounds

1. **Scroll/FPS core:** P0-1 slivers + P0-2 dedupe rails + P0-4 `select()` + P0-5 header overlay + P0-3 Hero. This is most of the lag.
2. **Broken flows:** P0-12 gallery, P0-13/P0-14 nav, P0-15 size picker, P0-11 stock cap, P0-22 OTP clear.
3. **Bundle/load:** P0-6 deferred admin/animations + strip symbols, P0-7 icons as assets, P1-20 image cacheWidth, P2-18 cache headers.
4. **Trust/data:** P0-17 fake reviews/claims, P0-18 photos, P0-21 guest state, P0-24 delivery truth.
5. **Production blockers before Supabase:** P0-8 persistence, P0-9 admin guard + single source of truth, P1-27 repository, P1-28 auth session.
