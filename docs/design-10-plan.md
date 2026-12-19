# SHOP13 — design 7/10 → 10/10 plan

Owner review, 19 Dec 2026 (live on shop13-two.vercel.app): design 7/10.
Complaints: sticky/laggy, slow load, cart animation not visible,
scroll lag, search "No matches" for partial queries, animations and
overall design must reach 10/10.

## Root causes found (measured in code, not guessed)

1. **Sticky scroll** — bottom navigation used `BackdropFilter` blur 20
   over scrolling content: the GPU re-blurs the whole bar region every
   scroll frame. Home search bar added a second blur. The aurora
   background repainted a full-screen `CustomPaint` every frame
   (14 s repeat), and the banner shine swept forever.
2. **Load** — blank white page until Flutter booted; product photos
   decoded at 900 px wide for ~170 px cards.
3. **Cart animation invisible** — it flew from the small + button
   (38 px) for 920 ms on a lagging page, with the toast covering the
   bottom. Easy to miss entirely.
4. **Search** — exact substring on name+brand only. "s", "shir",
   "shrt" all returned nothing.

## Fixed in this round

- No backdrop blur over scrolling content (nav + search are solid
  warm-white with gradient border/shadow; blur stays only on the
  welcome glass panel, which does not scroll).
- Aurora gradient light is static, painted once in a RepaintBoundary.
- Banner shine sweeps once on entry, then stops.
- Images decode at 560 px; cards wrapped for repaint isolation.
- Branded splash (logo + gradient + loading bar) until first frame.
- Fly-to-cart starts from the product photo itself, 1.25 s flight,
  fold + trail dots + landing ring pulse on the bag, toast delayed
  so it never covers the animation.
- Fuzzy search: prefix ("s" → Shirt/Street/Slim), partial, typo
  ("shrt", "hodie"), synonyms (tee, coat, ethnic, winter...),
  category-aware, relevance-sorted, ignores category filter while
  searching. Covered by unit tests.

## Still to reach a true 10/10 (next rounds, owner picks order)

1. **Real catalogue photography** — one consistent shoot (same light,
   same background) beats any UI polish. Biggest single jump.
2. **Typography** — bundled display serif (e.g. Fraunces/Playfair)
   instead of platform fallback; tighter price/name hierarchy.
3. **Home storytelling** — editorial hero per department, "shop the
   look" bundles, occasion rails (festive/wedding/winter), recently
   viewed + wishlist nudges.
4. **Product page** — sticky glass price bar, size-fit guidance,
   delivery-date estimate, richer reviews with photos.
5. **Motion polish** — shared-element category→listing, cart item
   removal swipe, checkout progress, success confetti-lite.
6. **Performance budget** — profile on a mid-range Android in
   release mode; keep scroll at display refresh; image CDN resizing
   once Supabase Storage is live.
7. **Live backend** — Supabase project (pending owner's pause/reuse
   decision), real auth/orders/admin, then Razorpay/UPI.

## Owner notes 19 Dec evening (4/10 round)
- Icons: generated icon images only, hand-drawn icons rejected.
- Stability is priority: no per-item entry animations, light shadows.
- Nav bar: floating (not connected to bottom edge), blur-like glass
  background. Use translucent gradient glass look, NOT BackdropFilter
  (that caused sticky scroll/black tiles on his phone).
- Header: must be stable — no jitter when collapsing on scroll;
  hysteresis on collapse threshold, content must not jump.
