select md5('shop13-drive-var-DRV-SHI-05-LIGHT-BLUE-CHECK-S')::uuid,id,'DRV-SHI-05-LIGHT-BLUE-CHECK-S','S','As shown','#111111',0 from public.products where slug='drive-shirts-05-light-blue-check'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-SHI-05-LIGHT-BLUE-CHECK-M')::uuid,id,'DRV-SHI-05-LIGHT-BLUE-CHECK-M','M','As shown','#111111',0 from public.products where slug='drive-shirts-05-light-blue-check'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-SHI-05-LIGHT-BLUE-CHECK-L')::uuid,id,'DRV-SHI-05-LIGHT-BLUE-CHECK-L','L','As shown','#111111',0 from public.products where slug='drive-shirts-05-light-blue-check'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-SHI-05-LIGHT-BLUE-CHECK-XL')::uuid,id,'DRV-SHI-05-LIGHT-BLUE-CHECK-XL','XL','As shown','#111111',0 from public.products where slug='drive-shirts-05-light-blue-check'
on conflict (sku) do nothing;
insert into public.products (id,department_id,category_id,brand,name,slug,description,base_price,compare_at_price,sku,is_featured,is_active,rating_avg,rating_count)
select md5('shop13-drive-drive-shirts-06-olive-green-check')::uuid,d.id,c.id,'Manjit Collections','Olive Green Check Shirt','drive-shirts-06-olive-green-check','Olive Green Check Shirt from Manjit Collections. Front and back views shown.',999,1499,'DRV-SHI-06-OLIVE-GREEN-CHECK',false,true,0,0
from public.departments d join public.categories c on c.department_id=d.id and c.slug='shirts' where d.slug='men'
on conflict (slug) do update set name=excluded.name,base_price=excluded.base_price,compare_at_price=excluded.compare_at_price,is_active=true;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1MVZX5N494OjWIi2zJVSrYMdjhbvD1dCC')::uuid,id,'https://drive.google.com/thumbnail?id=1MVZX5N494OjWIi2zJVSrYMdjhbvD1dCC&sz=w1200','Olive Green Check Shirt photoshoot view',0,true from public.products where slug='drive-shirts-06-olive-green-check'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-SHI-06-OLIVE-GREEN-CHECK-S')::uuid,id,'DRV-SHI-06-OLIVE-GREEN-CHECK-S','S','As shown','#111111',0 from public.products where slug='drive-shirts-06-olive-green-check'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-SHI-06-OLIVE-GREEN-CHECK-M')::uuid,id,'DRV-SHI-06-OLIVE-GREEN-CHECK-M','M','As shown','#111111',0 from public.products where slug='drive-shirts-06-olive-green-check'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-SHI-06-OLIVE-GREEN-CHECK-L')::uuid,id,'DRV-SHI-06-OLIVE-GREEN-CHECK-L','L','As shown','#111111',0 from public.products where slug='drive-shirts-06-olive-green-check'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-SHI-06-OLIVE-GREEN-CHECK-XL')::uuid,id,'DRV-SHI-06-OLIVE-GREEN-CHECK-XL','XL','As shown','#111111',0 from public.products where slug='drive-shirts-06-olive-green-check'
on conflict (sku) do nothing;
insert into public.products (id,department_id,category_id,brand,name,slug,description,base_price,compare_at_price,sku,is_featured,is_active,rating_avg,rating_count)
select md5('shop13-drive-drive-shirts-07-pastel-multicolour-check')::uuid,d.id,c.id,'Manjit Collections','Pastel Multicolour Check Shirt','drive-shirts-07-pastel-multicolour-check','Pastel Multicolour Check Shirt from Manjit Collections. Front and back views shown.',999,1499,'DRV-SHI-07-PASTEL-MULTICOLOUR-CHECK',false,true,0,0
from public.departments d join public.categories c on c.department_id=d.id and c.slug='shirts' where d.slug='men'
on conflict (slug) do update set name=excluded.name,base_price=excluded.base_price,compare_at_price=excluded.compare_at_price,is_active=true;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1q7fgtHH11eaJwRoOS85ZxscRB6HsLY4W')::uuid,id,'https://drive.google.com/thumbnail?id=1q7fgtHH11eaJwRoOS85ZxscRB6HsLY4W&sz=w1200','Pastel Multicolour Check Shirt photoshoot view',0,true from public.products where slug='drive-shirts-07-pastel-multicolour-check'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-SHI-07-PASTEL-MULTICOLOUR-CHECK-S')::uuid,id,'DRV-SHI-07-PASTEL-MULTICOLOUR-CHECK-S','S','As shown','#111111',0 from public.products where slug='drive-shirts-07-pastel-multicolour-check'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-SHI-07-PASTEL-MULTICOLOUR-CHECK-M')::uuid,id,'DRV-SHI-07-PASTEL-MULTICOLOUR-CHECK-M','M','As shown','#111111',0 from public.products where slug='drive-shirts-07-pastel-multicolour-check'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-SHI-07-PASTEL-MULTICOLOUR-CHECK-L')::uuid,id,'DRV-SHI-07-PASTEL-MULTICOLOUR-CHECK-L','L','As shown','#111111',0 from public.products where slug='drive-shirts-07-pastel-multicolour-check'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-SHI-07-PASTEL-MULTICOLOUR-CHECK-XL')::uuid,id,'DRV-SHI-07-PASTEL-MULTICOLOUR-CHECK-XL','XL','As shown','#111111',0 from public.products where slug='drive-shirts-07-pastel-multicolour-check'
on conflict (sku) do nothing;
insert into public.products (id,department_id,category_id,brand,name,slug,description,base_price,compare_at_price,sku,is_featured,is_active,rating_avg,rating_count)
select md5('shop13-drive-drive-shirts-08-navy-red-check')::uuid,d.id,c.id,'Manjit Collections','Navy Red Check Shirt','drive-shirts-08-navy-red-check','Navy Red Check Shirt from Manjit Collections. Front and back views shown.',999,1499,'DRV-SHI-08-NAVY-RED-CHECK',false,true,0,0
from public.departments d join public.categories c on c.department_id=d.id and c.slug='shirts' where d.slug='men'
on conflict (slug) do update set name=excluded.name,base_price=excluded.base_price,compare_at_price=excluded.compare_at_price,is_active=true;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1TUskTvlJHFGaFhgnIUIJ-jTrOh_qSWEX')::uuid,id,'https://drive.google.com/thumbnail?id=1TUskTvlJHFGaFhgnIUIJ-jTrOh_qSWEX&sz=w1200','Navy Red Check Shirt photoshoot view',0,true from public.products where slug='drive-shirts-08-navy-red-check'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-SHI-08-NAVY-RED-CHECK-S')::uuid,id,'DRV-SHI-08-NAVY-RED-CHECK-S','S','As shown','#111111',0 from public.products where slug='drive-shirts-08-navy-red-check'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-SHI-08-NAVY-RED-CHECK-M')::uuid,id,'DRV-SHI-08-NAVY-RED-CHECK-M','M','As shown','#111111',0 from public.products where slug='drive-shirts-08-navy-red-check'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-SHI-08-NAVY-RED-CHECK-L')::uuid,id,'DRV-SHI-08-NAVY-RED-CHECK-L','L','As shown','#111111',0 from public.products where slug='drive-shirts-08-navy-red-check'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-SHI-08-NAVY-RED-CHECK-XL')::uuid,id,'DRV-SHI-08-NAVY-RED-CHECK-XL','XL','As shown','#111111',0 from public.products where slug='drive-shirts-08-navy-red-check'
on conflict (sku) do nothing;
insert into public.products (id,department_id,category_id,brand,name,slug,description,base_price,compare_at_price,sku,is_featured,is_active,rating_avg,rating_count)
select md5('shop13-drive-drive-shirts-09-light-green-check')::uuid,d.id,c.id,'Manjit Collections','Light Green Check Shirt','drive-shirts-09-light-green-check','Light Green Check Shirt from Manjit Collections. Front and back views shown.',999,1499,'DRV-SHI-09-LIGHT-GREEN-CHECK',false,true,0,0
from public.departments d join public.categories c on c.department_id=d.id and c.slug='shirts' where d.slug='men'
on conflict (slug) do update set name=excluded.name,base_price=excluded.base_price,compare_at_price=excluded.compare_at_price,is_active=true;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1KkmqOlbcdPSJNoA7eJjcZfQBFudak7b9')::uuid,id,'https://drive.google.com/thumbnail?id=1KkmqOlbcdPSJNoA7eJjcZfQBFudak7b9&sz=w1200','Light Green Check Shirt photoshoot view',0,true from public.products where slug='drive-shirts-09-light-green-check'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-SHI-09-LIGHT-GREEN-CHECK-S')::uuid,id,'DRV-SHI-09-LIGHT-GREEN-CHECK-S','S','As shown','#111111',0 from public.products where slug='drive-shirts-09-light-green-check'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-SHI-09-LIGHT-GREEN-CHECK-M')::uuid,id,'DRV-SHI-09-LIGHT-GREEN-CHECK-M','M','As shown','#111111',0 from public.products where slug='drive-shirts-09-light-green-check'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-SHI-09-LIGHT-GREEN-CHECK-L')::uuid,id,'DRV-SHI-09-LIGHT-GREEN-CHECK-L','L','As shown','#111111',0 from public.products where slug='drive-shirts-09-light-green-check'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-SHI-09-LIGHT-GREEN-CHECK-XL')::uuid,id,'DRV-SHI-09-LIGHT-GREEN-CHECK-XL','XL','As shown','#111111',0 from public.products where slug='drive-shirts-09-light-green-check'
on conflict (sku) do nothing;
insert into public.products (id,department_id,category_id,brand,name,slug,description,base_price,compare_at_price,sku,is_featured,is_active,rating_avg,rating_count)
select md5('shop13-drive-drive-shirts-10-white-grey-check')::uuid,d.id,c.id,'Manjit Collections','White Grey Check Shirt','drive-shirts-10-white-grey-check','White Grey Check Shirt from Manjit Collections. Front and back views shown.',999,1499,'DRV-SHI-10-WHITE-GREY-CHECK',false,true,0,0
from public.departments d join public.categories c on c.department_id=d.id and c.slug='shirts' where d.slug='men'
on conflict (slug) do update set name=excluded.name,base_price=excluded.base_price,compare_at_price=excluded.compare_at_price,is_active=true;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1ISQxFqwKjaw4q4nC2U9pmKR8CaISWo_U')::uuid,id,'https://drive.google.com/thumbnail?id=1ISQxFqwKjaw4q4nC2U9pmKR8CaISWo_U&sz=w1200','White Grey Check Shirt photoshoot view',0,true from public.products where slug='drive-shirts-10-white-grey-check'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-SHI-10-WHITE-GREY-CHECK-S')::uuid,id,'DRV-SHI-10-WHITE-GREY-CHECK-S','S','As shown','#111111',0 from public.products where slug='drive-shirts-10-white-grey-check'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-SHI-10-WHITE-GREY-CHECK-M')::uuid,id,'DRV-SHI-10-WHITE-GREY-CHECK-M','M','As shown','#111111',0 from public.products where slug='drive-shirts-10-white-grey-check'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-SHI-10-WHITE-GREY-CHECK-L')::uuid,id,'DRV-SHI-10-WHITE-GREY-CHECK-L','L','As shown','#111111',0 from public.products where slug='drive-shirts-10-white-grey-check'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-SHI-10-WHITE-GREY-CHECK-XL')::uuid,id,'DRV-SHI-10-WHITE-GREY-CHECK-XL','XL','As shown','#111111',0 from public.products where slug='drive-shirts-10-white-grey-check'
on conflict (sku) do nothing;
insert into public.products (id,department_id,category_id,brand,name,slug,description,base_price,compare_at_price,sku,is_featured,is_active,rating_avg,rating_count)
