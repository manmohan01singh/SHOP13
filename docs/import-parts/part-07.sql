select md5('shop13-drive-img-1SzkpbXKH3PaLUaT5PgxSM41r1vqSpsxC')::uuid,id,'https://drive.google.com/thumbnail?id=1SzkpbXKH3PaLUaT5PgxSM41r1vqSpsxC&sz=w1200','Hooded Beige Jacket accessories view',3,false from public.products where slug='drive-jackets-07-hooded-beige'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1HJc_zW_JLkVu0eiJFLPzfETTgqsXn7fv')::uuid,id,'https://drive.google.com/thumbnail?id=1HJc_zW_JLkVu0eiJFLPzfETTgqsXn7fv&sz=w1200','Hooded Beige Jacket collar view',4,false from public.products where slug='drive-jackets-07-hooded-beige'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-14icIgPOEOKtHqNuBpaJNXUiN0kcY8l0g')::uuid,id,'https://drive.google.com/thumbnail?id=14icIgPOEOKtHqNuBpaJNXUiN0kcY8l0g&sz=w1200','Hooded Beige Jacket cuff view',5,false from public.products where slug='drive-jackets-07-hooded-beige'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-135XYREYkJnHRlMcn3hAbQpc4JKkohrv8')::uuid,id,'https://drive.google.com/thumbnail?id=135XYREYkJnHRlMcn3hAbQpc4JKkohrv8&sz=w1200','Hooded Beige Jacket fabric view',6,false from public.products where slug='drive-jackets-07-hooded-beige'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1MkBqcu_p6m4S1qVNlyuaPMkymMZMeu87')::uuid,id,'https://drive.google.com/thumbnail?id=1MkBqcu_p6m4S1qVNlyuaPMkymMZMeu87&sz=w1200','Hooded Beige Jacket inner view',7,false from public.products where slug='drive-jackets-07-hooded-beige'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-JAC-07-HOODED-BEIGE-S')::uuid,id,'DRV-JAC-07-HOODED-BEIGE-S','S','As shown','#111111',0 from public.products where slug='drive-jackets-07-hooded-beige'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-JAC-07-HOODED-BEIGE-M')::uuid,id,'DRV-JAC-07-HOODED-BEIGE-M','M','As shown','#111111',0 from public.products where slug='drive-jackets-07-hooded-beige'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-JAC-07-HOODED-BEIGE-L')::uuid,id,'DRV-JAC-07-HOODED-BEIGE-L','L','As shown','#111111',0 from public.products where slug='drive-jackets-07-hooded-beige'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-JAC-07-HOODED-BEIGE-XL')::uuid,id,'DRV-JAC-07-HOODED-BEIGE-XL','XL','As shown','#111111',0 from public.products where slug='drive-jackets-07-hooded-beige'
on conflict (sku) do nothing;
insert into public.products (id,department_id,category_id,brand,name,slug,description,base_price,compare_at_price,sku,is_featured,is_active,rating_avg,rating_count)
select md5('shop13-drive-drive-jackets-08-camo')::uuid,d.id,c.id,'Manjit Collections','Camo Jacket','drive-jackets-08-camo','Camo Jacket from Manjit Collections. Front and back views shown.',2499,3499,'DRV-JAC-08-CAMO',false,true,0,0
from public.departments d join public.categories c on c.department_id=d.id and c.slug='jackets' where d.slug='men'
on conflict (slug) do update set name=excluded.name,base_price=excluded.base_price,compare_at_price=excluded.compare_at_price,is_active=true;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1QNmK1yResthwysRWAFVWgak6UanYLmgc')::uuid,id,'https://drive.google.com/thumbnail?id=1QNmK1yResthwysRWAFVWgak6UanYLmgc&sz=w1200','Camo Jacket front view',0,true from public.products where slug='drive-jackets-08-camo'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1E-cV89hxs1xby3CJHJPaNcUTAD3fJ7K2')::uuid,id,'https://drive.google.com/thumbnail?id=1E-cV89hxs1xby3CJHJPaNcUTAD3fJ7K2&sz=w1200','Camo Jacket photoshoot view',1,false from public.products where slug='drive-jackets-08-camo'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1kdDmrKb1NHJTYLbFZc4UsFE--77QyCTU')::uuid,id,'https://drive.google.com/thumbnail?id=1kdDmrKb1NHJTYLbFZc4UsFE--77QyCTU&sz=w1200','Camo Jacket back view',2,false from public.products where slug='drive-jackets-08-camo'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1nqZ4AvDLC4WsacZUOlSR7ppWf8diAiLL')::uuid,id,'https://drive.google.com/thumbnail?id=1nqZ4AvDLC4WsacZUOlSR7ppWf8diAiLL&sz=w1200','Camo Jacket accessories view',3,false from public.products where slug='drive-jackets-08-camo'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1mCjoGLL0WvZf06h0V6WnhESIz3e4KaPG')::uuid,id,'https://drive.google.com/thumbnail?id=1mCjoGLL0WvZf06h0V6WnhESIz3e4KaPG&sz=w1200','Camo Jacket collar view',4,false from public.products where slug='drive-jackets-08-camo'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1Oy0GM6a29X8KCxvVheJJ1UzWDLl8JV1B')::uuid,id,'https://drive.google.com/thumbnail?id=1Oy0GM6a29X8KCxvVheJJ1UzWDLl8JV1B&sz=w1200','Camo Jacket cuff view',5,false from public.products where slug='drive-jackets-08-camo'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1zmFXXyfDKlpKnDnbQpcX2YX9pVNiuX_U')::uuid,id,'https://drive.google.com/thumbnail?id=1zmFXXyfDKlpKnDnbQpcX2YX9pVNiuX_U&sz=w1200','Camo Jacket fabric view',6,false from public.products where slug='drive-jackets-08-camo'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1I2X6rVaMJcjaWD49UuyEKWslvR-otOM_')::uuid,id,'https://drive.google.com/thumbnail?id=1I2X6rVaMJcjaWD49UuyEKWslvR-otOM_&sz=w1200','Camo Jacket inner view',7,false from public.products where slug='drive-jackets-08-camo'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-JAC-08-CAMO-S')::uuid,id,'DRV-JAC-08-CAMO-S','S','As shown','#111111',0 from public.products where slug='drive-jackets-08-camo'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-JAC-08-CAMO-M')::uuid,id,'DRV-JAC-08-CAMO-M','M','As shown','#111111',0 from public.products where slug='drive-jackets-08-camo'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-JAC-08-CAMO-L')::uuid,id,'DRV-JAC-08-CAMO-L','L','As shown','#111111',0 from public.products where slug='drive-jackets-08-camo'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-JAC-08-CAMO-XL')::uuid,id,'DRV-JAC-08-CAMO-XL','XL','As shown','#111111',0 from public.products where slug='drive-jackets-08-camo'
on conflict (sku) do nothing;
insert into public.products (id,department_id,category_id,brand,name,slug,description,base_price,compare_at_price,sku,is_featured,is_active,rating_avg,rating_count)
select md5('shop13-drive-drive-jackets-09-half-beige-armhole')::uuid,d.id,c.id,'Manjit Collections','Half Beige Armhole Jacket','drive-jackets-09-half-beige-armhole','Half Beige Armhole Jacket from Manjit Collections. Front and back views shown.',2499,3499,'DRV-JAC-09-HALF-BEIGE-ARMHOLE',false,true,0,0
from public.departments d join public.categories c on c.department_id=d.id and c.slug='jackets' where d.slug='men'
on conflict (slug) do update set name=excluded.name,base_price=excluded.base_price,compare_at_price=excluded.compare_at_price,is_active=true;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1XgyeQrqZEG-4lexxSlGH_8yWxFEwK3YM')::uuid,id,'https://drive.google.com/thumbnail?id=1XgyeQrqZEG-4lexxSlGH_8yWxFEwK3YM&sz=w1200','Half Beige Armhole Jacket front view',0,true from public.products where slug='drive-jackets-09-half-beige-armhole'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1xx0NxT2dXOkLRFHnpipVOjWsEeb4Y579')::uuid,id,'https://drive.google.com/thumbnail?id=1xx0NxT2dXOkLRFHnpipVOjWsEeb4Y579&sz=w1200','Half Beige Armhole Jacket front view',1,false from public.products where slug='drive-jackets-09-half-beige-armhole'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-16yeX9vn4iYvyn5LWZuVduZKCbJJCwEVG')::uuid,id,'https://drive.google.com/thumbnail?id=16yeX9vn4iYvyn5LWZuVduZKCbJJCwEVG&sz=w1200','Half Beige Armhole Jacket back view',2,false from public.products where slug='drive-jackets-09-half-beige-armhole'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1fyyddaPoLh_xkaMwJTx-LDsiN6aQiQG3')::uuid,id,'https://drive.google.com/thumbnail?id=1fyyddaPoLh_xkaMwJTx-LDsiN6aQiQG3&sz=w1200','Half Beige Armhole Jacket accessories view',3,false from public.products where slug='drive-jackets-09-half-beige-armhole'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-16gPf2ALzEy1Of-4nuczqJg2UxHDPSMDa')::uuid,id,'https://drive.google.com/thumbnail?id=16gPf2ALzEy1Of-4nuczqJg2UxHDPSMDa&sz=w1200','Half Beige Armhole Jacket collar view',4,false from public.products where slug='drive-jackets-09-half-beige-armhole'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1RuoC9PwRFvcIfhio-V-0ZZxOw5TFpbBH')::uuid,id,'https://drive.google.com/thumbnail?id=1RuoC9PwRFvcIfhio-V-0ZZxOw5TFpbBH&sz=w1200','Half Beige Armhole Jacket fabric view',5,false from public.products where slug='drive-jackets-09-half-beige-armhole'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-13G2E9yApzm27SMNs_4GBDQ_X4qpMvJou')::uuid,id,'https://drive.google.com/thumbnail?id=13G2E9yApzm27SMNs_4GBDQ_X4qpMvJou&sz=w1200','Half Beige Armhole Jacket inner view',6,false from public.products where slug='drive-jackets-09-half-beige-armhole'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-JAC-09-HALF-BEIGE-ARMHOLE-S')::uuid,id,'DRV-JAC-09-HALF-BEIGE-ARMHOLE-S','S','As shown','#111111',0 from public.products where slug='drive-jackets-09-half-beige-armhole'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-JAC-09-HALF-BEIGE-ARMHOLE-M')::uuid,id,'DRV-JAC-09-HALF-BEIGE-ARMHOLE-M','M','As shown','#111111',0 from public.products where slug='drive-jackets-09-half-beige-armhole'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
