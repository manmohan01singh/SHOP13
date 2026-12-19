# SHOP13 — Night Plan 20 Dec 2026 (00:28–04:00 IST)

**Owner order:** saari raat kam, subah 4 vaje ton pehla sab ho jana chahida. Admin new images + new items pa sake, sirf IK admin layi andar options hon. UI/UX hor better (rating hun 6/10), **white/grey palette hi rehna hai** — rang wale experiment reject. Garment-only photos, no people, no fake claims.

**Snapshot warning (important for fix chats):** eh plan 00:28–00:43 IST de inspection te based hai — live app https://shop13-two.vercel.app/ (guest/mock, 540×1170 viewport, admin ch test product/coupon/category/banner pa ke storefront propagation test kita) + code `~/workspace/shop13`. Fix chats usi time concurrent edits/deploy kar rahe san (`image_picker` pubspec ch aa gaya, coupon/banner state methods add hoye, Help badge fix code ch land hoya, admin persistence live te reload-survive kardi dikhi). **Har fix shuru karan ton pehla current code/live dobara verify karo** — jo item pehlan hi fix ho gaya hove, oh dobara na karo, sirf verify karke tick karo.

**Ik line da sach:** Admin hun item add/edit/archive kar sakda hai te oh storefront te turant dikhda hai (split-brain fix), **par admin apni photo pa hi nahi sakda** — na upload, na URL. New item nu category di purani duplicate photo lag jandi hai. Single-admin gate app ch hai hi nahi — guest vi poora admin khol sakda hai. Backend schema (Supabase RLS + storage buckets) taiyaar hai, app wiring baki hai.

---

## 1. Admin panel — ajj ki hai, ki missing hai (evidence naal)

### Ajj chalda hai (live test kita)
- 5 tabs: Overview, Products, Orders, Categories, Offers (banners Offers de andar ne, Settings tab hai hi nahi).
- Add product → storefront listing/search/product page te turant dikhda; price edit storefront + existing bag dono ch update; archive listing ton hata dinda; order status change customer tracking ch turant; coupon create karke bag ch apply hunda (TEST20: −₹155.40); banner create karke department home hero ban janda; category toggle listing chip hata/waapas la dinda.
- Overview counts add/archive naal update hunde, reload ton baad vi rehnde (live persistence hun hai — code snapshot ch admin state memory-only si, fix chats ne eh badal ditta lagda hai; **verify karo ki saara admin catalogue persist hunda hai ya sirf counts**).
- Negative price validation chaldi hai (−50 blocked).

### P0 admin gaps — owner di mang seedhi rukdi hai
1. **Photo/image paan da koi raah nahi.** Add/Edit form de kul fields: Product name, Price, Stock, Department, Category. Dialog khud kehnda hai *"Demo editor: name, price, stock, department and category only"* (`admin_screen.dart:712-714`). Na upload, na picker, na URL — product, category, banner tino jagah. New item di photo = category di photo (`admin_screen.dart:758`), new category = department banner asset (:1150), new banner = ohi purani banner photo (:1491) — live test ch "TEST Night Sale" banner bina photo de plain white/grey hero baneya, te TEST Night Kurta nu Festive Cotton Kurta wali iko photo lagi.
2. **Ik-admin gate hai hi nahi.** Guest nu Profile ch "Store owner dashboard" dikhda hai te `/#/admin` seedha khulda hai, bina password/OTP/role de (live). Code: `/admin` mock ch sab layi khulla, live mode ch sirf signed-in check, koi admin-role check nahi — comment khud kehnda *"There is no admin role field yet"* (`app.dart:108-121`). `ShopUser` ch role field hai hi nahi (`models.dart:339-343`), profile tile har kise nu dikhdi (`profile_screen.dart:214-222`).
3. **Repository write layer hai hi nahi.** `catalog_repository.dart:5-9` sirf 4 fetch methods. Supabase mode ch vi admin writes local state ch hi rehnde ne — server te kuch nahi janda. Storage buckets `product-images` + `banners` public-read/admin-write RLS naal schema ch taiyaar ne (migration :1107-1140), `product_images` table primary/sort-order naal (:181-199), par app ohna nu use hi nahi kardi.

### P1 admin gaps — ik-admin dukaan chalani hai taan lazmi
4. **Add-item form adhoora.** Missing: MRP/compare-at (admin discount set hi nahi kar sakda), description (hard-coded `'New arrival at SHOP13.'` :754), brand (hard-coded `'SHOP13'` :752), sizes (hard-coded S/M/L/XL :759 — kids layi galat), colours (ik Cream :760), gallery (model ch `galleryAssets` hai, editor ch nahi), flags New/Featured/Trending (model ch ne, editor ch nahi), draft/active toggle (new item seedha live), SKU (auto `S13-NEW-…` collision-prone :763). `Product.copyWith` (`models.dart:146-176`) sirf name/price/stock/isActive/dept/category badal sakda — image/description/sizes/colours code level te vi edit impossible ne bina model change.
5. **Unarchive/delete nahi.** Archived row te sirf edit pencil; galti naal archive kita product UI ton wapas live karan da raah hi nahi. Hard delete vi nahi.
6. **Archived product bag chon haje vi khareedya ja sakda.** Live: archive ton baad listing ton gaya, par Bag ch ₹777 te coupon samet reha, Checkout button active, koi "unavailable" warning nahi.
7. **Category hide karan te products nahi lukde.** Live: Jackets hide kita, chip gaya par "Street Utility Jacket" All products ch reha, count 7 hi reha. Admin copy kehndi hai "hidden ones stay out of the store" — jhooth hai ajj.
8. **New category di pehchan blank.** "TEST Nightwear" nu blank grey thumbnail, koi icon/image field nahi, home category tiles ch aaya hi nahi (tiles sirf 4 dikhande ne).
9. **New coupon offers sheet ch nahi dikhda.** TEST20 bag ch type karke chalda si, par home offers sheet ch sirf purane 3 coupon (WELCOME10/FESTIVE15/FIRSTBUY) — customer nu nava coupon pata hi nahi lagda.
10. **Coupon form adhoora:** expiry, usage limit, first-order-only, department restriction, flat-amount, free-shipping type — kuch nahi. Schema ch eh sab hai (migration :299-322). Coupon maths paise bananda hai (−₹155.40, total ₹670.60) jadon product form whole-rupees kehnda — rounding policy decide karo.
11. **Banner form adhoora:** image, CTA text, link destination, scheduling, ordering — kuch nahi; `categorySlug: 'all'` fixed (:1493), banner tap kithe janda admin decide nahi kar sakda.
12. **Orders adhoore:** Cancelled/Returned/Refunded status hai hi nahi (dropdown: Placed, Confirmed, Packed, Shipped, Out for Delivery, Delivered, Delivery Failed); status skip ho sakda (Placed → Delivered); admin ch order detail/customer contact/invoice/refund workflow nahi; customer phone/address list ch full exposed.
13. **Settings tab hai hi nahi:** store name, delivery fee/free-shipping threshold, COD/UPI toggle, returns policy, admin user — kuch admin ton badalya nahi ja sakda, sab code ch hard-coded.
14. **Supabase mode ch admin adhoora hovega:** public fetch sirf `is_active=true` lainda (`supabase_catalog_repository.dart:29,58`) — archived/hidden admin nu wapas dikhega hi nahi, restore impossible; coupons fetch hamesha `[]` (:164-169); admin orders local orders padhda, Supabase orders nahi. Auth session restore/listener nahi (`onAuthStateChange` grep = 0), logout asal `signOut()` call hi nahi karda — admin gate persist hi nahi kar sakda.

### Admin build spec (fix chat layi, concrete)

**A. Image upload — do stage:**
- **Tonight (demo-now):** `image_picker` (pubspec ch aa gaya hai) → Add/Edit dialog ch photo area, `pickImage(gallery, maxWidth: 1200, imageQuality: 80)` → bytes → base64 data-URI. Lazmi saath: (a) `ShopImage` ch `data:` branch (`Image.memory`) — hun oh sirf `http` = network, baki = asset samajhda hai (`common.dart:44-66`), base64 paaya taan error placeholder aayega; (b) admin catalogue JSON persistence (Product/Category/Banner/Coupon `toJson/fromJson` — hun hai hi nahi) je persistence fix adhoora hai; (c) size cap + quota-full te error toast, chup-chaap fail nahi. **Limit sach naal UI ch likho:** web localStorage ~5MB, base64 +33% — 1200px photo ~270–530KB base64 → sirf ~8–12 photos safe. Eh demo hai, asal dukaan nahi.
- **Naal 30-min add-on:** URL paste field (ShopImage `http` pehlan handle karda, zero storage). Secondary rakho — hotlink tut sakda, garment-only rule owner di zimmedari.
- **Asal hal (Supabase-later):** `storage.from('product-images').uploadBinary('products/<id>/<uuid>.jpg', bytes)` → `product_images` row (is_primary, sort_order) → public URL pehlan render hunda hai. Repository ch write methods + admin fetch (inactive samet) + `create_product(...)` RPC (SECURITY DEFINER + `is_admin()`) taan jo product+variants+images adhoora na reh jave.

**B. Add-item form minimum complete set:** Photo (1 primary + gallery, reorder/delete), name, brand, description, price, compare-at (optional, ≥ price validate), department, category (sirf active categories — hun hidden category vi dropdown ch aandi hai :636), sizes (chip multi-select + custom; kids preset alag), colours (name + hex), stock (tonight global chalega, par variant-stock da raah rakho — schema ch variants+inventory taiyaar ne migration :201-238), SKU (auto par editable + duplicate check), New/Featured toggles, Active/Draft toggle. `copyWith` saare fields layi expand. Edit ch photo badalna add jina hi lazmi.

**C. Ik-admin gate — sahi hal role table hai, schema ch taiyaar hai:** `profiles.role` customer/admin, `is_admin()`, role-change trigger, har table te admin RLS (migration :12,498-567,617-691). App wiring chahidi: auth ton baad role fetch → `ShopUser.isAdmin` → `/admin` guard + profile tile sirf admin nu + session restore + asal signOut. Pehla admin SQL editor ton promote, ik vaar da kam. Allowlist email/phone sirf UI chhupa sakda (bundle ch dikhda), PIN extract/brute-force ho sakda — dono security nahi, sirf deterrent. Demo mode ch admin khulla hai taan "Demo admin" label sach dassda rahe; asal gate Supabase role naal.

---

## 2. UI/UX bugs (current live + code, white/grey discipline naal)

Audit (19 Dec, 85 issues) da ~85% code ch fix ho gaya hai: 14 P0 fixed, 9 partial, 1 remains (bundle). Baki eh hai:

**P0 tonight**
1. **Help Support icon home trust bar ch haje vi gayab (live).** Profile "Help & support" row ch "?" icon hun dikhda hai, par home trust bar ch "Help Support" upar icon nahi, te Help sheet ch "Sizing" row da icon vi gayab. Root cause prove ho gaya: built subset font `MaterialIcons-Regular.otf` (72 glyphs) ch `Icons.help` da codepoint `0xe309` hai hi nahi, `help_outline 0xe30b` hai — tree-shaking/cache mismatch, is layi phone te blank, local full-font build ch theek. Fix code ch land ho gaya (painted `_HelpBadge`, icon font nahi) — **deploy + owner phone verify baki hai.** Naal: har icon nu built subset font naal script-check karo, koi hor glyph missing hovega taan ohi blank hovega; fonts cache `max-age=86400` hai, stale subset din bhar reh sakda — must-revalidate socho.
2. **Font haje vi bundled nahi — owner da "font bahut bad hai" eh hi hai.** `app_theme.dart:104-114` sirf `fontFamilyFallback: [Inter, Roboto…]` hai, Inter bundle ch hai hi nahi (pubspec fonts commented), phone Roboto/system te digda. Fix: Inter (ja Plus Jakarta Sans) w400–w800 asset font bundle karo (~300–500KB accept karo). Naal 21 literal font sizes/half-steps (12.5, 13.5, 15.5) theme scale ch collapse karo. Eh ik change perceived quality ch sab ton vadda jump hovega.
3. **Cards reference ton lambe ne.** Rail height 390, card width 182 (`product_card.dart:55,385`). Rounded corners hun theek ne (radius 20), text-under-image bina brand/studio text de ho gaya — changa. Tonight: rail ~320–340, image aspect ~4:5, 2-line name rakho.
4. **Share link hash fragment naal janda** (`product_screen.dart:533` `…/#/product/…`) jadon router path URLs use karda — link Welcome te dig sakda. One-line fix `/product/:id`. Naal plain `/admin` vi Welcome te digda (sirf `/#/admin` chalda, live) — URL strategy ik karo, admin/product state URL ch represent karo (Profile ton admin kholan te URL `/#/profile` hi rehnda, live).
5. **7-day exchange contradiction:** product page "Easy 7-day exchange at the store or by pickup" (`product_screen.dart:841`) vs profile "Planned at launch" (`profile_screen.dart:520`). Ik sach chuno — owner policy decision, sirf copy fix.

**P1**
6. **Nav order-detail te gayab** (`/orders/:id` shell nahi). Owner rule: main pages te nav nahi gayab hona chahida, product te hide chalega. Orders list/listing/cart/wishlist/profile te nav hai ✓ (live). Order detail te shell index 3 lao. Checkout/admin/auth hide defensible hai.
7. **Floating elements content upar overlap** (live): nav product names/prices upar translucent dikhda scroll time, top icons category/trust content upar, bag-count pill nav de Profile area upar. Bottom clearance home/cart/wishlist/orders ch hai; **profile clearance verify karo** (grep ch nahi mili) — Log out nav pichhe na hove.
8. **Truncation/clipping** (live): listing sort/filter button "F…" cut, "Season" chip cut, admin order filters off-screen, product form helper "Whole rupe…" cut, validation toast cut, admin search placeholder cut. Horizontal rows te scroll affordance nahi.
9. **"Categories" nav label jhooth bolda** — categories page hai hi nahi, current department listing khuldi hai (`/#/shop/men/all`). Ja asli categories screen banao, ja label badlo.
10. **Colour/photo mismatch bache hoye:** "Kids Sunshine Hoodie" Colour: Mustard, photo grey/blue (live). Duplicate photos: `kids-jacket-v2` ×3, `women-kurti/men-jeans/men-hoodie/kids-hoodie-v2` ×2, banner photos product galleries andar. Colour select karan te photo nahi badaldi.
11. **Reload te department Men te reset** (live) — Women ch reload kita, Men aa gaya. Bag/admin persist hunde, department nahi. Chhota fix, roz da irritation.
12. **No product image zoom** (`InteractiveViewer` hai hi nahi), no edit profile, tickers hamesha `repeat()` (aurora/delivery — battery/frame waste), checkout ik whole-state watch bacha (`checkout_screen.dart:54`), orders/addresses/session persistence gaps.
13. **Bundle haje bhari:** `main.dart.js` 3.52MB, `deferred` imports zero. Admin + delivery/packing animations deferred karo, `.symbols` deploy ton hatao. Base64 icons (119KB) haje JS ch ne (ColorFiltered gaya, changa).
14. **Dead code saaf karo:** `deptBackground/deptSurface` hun har department layi iko white/grey dinde ne — delete karo taan jo koi dobara tint na kare. Legacy token naam (`terracotta`=kala, `peach`=grey) + 70 hardcoded `Color(0x…)` bache ne. Nav label 10.5px + FittedBox shrink — 11px floor ton thalle.

**White/grey discipline:** live palette hun sachmuch white/light-grey/black hai har page te, rang sirf photos ton aanda — eh rakho. Green discount text + status colours chhote exceptions ne, theek ne.

---

## 3. Working bugs (function galat hai, design nahi)

1. Archived product bag chon checkout ho sakda, warning nahi (§1 P1-6).
2. Hidden category de products storefront te rehnde (§1 P1-7).
3. New coupon offers sheet ch nahi dikhda (§1 P1-9).
4. Coupon paise bananda, whole-rupee policy naal contradiction (§1 P1-10).
5. Share link + `/admin` plain route Welcome te digde (§2 P0-4).
6. Unknown department chup-chaap Men ban janda (`models.dart:23-24`).
7. Guest nu sample order/address haje vi dikhda (labelled hai, par pre-login dikhda).
8. `updateQuantity` ch stock cap nahi (`shop_state.dart:252-264`) — cart UI enforce kardi hai ya nahi, verify.
9. Error states ch categories/banners `value ?? []` naal chup-chaap gayab (`home:705,713`).
10. Admin form defaults inconsistent: Add product Men/Jackets, Add category Men, New banner Women — galat department ch paan da risk.

---

## 4. New features — research ton, SHOP13 layi ranked

Research basis: ASOS/Myntra/Shein pattern — search suggestions + visual filters, recently viewed, sticky add-to-bag, size guide, honest stock indicator, complete-the-look, guest checkout, order tracking. (Sources: aprodence 2026 e-commerce UX guide; futuresoftindia clothing e-commerce features; fashionarts 2025 clothing UX.) Jo pehlan hai (recently viewed, sticky buy bar, size guide, reorder, fuzzy search, coupons) oh dobara nahi likhya.

### Tonight (4 vaje ton pehla, chhota + asar vadda)
| # | Feature | Kyon | Effort |
|---|---|---|---|
| N1 | **Admin photo upload** (§1 spec A) | Owner di main mang; bina ehde admin adhura | Medium |
| N2 | **Bundled font Inter** (§2 P0-2) | 6/10 rating da sab ton vadda karan | Small |
| N3 | **Search suggestions/autocomplete** — type karde hi product/category suggestions, recent searches | ASOS/Myntra core; fuzzy search hai, sirf UI layer chahidi | Small–Medium |
| N4 | **"Complete the look" / pair-with rail** product page te (same department, complementary category) | Related rail hai, eh usda smarter version; basket size vadhaunda | Small |
| N5 | **Honest stock urgency** — "Only 3 left" jadon asal stock ≤5 (fake nahi, asal number) | Conversion trigger, jhooth bina | Small |
| N6 | **WhatsApp support/order button** — help sheet + order page ton `wa.me` deep link (owner number config) | Local retailer layi sab ton asal channel; help sheet ch contact channel hai hi nahi ajj | Small |
| N7 | **Best coupon auto-suggest** bag ch — "TEST20 naal ₹155 bachega, Apply?" | New coupon discoverability da hal (§1 P1-9) naal judya | Small |
| N8 | **Product image zoom** pinch/fullscreen | Fashion PDP standard, audit ton pending | Small |
| N9 | **Admin: duplicate product + draft preview** | Ik admin layi nava item paana tez hunda | Small |
| N10 | **Admin: low-stock action list** — overview ton seedha stock edit | Stock alerts ne, action nahi | Small |

### Baad ch (Supabase/live hon ton baad)
- **Notify-me jadon out-of-stock wapas aave** (WhatsApp/phone) — backend chahida.
- **Wishlist price-drop alert** — price history + notification chahida.
- **PIN-code delivery estimate** product/checkout te — asal delivery data chahida, fake date nahi.
- **Real reviews** verified-purchase naal — asal orders ton baad hi, fake reviews wapas nahi paane.
- **Admin sales export CSV + date-range analytics** — asal orders volume ton baad.
- **Banner scheduling + link target** (§1 P1-11 naal).

### Reject (tonight vi nahi, baad ch vi soch ke)
- Virtual try-on / AR, AI chatbot, live shopping — local retailer layi bhari, fake lagan da risk, 6/10 ton upar le jaan da raah eh nahi hai. Pehla font, photo, speed, sach.

---

## 5. Raat da sequence (fix chats layi order)

1. **Admin core (sab ton pehla):** photo upload (N1) + form complete (§1 B) + unarchive/delete + archived-bag block + category-hide products lukave + coupon offers sheet ch dikhe. Acceptance: owner apni photo naal nava item paave, storefront te ohi photo dikhe, refresh ton baad vi rahe (demo limit UI ch likhi hove).
2. **Ik-admin gate:** demo ch "Demo admin" label saaf; Supabase role wiring taiyaar rakho (§1 C) — guest nu dashboard na dikhe jadon live mode on hove. Acceptance: guest profile ch admin entry nahi (live mode), admin nu dikhda.
3. **UI quality:** bundled font (N2) + short cards + Help icon deploy/verify + glyph script-check + truncation fixes + nav order-detail te + department persist. Acceptance: owner phone te font badleya dikhe, Help icon dikhe, white/grey har page.
4. **Working bugs:** share URL, `/admin` route, 7-day copy ik sach, coupon rounding, unknown-dept not-found.
5. **New features:** N3–N8 jina time bache, order upar wala.
6. **Bundle:** deferred admin/animations, symbols strip — je time bache, nahi taan kal. Function pehla, bundle baad ch.
7. **Final verify (4 vaje ton pehla):** live page-by-page ik vaar, admin test item photo samet, phone-width screenshots, owner layi ik-line sach report — ki hoya, ki baki, ki verify nahi hoya. **Phone verdict owner da hai, cloud pass nu final na kehna.**

## Unverified / limits
- Live viewport 540×1170, desktop/tablet layout verify nahi. Logged-in vs guest admin difference verify nahi (guest nu hi poora access si). Real scroll inertia phone te hi pata laggu.
- Supabase connect nahi hai — RLS/storage policies kagaz te verify, live test nahi. Supabase pause-vs-reuse decision owner kol pending hai; bina ohde asal admin/photo storage live nahi ho sakda, tonight da hal demo-local hai te UI ch eh sach likhna lazmi hai.
- Concurrent fix chats karke kuch items plan likhan tak fix ho sakde ne — har item shuru karan ton pehla re-verify.
