#!/usr/bin/env bash
# Vercel build for SHOP13 Flutter Web.
# Vercel's build image has no Flutter, so fetch the stable SDK, then build.
# Supabase keys come from Vercel env vars (SUPABASE_URL /
# SUPABASE_PUBLISHABLE_KEY); without them the app runs in demo mode.
set -euo pipefail

if [ ! -x "$HOME/flutter/bin/flutter" ]; then
  git clone --depth 1 -b stable https://github.com/flutter/flutter.git "$HOME/flutter"
fi
export PATH="$HOME/flutter/bin:$PATH"


# Demo images are binary and not in the Git repo yet; fetch the exact
# Pexels originals recorded in assets/images/PROVENANCE.md when missing.
fetch_image() {
  if [ ! -s "assets/images/$1" ]; then
    curl -fsSL --retry 3 -o "assets/images/$1" "$2"
  fi
}
mkdir -p assets/images
  fetch_image "banner-kids.jpg" "https://images.pexels.com/photos/5893851/pexels-photo-5893851.jpeg?auto=compress&w=1600"
  fetch_image "banner-men.jpg" "https://images.pexels.com/photos/5264914/pexels-photo-5264914.jpeg?auto=compress&cs=tinysrgb&w=1260&h=750&dpr=1"
  fetch_image "banner-women.jpg" "https://images.pexels.com/photos/8306363/pexels-photo-8306363.jpeg?auto=compress&cs=tinysrgb&dpr=2&h=650&w=940"
  fetch_image "kids-hoodie.jpg" "https://images.pexels.com/photos/6623811/pexels-photo-6623811.jpeg?auto=compress&cs=tinysrgb&w=800&loading=lazy"
  fetch_image "kids-jacket.jpg" "https://images.pexels.com/photos/20053549/pexels-photo-20053549.jpeg?auto=compress&w=1200"
  fetch_image "kids-set.jpg" "https://images.pexels.com/photos/6261894/pexels-photo-6261894.jpeg?auto=compress&w=1600"
  fetch_image "kids-tshirt.jpg" "https://images.pexels.com/photos/29215113/pexels-photo-29215113/free-photo-of-portraet-af-en-afslappet-ung-dreng-i-grafisk-t-shirt.jpeg?auto=compress&cs=tinysrgb&w=1600"
  fetch_image "men-hoodie.jpg" "https://images.pexels.com/photos/6311604/pexels-photo-6311604.jpeg?auto=compress&cs=tinysrgb&w=1260&h=750&dpr=1"
  fetch_image "men-jacket.jpg" "https://images.pexels.com/photos/4095860/pexels-photo-4095860.jpeg?cs=srgb&dl=pexels-aejaz-memon-4095860.jpg&fm=jpg"
  fetch_image "men-jeans.jpg" "https://images.pexels.com/photos/6206919/pexels-photo-6206919.jpeg?auto=compress&cs=tinysrgb&w=1600&loading=lazy"
  fetch_image "men-kurta.jpg" "https://images.pexels.com/photos/16525311/pexels-photo-16525311.jpeg?auto=compress&cs=tinysrgb&w=1600&loading=lazy"
  fetch_image "men-shirt.jpg" "https://images.pexels.com/photos/7864467/pexels-photo-7864467.jpeg"
  fetch_image "men-tshirt.jpg" "https://images.pexels.com/photos/8217461/pexels-photo-8217461.jpeg?auto=compress&cs=tinysrgb&w=1200&loading=lazy"
  fetch_image "welcome.jpg" "https://images.pexels.com/photos/6968304/pexels-photo-6968304.jpeg?cs=srgb&dl=pexels-mikhail-nilov-6968304.jpg&fm=jpg"
  fetch_image "women-dress.jpg" "https://images.pexels.com/photos/2235071/pexels-photo-2235071.jpeg"
  fetch_image "women-handbag.jpg" "https://images.pexels.com/photos/6650009/pexels-photo-6650009.jpeg?auto=compress&cs=tinysrgb&w=750"
  fetch_image "women-jacket.jpg" "https://images.pexels.com/photos/19477599/pexels-photo-19477599/free-photo-of-young-brunette-standing-in-a-snowy-forest.jpeg?auto=compress&cs=tinysrgb&w=800"
  fetch_image "women-kurti.jpg" "https://images.pexels.com/photos/2558681/pexels-photo-2558681.jpeg"
  fetch_image "women-makeup.jpg" "https://images.pexels.com/photos/7290670/pexels-photo-7290670.jpeg?cs=srgb&dl=pexels-mart-production-7290670.jpg&fm=jpg"
  fetch_image "women-saree.jpg" "https://images.pexels.com/photos/11555705/pexels-photo-11555705.jpeg?w=600"

flutter config --no-analytics
flutter pub get

DEFINES=()
if [ -n "${SUPABASE_URL:-}" ] && [ -n "${SUPABASE_PUBLISHABLE_KEY:-}" ]; then
  DEFINES+=(--dart-define=SUPABASE_URL="$SUPABASE_URL")
  DEFINES+=(--dart-define=SUPABASE_PUBLISHABLE_KEY="$SUPABASE_PUBLISHABLE_KEY")
fi

flutter build web --release "${DEFINES[@]}"
