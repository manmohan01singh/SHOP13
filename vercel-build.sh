#!/usr/bin/env bash
# Vercel build for SHOP13 Flutter Web.
# Vercel's build image has no Flutter, so fetch the stable SDK, then build.
# Supabase keys come from Vercel env vars (SUPABASE_URL /
# SUPABASE_PUBLISHABLE_KEY); without them the app runs in demo mode.
set -euo pipefail

# Pinned Flutter version (audit P2-18): an unpinned "stable" clone let
# a Flutter release break or silently change the deploy. Bump this tag
# deliberately, matching the SDK the app was tested with.
FLUTTER_VERSION="3.50.3"
if [ ! -x "$HOME/flutter/bin/flutter" ]; then
  git clone --depth 1 -b "$FLUTTER_VERSION" https://github.com/flutter/flutter.git "$HOME/flutter"
fi
export PATH="$HOME/flutter/bin:$PATH"


# Demo images are binary and not in the Git repo yet; fetch the exact
# Pexels originals recorded in assets/images/PROVENANCE.md when missing.
# Filenames carry a -v2 suffix (19 Dec 2026): phones had cached the old
# people photos under the original names with long-lived cache headers,
# so garment-only replacements never appeared. Bump the suffix again
# whenever an image's content changes under the same product.
fetch_image() {
  if [ ! -s "assets/images/$1" ]; then
    curl -fsSL --retry 3 -o "assets/images/$1" "$2"
  fi
}
mkdir -p assets/images
  fetch_image "banner-kids-v2.jpg" "https://images.pexels.com/photos/19869761/pexels-photo-19869761.jpeg?auto=compress&cs=tinysrgb&w=1000"
  fetch_image "banner-men-v2.jpg" "https://images.pexels.com/photos/9594667/pexels-photo-9594667.jpeg?auto=compress&cs=tinysrgb&w=1600"
  fetch_image "banner-women-v2.jpg" "https://images.pexels.com/photos/9603627/pexels-photo-9603627.jpeg?auto=compress&cs=tinysrgb&w=1600"
  fetch_image "kids-hoodie-v2.jpg" "https://images.pexels.com/photos/32233564/pexels-photo-32233564.jpeg?auto=compress&cs=tinysrgb&w=1000"
  fetch_image "kids-jacket-v2.jpg" "https://images.pexels.com/photos/19869761/pexels-photo-19869761.jpeg?auto=compress&cs=tinysrgb&w=1000"
  fetch_image "kids-set-v2.jpg" "https://images.pexels.com/photos/5693888/pexels-photo-5693888.jpeg?auto=compress&cs=tinysrgb&w=1000"
  fetch_image "kids-tshirt-v2.jpg" "https://images.pexels.com/photos/5693889/pexels-photo-5693889.jpeg?auto=compress&cs=tinysrgb&w=1000"
  fetch_image "men-hoodie-v2.jpg" "https://images.pexels.com/photos/9594667/pexels-photo-9594667.jpeg?auto=compress&cs=tinysrgb&w=1000"
  fetch_image "men-jacket-v2.jpg" "https://images.pexels.com/photos/8113002/pexels-photo-8113002.jpeg?auto=compress&cs=tinysrgb&w=1000"
  fetch_image "men-jeans-v2.jpg" "https://images.pexels.com/photos/4210866/pexels-photo-4210866.jpeg?auto=compress&cs=tinysrgb&w=1000"
  fetch_image "men-kurta-v2.jpg" "https://images.pexels.com/photos/11670774/pexels-photo-11670774.jpeg?auto=compress&cs=tinysrgb&w=1000"
  fetch_image "men-shirt-v2.jpg" "https://images.pexels.com/photos/3735641/pexels-photo-3735641.jpeg?auto=compress&cs=tinysrgb&w=1000"
  fetch_image "men-tshirt-v2.jpg" "https://images.pexels.com/photos/8532616/pexels-photo-8532616.jpeg?auto=compress&cs=tinysrgb&w=1000"
  fetch_image "welcome-v2.jpg" "https://images.pexels.com/photos/17734329/pexels-photo-17734329.jpeg?auto=compress&cs=tinysrgb&w=1200"
  fetch_image "women-dress-v2.jpg" "https://images.pexels.com/photos/19895956/pexels-photo-19895956.jpeg?auto=compress&cs=tinysrgb&w=1000"
  fetch_image "women-handbag-v2.jpg" "https://images.pexels.com/photos/22434773/pexels-photo-22434773.jpeg?auto=compress&cs=tinysrgb&w=1000"
  fetch_image "women-jacket-v2.jpg" "https://images.pexels.com/photos/16008693/pexels-photo-16008693.jpeg?auto=compress&cs=tinysrgb&w=1000"
  fetch_image "women-kurti-v2.jpg" "https://images.pexels.com/photos/17734329/pexels-photo-17734329.jpeg?auto=compress&cs=tinysrgb&w=1000"
  fetch_image "women-makeup-v2.jpg" "https://images.pexels.com/photos/3750640/pexels-photo-3750640.jpeg?auto=compress&cs=tinysrgb&w=1000"
  fetch_image "women-saree-v2.jpg" "https://images.pexels.com/photos/39070874/pexels-photo-39070874.jpeg?auto=compress&cs=tinysrgb&w=1000"

  fetch_image "women-bag-v2.jpg" "https://images.pexels.com/photos/22434773/pexels-photo-22434773.jpeg?auto=compress&cs=tinysrgb&w=1000"
  fetch_image "women-hoodie-v2.jpg" "https://images.pexels.com/photos/9603627/pexels-photo-9603627.jpeg?auto=compress&cs=tinysrgb&w=1000"


# Shirt collage crops: binary jpgs cannot be pushed, so download the
# Drive collages and crop front/back/detail/fabric at deploy time.
python3 -c 'import PIL' 2>/dev/null || python3 -m pip install --quiet --break-system-packages pillow || python3 -m pip install --quiet --user pillow
python3 - <<'PYEOF'
import os, urllib.request
from PIL import Image, ImageEnhance, ImageFilter
items = [('1d3uErN0GqWn64kfJF3QoQDZWkKH9hgGU', '02-red-small-check'), ('1nwidvSW0e4EqixiL-aOE7sEDZEDFjFnu', '03-navy-grid-check'), ('16_YSGVwOTtBXMbM6BNETeiLLC6KE-2DV', '04-brown-check'), ('1H6oGVcihzxOEmR7mvduDHV86-1pvnYkA', '05-light-blue-check'), ('1MVZX5N494OjWIi2zJVSrYMdjhbvD1dCC', '06-olive-green-check'), ('1q7fgtHH11eaJwRoOS85ZxscRB6HsLY4W', '07-pastel-multicolour-check'), ('1TUskTvlJHFGaFhgnIUIJ-jTrOh_qSWEX', '08-navy-red-check'), ('1KkmqOlbcdPSJNoA7eJjcZfQBFudak7b9', '09-light-green-check'), ('1ISQxFqwKjaw4q4nC2U9pmKR8CaISWo_U', '10-white-grey-check'), ('1SpbYpMcyV29CwBVGnQhDtOAu_b6Wva47', '11-mustard-check'), ('1wqYRYmN8nJqGSj9DbDz1dVzWshGKPvQv', '12-red-blue-check'), ('1Td9bNfL_fPNJ0k26Tchvu4nwLma6JUIR', '13-red-navy-white-check'), ('1EZM7PqFsYw0QuhbWlXAoap6gTlsnHcyL', '14-blue-check'), ('1UYCB1d1sqg35VMHtSKxMy_k7gApEvE9x', '15-green-gingham-check'), ('1o_9Fms5K-yyoVpDpXdQJ6Ii9ASsvZoAT', '16-dark-brown-check'), ('1gFjGZd6uEppThro1KyRbk7G-BqaA-q60', '17-red-tartan-check'), ('1voVpka1NxL08XOLzfMLRVV7sLstqqDBS', '18-navy-red-white-check')]
boxes = {'front':(0.010,0.148,0.493,0.552),'back':(0.507,0.148,0.990,0.552),
 'detail':(0.010,0.572,0.493,0.772),'fabric':(0.010,0.797,0.493,0.962)}
os.makedirs('web/shirts', exist_ok=True)
for fid, slug in items:
    if os.path.exists(f'web/shirts/{slug}-front.jpg'):
        continue
    urllib.request.urlretrieve(
        f'https://lh3.googleusercontent.com/d/{fid}=w2400', '/tmp/collage.jpg')
    im = Image.open('/tmp/collage.jpg'); w, h = im.size
    for view, (x0, y0, x1, y1) in boxes.items():
        crop = im.crop((int(w*x0), int(h*y0), int(w*x1), int(h*y1)))
        crop = ImageEnhance.Sharpness(crop).enhance(1.25)
        crop = ImageEnhance.Contrast(crop).enhance(1.0)
        crop = ImageEnhance.Color(crop).enhance(1.0)
        crop = crop.filter(ImageFilter.UnsharpMask(1.2, 55, 2))
        crop.save(f'web/shirts/{slug}-{view}.jpg', quality=96, subsampling=0)
print('shirt crops ready')
PYEOF

flutter --version
flutter config --no-analytics
flutter pub get

DEFINES=()
if [ -n "${SUPABASE_URL:-}" ] && [ -n "${SUPABASE_PUBLISHABLE_KEY:-}" ]; then
  DEFINES+=(--dart-define=SUPABASE_URL="$SUPABASE_URL")
  DEFINES+=(--dart-define=SUPABASE_PUBLISHABLE_KEY="$SUPABASE_PUBLISHABLE_KEY")
fi

# Audit P0-6: --no-source-maps keeps maps out of the deploy;
# --pwa-strategy=none drops the offline service worker that kept
# serving stale bundles to phones (freshness over offline for this
# storefront; re-enable deliberately if offline support is wanted).
flutter build web --release --no-source-maps --pwa-strategy=none "${DEFINES[@]}"
# Do not deploy debug symbols or source maps (audit P0-6)
find build/web -name "*.symbols" -delete
find build/web -name "*.js.map" -delete
