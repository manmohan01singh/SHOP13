insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-JAC-04-BLACK-OLIVE-XL')::uuid,id,'DRV-JAC-04-BLACK-OLIVE-XL','XL','As shown','#111111',0 from public.products where slug='drive-jackets-04-black-olive'
on conflict (sku) do nothing;
insert into public.products (id,department_id,category_id,brand,name,slug,description,base_price,compare_at_price,sku,is_featured,is_active,rating_avg,rating_count)
select md5('shop13-drive-drive-jackets-05-navy-tan')::uuid,d.id,c.id,'Manjit Collections','Navy Tan Jacket','drive-jackets-05-navy-tan','Navy Tan Jacket from Manjit Collections. Front and back views shown.',2499,3499,'DRV-JAC-05-NAVY-TAN',false,true,0,0
from public.departments d join public.categories c on c.department_id=d.id and c.slug='jackets' where d.slug='men'
on conflict (slug) do update set name=excluded.name,base_price=excluded.base_price,compare_at_price=excluded.compare_at_price,is_active=true;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1Ww-uvuh4hM5XBDEPfp3OHLxPhKMfsnWd')::uuid,id,'https://drive.google.com/thumbnail?id=1Ww-uvuh4hM5XBDEPfp3OHLxPhKMfsnWd&sz=w1200','Navy Tan Jacket front view',0,true from public.products where slug='drive-jackets-05-navy-tan'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1O2dfqvdKRqzZMPXRadMLXtj8lTiMqRju')::uuid,id,'https://drive.google.com/thumbnail?id=1O2dfqvdKRqzZMPXRadMLXtj8lTiMqRju&sz=w1200','Navy Tan Jacket photoshoot view',1,false from public.products where slug='drive-jackets-05-navy-tan'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-10rlNGsjmGIues2PVwvS05S2Y8ftFT8lN')::uuid,id,'https://drive.google.com/thumbnail?id=10rlNGsjmGIues2PVwvS05S2Y8ftFT8lN&sz=w1200','Navy Tan Jacket back view',2,false from public.products where slug='drive-jackets-05-navy-tan'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1ZQeImK6oDDvrtukt2rkCAiTyfDVSD7t0')::uuid,id,'https://drive.google.com/thumbnail?id=1ZQeImK6oDDvrtukt2rkCAiTyfDVSD7t0&sz=w1200','Navy Tan Jacket accessories view',3,false from public.products where slug='drive-jackets-05-navy-tan'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1yDsawrows0KerYLJP4jcresR7wHeSWTk')::uuid,id,'https://drive.google.com/thumbnail?id=1yDsawrows0KerYLJP4jcresR7wHeSWTk&sz=w1200','Navy Tan Jacket collar view',4,false from public.products where slug='drive-jackets-05-navy-tan'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1CsR4ySjw6OMEBViD3_e9b25ejmk6eIbb')::uuid,id,'https://drive.google.com/thumbnail?id=1CsR4ySjw6OMEBViD3_e9b25ejmk6eIbb&sz=w1200','Navy Tan Jacket cuff view',5,false from public.products where slug='drive-jackets-05-navy-tan'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1pCd9wfR2S2vFS5NYk4xEo2o0SvWZJH3P')::uuid,id,'https://drive.google.com/thumbnail?id=1pCd9wfR2S2vFS5NYk4xEo2o0SvWZJH3P&sz=w1200','Navy Tan Jacket fabric view',6,false from public.products where slug='drive-jackets-05-navy-tan'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-17WUt4I9aZwCzDkIJNT_m6YbYLkBtoARt')::uuid,id,'https://drive.google.com/thumbnail?id=17WUt4I9aZwCzDkIJNT_m6YbYLkBtoARt&sz=w1200','Navy Tan Jacket inner view',7,false from public.products where slug='drive-jackets-05-navy-tan'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-JAC-05-NAVY-TAN-S')::uuid,id,'DRV-JAC-05-NAVY-TAN-S','S','As shown','#111111',0 from public.products where slug='drive-jackets-05-navy-tan'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-JAC-05-NAVY-TAN-M')::uuid,id,'DRV-JAC-05-NAVY-TAN-M','M','As shown','#111111',0 from public.products where slug='drive-jackets-05-navy-tan'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-JAC-05-NAVY-TAN-L')::uuid,id,'DRV-JAC-05-NAVY-TAN-L','L','As shown','#111111',0 from public.products where slug='drive-jackets-05-navy-tan'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-JAC-05-NAVY-TAN-XL')::uuid,id,'DRV-JAC-05-NAVY-TAN-XL','XL','As shown','#111111',0 from public.products where slug='drive-jackets-05-navy-tan'
on conflict (sku) do nothing;
insert into public.products (id,department_id,category_id,brand,name,slug,description,base_price,compare_at_price,sku,is_featured,is_active,rating_avg,rating_count)
select md5('shop13-drive-drive-jackets-06-hooded-dark-olive')::uuid,d.id,c.id,'Manjit Collections','Hooded Dark Olive Jacket','drive-jackets-06-hooded-dark-olive','Hooded Dark Olive Jacket from Manjit Collections. Front and back views shown.',2499,3499,'DRV-JAC-06-HOODED-DARK-OLIVE',false,true,0,0
from public.departments d join public.categories c on c.department_id=d.id and c.slug='jackets' where d.slug='men'
on conflict (slug) do update set name=excluded.name,base_price=excluded.base_price,compare_at_price=excluded.compare_at_price,is_active=true;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1mJTiVL-ynO0B1g2BhgFJIGDkwJKGFcf4')::uuid,id,'https://drive.google.com/thumbnail?id=1mJTiVL-ynO0B1g2BhgFJIGDkwJKGFcf4&sz=w1200','Hooded Dark Olive Jacket front view',0,true from public.products where slug='drive-jackets-06-hooded-dark-olive'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1O1LlSzjyEaBWiY8JHDaJS0Is1a4IoUjg')::uuid,id,'https://drive.google.com/thumbnail?id=1O1LlSzjyEaBWiY8JHDaJS0Is1a4IoUjg&sz=w1200','Hooded Dark Olive Jacket photoshoot view',1,false from public.products where slug='drive-jackets-06-hooded-dark-olive'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-11G4kSMpbRxZwKnNyaHincsE8_f2g30QK')::uuid,id,'https://drive.google.com/thumbnail?id=11G4kSMpbRxZwKnNyaHincsE8_f2g30QK&sz=w1200','Hooded Dark Olive Jacket back view',2,false from public.products where slug='drive-jackets-06-hooded-dark-olive'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1_uTnvP8vAOB5fyou0T4WooPv2dJGX8ob')::uuid,id,'https://drive.google.com/thumbnail?id=1_uTnvP8vAOB5fyou0T4WooPv2dJGX8ob&sz=w1200','Hooded Dark Olive Jacket accessories view',3,false from public.products where slug='drive-jackets-06-hooded-dark-olive'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1wM3goub8FE_4lFZ30Q7l-hEB0fVW1sVW')::uuid,id,'https://drive.google.com/thumbnail?id=1wM3goub8FE_4lFZ30Q7l-hEB0fVW1sVW&sz=w1200','Hooded Dark Olive Jacket collar view',4,false from public.products where slug='drive-jackets-06-hooded-dark-olive'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1tyBNsL6kcByCaZ306K3ZzgUOC-J-1HKb')::uuid,id,'https://drive.google.com/thumbnail?id=1tyBNsL6kcByCaZ306K3ZzgUOC-J-1HKb&sz=w1200','Hooded Dark Olive Jacket cuff view',5,false from public.products where slug='drive-jackets-06-hooded-dark-olive'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-18VZ2UowFqEs2Xfqud5cedcHNKAqG4InE')::uuid,id,'https://drive.google.com/thumbnail?id=18VZ2UowFqEs2Xfqud5cedcHNKAqG4InE&sz=w1200','Hooded Dark Olive Jacket fabric view',6,false from public.products where slug='drive-jackets-06-hooded-dark-olive'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1UmYibh2f-d2SQnmJTN4pXne-xzY95JFS')::uuid,id,'https://drive.google.com/thumbnail?id=1UmYibh2f-d2SQnmJTN4pXne-xzY95JFS&sz=w1200','Hooded Dark Olive Jacket inner view',7,false from public.products where slug='drive-jackets-06-hooded-dark-olive'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-JAC-06-HOODED-DARK-OLIVE-S')::uuid,id,'DRV-JAC-06-HOODED-DARK-OLIVE-S','S','As shown','#111111',0 from public.products where slug='drive-jackets-06-hooded-dark-olive'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-JAC-06-HOODED-DARK-OLIVE-M')::uuid,id,'DRV-JAC-06-HOODED-DARK-OLIVE-M','M','As shown','#111111',0 from public.products where slug='drive-jackets-06-hooded-dark-olive'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-JAC-06-HOODED-DARK-OLIVE-L')::uuid,id,'DRV-JAC-06-HOODED-DARK-OLIVE-L','L','As shown','#111111',0 from public.products where slug='drive-jackets-06-hooded-dark-olive'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-JAC-06-HOODED-DARK-OLIVE-XL')::uuid,id,'DRV-JAC-06-HOODED-DARK-OLIVE-XL','XL','As shown','#111111',0 from public.products where slug='drive-jackets-06-hooded-dark-olive'
on conflict (sku) do nothing;
insert into public.products (id,department_id,category_id,brand,name,slug,description,base_price,compare_at_price,sku,is_featured,is_active,rating_avg,rating_count)
select md5('shop13-drive-drive-jackets-07-hooded-beige')::uuid,d.id,c.id,'Manjit Collections','Hooded Beige Jacket','drive-jackets-07-hooded-beige','Hooded Beige Jacket from Manjit Collections. Front and back views shown.',2499,3499,'DRV-JAC-07-HOODED-BEIGE',false,true,0,0
from public.departments d join public.categories c on c.department_id=d.id and c.slug='jackets' where d.slug='men'
on conflict (slug) do update set name=excluded.name,base_price=excluded.base_price,compare_at_price=excluded.compare_at_price,is_active=true;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1__VygiXHn8En4YeH9SGMHjBTJkuMgrHO')::uuid,id,'https://drive.google.com/thumbnail?id=1__VygiXHn8En4YeH9SGMHjBTJkuMgrHO&sz=w1200','Hooded Beige Jacket front view',0,true from public.products where slug='drive-jackets-07-hooded-beige'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1JybI_q4oNks1iIHKu3EveOFTB-HOts3Z')::uuid,id,'https://drive.google.com/thumbnail?id=1JybI_q4oNks1iIHKu3EveOFTB-HOts3Z&sz=w1200','Hooded Beige Jacket photoshoot view',1,false from public.products where slug='drive-jackets-07-hooded-beige'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1FdL9l5Abh1SVB7bM9uZSJInsg6fwyAAM')::uuid,id,'https://drive.google.com/thumbnail?id=1FdL9l5Abh1SVB7bM9uZSJInsg6fwyAAM&sz=w1200','Hooded Beige Jacket back view',2,false from public.products where slug='drive-jackets-07-hooded-beige'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
