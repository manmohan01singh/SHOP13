# Drive catalog update — prep (21 Dec 2026)
Source: Drive folder 1-POQIcC9ebsC89ALqwvJcWTKQYiRjqDE (shirts, jackets, lowers, jeans).
Rule: same-name images = one set; front view is primary, back view second in gallery.
Upload: Supabase storage bucket `product-images`, path `drive/<category>/<set-slug>-front.jpg` and `-back.jpg`.
DB: one products row per set; product_images rows front (is_primary, sort 0) + back (sort 1), storage_path = drive/... path.
App: _remoteImages accepts drive/ paths, primary first — gallery front/back ready.
Women/Kids dummy: archive (is_active=false) women+kids seed products once Drive men catalog lands; do not delete rows.
Waiting: Drive file list from build chat, then generate upload + SQL.
