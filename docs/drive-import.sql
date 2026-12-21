-- Drive catalog import 21 Dec 2026: 333 photos, front primary/back gallery.
-- Prices are sensible starting prices, admin-editable. Storage anon upload was RLS 403,
-- so Drive thumbnail URLs (w1200) are stored in product_images.storage_path.
begin;
insert into public.categories (id,department_id,slug,name,image_path,sort_order)
select md5('shop13-category-men-lowers')::uuid,id,'lowers','Lowers','categories/men-lowers.jpg',7 from public.departments where slug='men'
on conflict (department_id,slug) do nothing;
-- Women/Kids dummy seed archive (rows kept, reversible).
update public.products set is_active=false where department_id in (select id from public.departments where slug in ('women','kids'));
-- Old men dummy seed archive too: Drive catalog replaces it.
update public.products set is_active=false where sku like 'S13-%';
insert into public.products (id,department_id,category_id,brand,name,slug,description,base_price,compare_at_price,sku,is_featured,is_active,rating_avg,rating_count)
select md5('shop13-drive-drive-shirts-01-green-navy-check')::uuid,d.id,c.id,'Manjit Collections','Green Navy Check Shirt','drive-shirts-01-green-navy-check','Green Navy Check Shirt from Manjit Collections. Front and back views shown.',999,1499,'DRV-SHI-01-GREEN-NAVY-CHECK',false,true,0,0
from public.departments d join public.categories c on c.department_id=d.id and c.slug='shirts' where d.slug='men'
on conflict (slug) do update set name=excluded.name,base_price=excluded.base_price,compare_at_price=excluded.compare_at_price,is_active=true;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1puHlTw7sQSqOINTL_2ELFD9D4FFX4mK5')::uuid,id,'https://drive.google.com/thumbnail?id=1puHlTw7sQSqOINTL_2ELFD9D4FFX4mK5&sz=w1200','Green Navy Check Shirt front view',0,true from public.products where slug='drive-shirts-01-green-navy-check'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1RDd40Cac_A8L3REMSLnOQvphuL49pLSz')::uuid,id,'https://drive.google.com/thumbnail?id=1RDd40Cac_A8L3REMSLnOQvphuL49pLSz&sz=w1200','Green Navy Check Shirt back view',1,false from public.products where slug='drive-shirts-01-green-navy-check'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1nvv3vk1tgUo6z_1Zc_92Uk4cc_SAREOz')::uuid,id,'https://drive.google.com/thumbnail?id=1nvv3vk1tgUo6z_1Zc_92Uk4cc_SAREOz&sz=w1200','Green Navy Check Shirt collar-cuff view',2,false from public.products where slug='drive-shirts-01-green-navy-check'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-12TixRm16fAwhAGZzZAPI351odp6eCetK')::uuid,id,'https://drive.google.com/thumbnail?id=12TixRm16fAwhAGZzZAPI351odp6eCetK&sz=w1200','Green Navy Check Shirt fabric view',3,false from public.products where slug='drive-shirts-01-green-navy-check'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-10hvm1Cc29Gf_aLfpIWkgRNT0SkQu7tVy')::uuid,id,'https://drive.google.com/thumbnail?id=10hvm1Cc29Gf_aLfpIWkgRNT0SkQu7tVy&sz=w1200','Green Navy Check Shirt preview view',4,false from public.products where slug='drive-shirts-01-green-navy-check'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-SHI-01-GREEN-NAVY-CHECK-S')::uuid,id,'DRV-SHI-01-GREEN-NAVY-CHECK-S','S','As shown','#111111',0 from public.products where slug='drive-shirts-01-green-navy-check'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-SHI-01-GREEN-NAVY-CHECK-M')::uuid,id,'DRV-SHI-01-GREEN-NAVY-CHECK-M','M','As shown','#111111',0 from public.products where slug='drive-shirts-01-green-navy-check'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-SHI-01-GREEN-NAVY-CHECK-L')::uuid,id,'DRV-SHI-01-GREEN-NAVY-CHECK-L','L','As shown','#111111',0 from public.products where slug='drive-shirts-01-green-navy-check'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-SHI-01-GREEN-NAVY-CHECK-XL')::uuid,id,'DRV-SHI-01-GREEN-NAVY-CHECK-XL','XL','As shown','#111111',0 from public.products where slug='drive-shirts-01-green-navy-check'
on conflict (sku) do nothing;
insert into public.products (id,department_id,category_id,brand,name,slug,description,base_price,compare_at_price,sku,is_featured,is_active,rating_avg,rating_count)
select md5('shop13-drive-drive-shirts-02-red-small-check')::uuid,d.id,c.id,'Manjit Collections','Red Small Check Shirt','drive-shirts-02-red-small-check','Red Small Check Shirt from Manjit Collections. Front and back views shown.',999,1499,'DRV-SHI-02-RED-SMALL-CHECK',false,true,0,0
from public.departments d join public.categories c on c.department_id=d.id and c.slug='shirts' where d.slug='men'
on conflict (slug) do update set name=excluded.name,base_price=excluded.base_price,compare_at_price=excluded.compare_at_price,is_active=true;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1d3uErN0GqWn64kfJF3QoQDZWkKH9hgGU')::uuid,id,'https://drive.google.com/thumbnail?id=1d3uErN0GqWn64kfJF3QoQDZWkKH9hgGU&sz=w1200','Red Small Check Shirt photoshoot view',0,true from public.products where slug='drive-shirts-02-red-small-check'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-SHI-02-RED-SMALL-CHECK-S')::uuid,id,'DRV-SHI-02-RED-SMALL-CHECK-S','S','As shown','#111111',0 from public.products where slug='drive-shirts-02-red-small-check'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-SHI-02-RED-SMALL-CHECK-M')::uuid,id,'DRV-SHI-02-RED-SMALL-CHECK-M','M','As shown','#111111',0 from public.products where slug='drive-shirts-02-red-small-check'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-SHI-02-RED-SMALL-CHECK-L')::uuid,id,'DRV-SHI-02-RED-SMALL-CHECK-L','L','As shown','#111111',0 from public.products where slug='drive-shirts-02-red-small-check'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-SHI-02-RED-SMALL-CHECK-XL')::uuid,id,'DRV-SHI-02-RED-SMALL-CHECK-XL','XL','As shown','#111111',0 from public.products where slug='drive-shirts-02-red-small-check'
on conflict (sku) do nothing;
insert into public.products (id,department_id,category_id,brand,name,slug,description,base_price,compare_at_price,sku,is_featured,is_active,rating_avg,rating_count)
select md5('shop13-drive-drive-shirts-03-navy-grid-check')::uuid,d.id,c.id,'Manjit Collections','Navy Grid Check Shirt','drive-shirts-03-navy-grid-check','Navy Grid Check Shirt from Manjit Collections. Front and back views shown.',999,1499,'DRV-SHI-03-NAVY-GRID-CHECK',false,true,0,0
from public.departments d join public.categories c on c.department_id=d.id and c.slug='shirts' where d.slug='men'
on conflict (slug) do update set name=excluded.name,base_price=excluded.base_price,compare_at_price=excluded.compare_at_price,is_active=true;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1nwidvSW0e4EqixiL-aOE7sEDZEDFjFnu')::uuid,id,'https://drive.google.com/thumbnail?id=1nwidvSW0e4EqixiL-aOE7sEDZEDFjFnu&sz=w1200','Navy Grid Check Shirt photoshoot view',0,true from public.products where slug='drive-shirts-03-navy-grid-check'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-SHI-03-NAVY-GRID-CHECK-S')::uuid,id,'DRV-SHI-03-NAVY-GRID-CHECK-S','S','As shown','#111111',0 from public.products where slug='drive-shirts-03-navy-grid-check'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-SHI-03-NAVY-GRID-CHECK-M')::uuid,id,'DRV-SHI-03-NAVY-GRID-CHECK-M','M','As shown','#111111',0 from public.products where slug='drive-shirts-03-navy-grid-check'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-SHI-03-NAVY-GRID-CHECK-L')::uuid,id,'DRV-SHI-03-NAVY-GRID-CHECK-L','L','As shown','#111111',0 from public.products where slug='drive-shirts-03-navy-grid-check'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-SHI-03-NAVY-GRID-CHECK-XL')::uuid,id,'DRV-SHI-03-NAVY-GRID-CHECK-XL','XL','As shown','#111111',0 from public.products where slug='drive-shirts-03-navy-grid-check'
on conflict (sku) do nothing;
insert into public.products (id,department_id,category_id,brand,name,slug,description,base_price,compare_at_price,sku,is_featured,is_active,rating_avg,rating_count)
select md5('shop13-drive-drive-shirts-04-brown-check')::uuid,d.id,c.id,'Manjit Collections','Brown Check Shirt','drive-shirts-04-brown-check','Brown Check Shirt from Manjit Collections. Front and back views shown.',999,1499,'DRV-SHI-04-BROWN-CHECK',false,true,0,0
from public.departments d join public.categories c on c.department_id=d.id and c.slug='shirts' where d.slug='men'
on conflict (slug) do update set name=excluded.name,base_price=excluded.base_price,compare_at_price=excluded.compare_at_price,is_active=true;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-16_YSGVwOTtBXMbM6BNETeiLLC6KE-2DV')::uuid,id,'https://drive.google.com/thumbnail?id=16_YSGVwOTtBXMbM6BNETeiLLC6KE-2DV&sz=w1200','Brown Check Shirt photoshoot view',0,true from public.products where slug='drive-shirts-04-brown-check'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-SHI-04-BROWN-CHECK-S')::uuid,id,'DRV-SHI-04-BROWN-CHECK-S','S','As shown','#111111',0 from public.products where slug='drive-shirts-04-brown-check'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-SHI-04-BROWN-CHECK-M')::uuid,id,'DRV-SHI-04-BROWN-CHECK-M','M','As shown','#111111',0 from public.products where slug='drive-shirts-04-brown-check'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-SHI-04-BROWN-CHECK-L')::uuid,id,'DRV-SHI-04-BROWN-CHECK-L','L','As shown','#111111',0 from public.products where slug='drive-shirts-04-brown-check'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-SHI-04-BROWN-CHECK-XL')::uuid,id,'DRV-SHI-04-BROWN-CHECK-XL','XL','As shown','#111111',0 from public.products where slug='drive-shirts-04-brown-check'
on conflict (sku) do nothing;
insert into public.products (id,department_id,category_id,brand,name,slug,description,base_price,compare_at_price,sku,is_featured,is_active,rating_avg,rating_count)
select md5('shop13-drive-drive-shirts-05-light-blue-check')::uuid,d.id,c.id,'Manjit Collections','Light Blue Check Shirt','drive-shirts-05-light-blue-check','Light Blue Check Shirt from Manjit Collections. Front and back views shown.',999,1499,'DRV-SHI-05-LIGHT-BLUE-CHECK',false,true,0,0
from public.departments d join public.categories c on c.department_id=d.id and c.slug='shirts' where d.slug='men'
on conflict (slug) do update set name=excluded.name,base_price=excluded.base_price,compare_at_price=excluded.compare_at_price,is_active=true;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1H6oGVcihzxOEmR7mvduDHV86-1pvnYkA')::uuid,id,'https://drive.google.com/thumbnail?id=1H6oGVcihzxOEmR7mvduDHV86-1pvnYkA&sz=w1200','Light Blue Check Shirt photoshoot view',0,true from public.products where slug='drive-shirts-05-light-blue-check'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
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
select md5('shop13-drive-drive-shirts-11-mustard-check')::uuid,d.id,c.id,'Manjit Collections','Mustard Check Shirt','drive-shirts-11-mustard-check','Mustard Check Shirt from Manjit Collections. Front and back views shown.',999,1499,'DRV-SHI-11-MUSTARD-CHECK',false,true,0,0
from public.departments d join public.categories c on c.department_id=d.id and c.slug='shirts' where d.slug='men'
on conflict (slug) do update set name=excluded.name,base_price=excluded.base_price,compare_at_price=excluded.compare_at_price,is_active=true;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1SpbYpMcyV29CwBVGnQhDtOAu_b6Wva47')::uuid,id,'https://drive.google.com/thumbnail?id=1SpbYpMcyV29CwBVGnQhDtOAu_b6Wva47&sz=w1200','Mustard Check Shirt photoshoot view',0,true from public.products where slug='drive-shirts-11-mustard-check'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-SHI-11-MUSTARD-CHECK-S')::uuid,id,'DRV-SHI-11-MUSTARD-CHECK-S','S','As shown','#111111',0 from public.products where slug='drive-shirts-11-mustard-check'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-SHI-11-MUSTARD-CHECK-M')::uuid,id,'DRV-SHI-11-MUSTARD-CHECK-M','M','As shown','#111111',0 from public.products where slug='drive-shirts-11-mustard-check'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-SHI-11-MUSTARD-CHECK-L')::uuid,id,'DRV-SHI-11-MUSTARD-CHECK-L','L','As shown','#111111',0 from public.products where slug='drive-shirts-11-mustard-check'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-SHI-11-MUSTARD-CHECK-XL')::uuid,id,'DRV-SHI-11-MUSTARD-CHECK-XL','XL','As shown','#111111',0 from public.products where slug='drive-shirts-11-mustard-check'
on conflict (sku) do nothing;
insert into public.products (id,department_id,category_id,brand,name,slug,description,base_price,compare_at_price,sku,is_featured,is_active,rating_avg,rating_count)
select md5('shop13-drive-drive-shirts-12-red-blue-check')::uuid,d.id,c.id,'Manjit Collections','Red Blue Check Shirt','drive-shirts-12-red-blue-check','Red Blue Check Shirt from Manjit Collections. Front and back views shown.',999,1499,'DRV-SHI-12-RED-BLUE-CHECK',false,true,0,0
from public.departments d join public.categories c on c.department_id=d.id and c.slug='shirts' where d.slug='men'
on conflict (slug) do update set name=excluded.name,base_price=excluded.base_price,compare_at_price=excluded.compare_at_price,is_active=true;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1wqYRYmN8nJqGSj9DbDz1dVzWshGKPvQv')::uuid,id,'https://drive.google.com/thumbnail?id=1wqYRYmN8nJqGSj9DbDz1dVzWshGKPvQv&sz=w1200','Red Blue Check Shirt photoshoot view',0,true from public.products where slug='drive-shirts-12-red-blue-check'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-SHI-12-RED-BLUE-CHECK-S')::uuid,id,'DRV-SHI-12-RED-BLUE-CHECK-S','S','As shown','#111111',0 from public.products where slug='drive-shirts-12-red-blue-check'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-SHI-12-RED-BLUE-CHECK-M')::uuid,id,'DRV-SHI-12-RED-BLUE-CHECK-M','M','As shown','#111111',0 from public.products where slug='drive-shirts-12-red-blue-check'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-SHI-12-RED-BLUE-CHECK-L')::uuid,id,'DRV-SHI-12-RED-BLUE-CHECK-L','L','As shown','#111111',0 from public.products where slug='drive-shirts-12-red-blue-check'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-SHI-12-RED-BLUE-CHECK-XL')::uuid,id,'DRV-SHI-12-RED-BLUE-CHECK-XL','XL','As shown','#111111',0 from public.products where slug='drive-shirts-12-red-blue-check'
on conflict (sku) do nothing;
insert into public.products (id,department_id,category_id,brand,name,slug,description,base_price,compare_at_price,sku,is_featured,is_active,rating_avg,rating_count)
select md5('shop13-drive-drive-shirts-13-red-navy-white-check')::uuid,d.id,c.id,'Manjit Collections','Red Navy White Check Shirt','drive-shirts-13-red-navy-white-check','Red Navy White Check Shirt from Manjit Collections. Front and back views shown.',999,1499,'DRV-SHI-13-RED-NAVY-WHITE-CHECK',false,true,0,0
from public.departments d join public.categories c on c.department_id=d.id and c.slug='shirts' where d.slug='men'
on conflict (slug) do update set name=excluded.name,base_price=excluded.base_price,compare_at_price=excluded.compare_at_price,is_active=true;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1Td9bNfL_fPNJ0k26Tchvu4nwLma6JUIR')::uuid,id,'https://drive.google.com/thumbnail?id=1Td9bNfL_fPNJ0k26Tchvu4nwLma6JUIR&sz=w1200','Red Navy White Check Shirt photoshoot view',0,true from public.products where slug='drive-shirts-13-red-navy-white-check'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-SHI-13-RED-NAVY-WHITE-CHECK-S')::uuid,id,'DRV-SHI-13-RED-NAVY-WHITE-CHECK-S','S','As shown','#111111',0 from public.products where slug='drive-shirts-13-red-navy-white-check'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-SHI-13-RED-NAVY-WHITE-CHECK-M')::uuid,id,'DRV-SHI-13-RED-NAVY-WHITE-CHECK-M','M','As shown','#111111',0 from public.products where slug='drive-shirts-13-red-navy-white-check'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-SHI-13-RED-NAVY-WHITE-CHECK-L')::uuid,id,'DRV-SHI-13-RED-NAVY-WHITE-CHECK-L','L','As shown','#111111',0 from public.products where slug='drive-shirts-13-red-navy-white-check'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-SHI-13-RED-NAVY-WHITE-CHECK-XL')::uuid,id,'DRV-SHI-13-RED-NAVY-WHITE-CHECK-XL','XL','As shown','#111111',0 from public.products where slug='drive-shirts-13-red-navy-white-check'
on conflict (sku) do nothing;
insert into public.products (id,department_id,category_id,brand,name,slug,description,base_price,compare_at_price,sku,is_featured,is_active,rating_avg,rating_count)
select md5('shop13-drive-drive-shirts-14-blue-check')::uuid,d.id,c.id,'Manjit Collections','Blue Check Shirt','drive-shirts-14-blue-check','Blue Check Shirt from Manjit Collections. Front and back views shown.',999,1499,'DRV-SHI-14-BLUE-CHECK',false,true,0,0
from public.departments d join public.categories c on c.department_id=d.id and c.slug='shirts' where d.slug='men'
on conflict (slug) do update set name=excluded.name,base_price=excluded.base_price,compare_at_price=excluded.compare_at_price,is_active=true;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1EZM7PqFsYw0QuhbWlXAoap6gTlsnHcyL')::uuid,id,'https://drive.google.com/thumbnail?id=1EZM7PqFsYw0QuhbWlXAoap6gTlsnHcyL&sz=w1200','Blue Check Shirt photoshoot view',0,true from public.products where slug='drive-shirts-14-blue-check'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-SHI-14-BLUE-CHECK-S')::uuid,id,'DRV-SHI-14-BLUE-CHECK-S','S','As shown','#111111',0 from public.products where slug='drive-shirts-14-blue-check'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-SHI-14-BLUE-CHECK-M')::uuid,id,'DRV-SHI-14-BLUE-CHECK-M','M','As shown','#111111',0 from public.products where slug='drive-shirts-14-blue-check'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-SHI-14-BLUE-CHECK-L')::uuid,id,'DRV-SHI-14-BLUE-CHECK-L','L','As shown','#111111',0 from public.products where slug='drive-shirts-14-blue-check'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-SHI-14-BLUE-CHECK-XL')::uuid,id,'DRV-SHI-14-BLUE-CHECK-XL','XL','As shown','#111111',0 from public.products where slug='drive-shirts-14-blue-check'
on conflict (sku) do nothing;
insert into public.products (id,department_id,category_id,brand,name,slug,description,base_price,compare_at_price,sku,is_featured,is_active,rating_avg,rating_count)
select md5('shop13-drive-drive-shirts-15-green-gingham-check')::uuid,d.id,c.id,'Manjit Collections','Green Gingham Check Shirt','drive-shirts-15-green-gingham-check','Green Gingham Check Shirt from Manjit Collections. Front and back views shown.',999,1499,'DRV-SHI-15-GREEN-GINGHAM-CHECK',false,true,0,0
from public.departments d join public.categories c on c.department_id=d.id and c.slug='shirts' where d.slug='men'
on conflict (slug) do update set name=excluded.name,base_price=excluded.base_price,compare_at_price=excluded.compare_at_price,is_active=true;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1UYCB1d1sqg35VMHtSKxMy_k7gApEvE9x')::uuid,id,'https://drive.google.com/thumbnail?id=1UYCB1d1sqg35VMHtSKxMy_k7gApEvE9x&sz=w1200','Green Gingham Check Shirt photoshoot view',0,true from public.products where slug='drive-shirts-15-green-gingham-check'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-SHI-15-GREEN-GINGHAM-CHECK-S')::uuid,id,'DRV-SHI-15-GREEN-GINGHAM-CHECK-S','S','As shown','#111111',0 from public.products where slug='drive-shirts-15-green-gingham-check'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-SHI-15-GREEN-GINGHAM-CHECK-M')::uuid,id,'DRV-SHI-15-GREEN-GINGHAM-CHECK-M','M','As shown','#111111',0 from public.products where slug='drive-shirts-15-green-gingham-check'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-SHI-15-GREEN-GINGHAM-CHECK-L')::uuid,id,'DRV-SHI-15-GREEN-GINGHAM-CHECK-L','L','As shown','#111111',0 from public.products where slug='drive-shirts-15-green-gingham-check'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-SHI-15-GREEN-GINGHAM-CHECK-XL')::uuid,id,'DRV-SHI-15-GREEN-GINGHAM-CHECK-XL','XL','As shown','#111111',0 from public.products where slug='drive-shirts-15-green-gingham-check'
on conflict (sku) do nothing;
insert into public.products (id,department_id,category_id,brand,name,slug,description,base_price,compare_at_price,sku,is_featured,is_active,rating_avg,rating_count)
select md5('shop13-drive-drive-shirts-16-dark-brown-check')::uuid,d.id,c.id,'Manjit Collections','Dark Brown Check Shirt','drive-shirts-16-dark-brown-check','Dark Brown Check Shirt from Manjit Collections. Front and back views shown.',999,1499,'DRV-SHI-16-DARK-BROWN-CHECK',false,true,0,0
from public.departments d join public.categories c on c.department_id=d.id and c.slug='shirts' where d.slug='men'
on conflict (slug) do update set name=excluded.name,base_price=excluded.base_price,compare_at_price=excluded.compare_at_price,is_active=true;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1o_9Fms5K-yyoVpDpXdQJ6Ii9ASsvZoAT')::uuid,id,'https://drive.google.com/thumbnail?id=1o_9Fms5K-yyoVpDpXdQJ6Ii9ASsvZoAT&sz=w1200','Dark Brown Check Shirt photoshoot view',0,true from public.products where slug='drive-shirts-16-dark-brown-check'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-SHI-16-DARK-BROWN-CHECK-S')::uuid,id,'DRV-SHI-16-DARK-BROWN-CHECK-S','S','As shown','#111111',0 from public.products where slug='drive-shirts-16-dark-brown-check'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-SHI-16-DARK-BROWN-CHECK-M')::uuid,id,'DRV-SHI-16-DARK-BROWN-CHECK-M','M','As shown','#111111',0 from public.products where slug='drive-shirts-16-dark-brown-check'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-SHI-16-DARK-BROWN-CHECK-L')::uuid,id,'DRV-SHI-16-DARK-BROWN-CHECK-L','L','As shown','#111111',0 from public.products where slug='drive-shirts-16-dark-brown-check'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-SHI-16-DARK-BROWN-CHECK-XL')::uuid,id,'DRV-SHI-16-DARK-BROWN-CHECK-XL','XL','As shown','#111111',0 from public.products where slug='drive-shirts-16-dark-brown-check'
on conflict (sku) do nothing;
insert into public.products (id,department_id,category_id,brand,name,slug,description,base_price,compare_at_price,sku,is_featured,is_active,rating_avg,rating_count)
select md5('shop13-drive-drive-shirts-17-red-tartan-check')::uuid,d.id,c.id,'Manjit Collections','Red Tartan Check Shirt','drive-shirts-17-red-tartan-check','Red Tartan Check Shirt from Manjit Collections. Front and back views shown.',999,1499,'DRV-SHI-17-RED-TARTAN-CHECK',false,true,0,0
from public.departments d join public.categories c on c.department_id=d.id and c.slug='shirts' where d.slug='men'
on conflict (slug) do update set name=excluded.name,base_price=excluded.base_price,compare_at_price=excluded.compare_at_price,is_active=true;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1gFjGZd6uEppThro1KyRbk7G-BqaA-q60')::uuid,id,'https://drive.google.com/thumbnail?id=1gFjGZd6uEppThro1KyRbk7G-BqaA-q60&sz=w1200','Red Tartan Check Shirt photoshoot view',0,true from public.products where slug='drive-shirts-17-red-tartan-check'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-SHI-17-RED-TARTAN-CHECK-S')::uuid,id,'DRV-SHI-17-RED-TARTAN-CHECK-S','S','As shown','#111111',0 from public.products where slug='drive-shirts-17-red-tartan-check'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-SHI-17-RED-TARTAN-CHECK-M')::uuid,id,'DRV-SHI-17-RED-TARTAN-CHECK-M','M','As shown','#111111',0 from public.products where slug='drive-shirts-17-red-tartan-check'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-SHI-17-RED-TARTAN-CHECK-L')::uuid,id,'DRV-SHI-17-RED-TARTAN-CHECK-L','L','As shown','#111111',0 from public.products where slug='drive-shirts-17-red-tartan-check'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-SHI-17-RED-TARTAN-CHECK-XL')::uuid,id,'DRV-SHI-17-RED-TARTAN-CHECK-XL','XL','As shown','#111111',0 from public.products where slug='drive-shirts-17-red-tartan-check'
on conflict (sku) do nothing;
insert into public.products (id,department_id,category_id,brand,name,slug,description,base_price,compare_at_price,sku,is_featured,is_active,rating_avg,rating_count)
select md5('shop13-drive-drive-shirts-18-navy-red-white-check')::uuid,d.id,c.id,'Manjit Collections','Navy Red White Check Shirt','drive-shirts-18-navy-red-white-check','Navy Red White Check Shirt from Manjit Collections. Front and back views shown.',999,1499,'DRV-SHI-18-NAVY-RED-WHITE-CHECK',false,true,0,0
from public.departments d join public.categories c on c.department_id=d.id and c.slug='shirts' where d.slug='men'
on conflict (slug) do update set name=excluded.name,base_price=excluded.base_price,compare_at_price=excluded.compare_at_price,is_active=true;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1voVpka1NxL08XOLzfMLRVV7sLstqqDBS')::uuid,id,'https://drive.google.com/thumbnail?id=1voVpka1NxL08XOLzfMLRVV7sLstqqDBS&sz=w1200','Navy Red White Check Shirt photoshoot view',0,true from public.products where slug='drive-shirts-18-navy-red-white-check'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-SHI-18-NAVY-RED-WHITE-CHECK-S')::uuid,id,'DRV-SHI-18-NAVY-RED-WHITE-CHECK-S','S','As shown','#111111',0 from public.products where slug='drive-shirts-18-navy-red-white-check'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-SHI-18-NAVY-RED-WHITE-CHECK-M')::uuid,id,'DRV-SHI-18-NAVY-RED-WHITE-CHECK-M','M','As shown','#111111',0 from public.products where slug='drive-shirts-18-navy-red-white-check'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-SHI-18-NAVY-RED-WHITE-CHECK-L')::uuid,id,'DRV-SHI-18-NAVY-RED-WHITE-CHECK-L','L','As shown','#111111',0 from public.products where slug='drive-shirts-18-navy-red-white-check'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-SHI-18-NAVY-RED-WHITE-CHECK-XL')::uuid,id,'DRV-SHI-18-NAVY-RED-WHITE-CHECK-XL','XL','As shown','#111111',0 from public.products where slug='drive-shirts-18-navy-red-white-check'
on conflict (sku) do nothing;
insert into public.products (id,department_id,category_id,brand,name,slug,description,base_price,compare_at_price,sku,is_featured,is_active,rating_avg,rating_count)
select md5('shop13-drive-drive-jackets-01-black')::uuid,d.id,c.id,'Manjit Collections','Black Jacket','drive-jackets-01-black','Black Jacket from Manjit Collections. Front and back views shown.',2499,3499,'DRV-JAC-01-BLACK',false,true,0,0
from public.departments d join public.categories c on c.department_id=d.id and c.slug='jackets' where d.slug='men'
on conflict (slug) do update set name=excluded.name,base_price=excluded.base_price,compare_at_price=excluded.compare_at_price,is_active=true;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1yH7fP1_WeQvJZuy-UD3wB9vkfN3Vc3K-')::uuid,id,'https://drive.google.com/thumbnail?id=1yH7fP1_WeQvJZuy-UD3wB9vkfN3Vc3K-&sz=w1200','Black Jacket front view',0,true from public.products where slug='drive-jackets-01-black'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1mWBYVmZvfH-10apiJpJjgowwkUZlciP8')::uuid,id,'https://drive.google.com/thumbnail?id=1mWBYVmZvfH-10apiJpJjgowwkUZlciP8&sz=w1200','Black Jacket photoshoot view',1,false from public.products where slug='drive-jackets-01-black'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1Uk8MWOeXsFwKXo_OpTUi9VOsVkSFuIZi')::uuid,id,'https://drive.google.com/thumbnail?id=1Uk8MWOeXsFwKXo_OpTUi9VOsVkSFuIZi&sz=w1200','Black Jacket back view',2,false from public.products where slug='drive-jackets-01-black'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1X72a07h0Ph0ovi_ZdwCLW_WKtDUXUuDu')::uuid,id,'https://drive.google.com/thumbnail?id=1X72a07h0Ph0ovi_ZdwCLW_WKtDUXUuDu&sz=w1200','Black Jacket accessories view',3,false from public.products where slug='drive-jackets-01-black'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1n3-LPYrAZqehY0XeuWS0oWXUIlyHvtHN')::uuid,id,'https://drive.google.com/thumbnail?id=1n3-LPYrAZqehY0XeuWS0oWXUIlyHvtHN&sz=w1200','Black Jacket collar view',4,false from public.products where slug='drive-jackets-01-black'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-12SAm5Knnbe5-_vyGPsvjWkZxat09x1HZ')::uuid,id,'https://drive.google.com/thumbnail?id=12SAm5Knnbe5-_vyGPsvjWkZxat09x1HZ&sz=w1200','Black Jacket cuff view',5,false from public.products where slug='drive-jackets-01-black'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1iJM3_kCbzwi-H03ADkEdBN2cFUaLmoBo')::uuid,id,'https://drive.google.com/thumbnail?id=1iJM3_kCbzwi-H03ADkEdBN2cFUaLmoBo&sz=w1200','Black Jacket fabric view',6,false from public.products where slug='drive-jackets-01-black'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1uIj0A0IV4J7utJmSAP4h5ynkHPTwZ1Xd')::uuid,id,'https://drive.google.com/thumbnail?id=1uIj0A0IV4J7utJmSAP4h5ynkHPTwZ1Xd&sz=w1200','Black Jacket inner view',7,false from public.products where slug='drive-jackets-01-black'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-JAC-01-BLACK-S')::uuid,id,'DRV-JAC-01-BLACK-S','S','As shown','#111111',0 from public.products where slug='drive-jackets-01-black'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-JAC-01-BLACK-M')::uuid,id,'DRV-JAC-01-BLACK-M','M','As shown','#111111',0 from public.products where slug='drive-jackets-01-black'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-JAC-01-BLACK-L')::uuid,id,'DRV-JAC-01-BLACK-L','L','As shown','#111111',0 from public.products where slug='drive-jackets-01-black'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-JAC-01-BLACK-XL')::uuid,id,'DRV-JAC-01-BLACK-XL','XL','As shown','#111111',0 from public.products where slug='drive-jackets-01-black'
on conflict (sku) do nothing;
insert into public.products (id,department_id,category_id,brand,name,slug,description,base_price,compare_at_price,sku,is_featured,is_active,rating_avg,rating_count)
select md5('shop13-drive-drive-jackets-02-tan-navy')::uuid,d.id,c.id,'Manjit Collections','Tan Navy Jacket','drive-jackets-02-tan-navy','Tan Navy Jacket from Manjit Collections. Front and back views shown.',2499,3499,'DRV-JAC-02-TAN-NAVY',false,true,0,0
from public.departments d join public.categories c on c.department_id=d.id and c.slug='jackets' where d.slug='men'
on conflict (slug) do update set name=excluded.name,base_price=excluded.base_price,compare_at_price=excluded.compare_at_price,is_active=true;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1jN8TqcDhAaCwnVmZYn0dmzfSr14UHaMI')::uuid,id,'https://drive.google.com/thumbnail?id=1jN8TqcDhAaCwnVmZYn0dmzfSr14UHaMI&sz=w1200','Tan Navy Jacket front view',0,true from public.products where slug='drive-jackets-02-tan-navy'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1tja7Wl88j0XavprtFJqCZ_1aYNEGWa2R')::uuid,id,'https://drive.google.com/thumbnail?id=1tja7Wl88j0XavprtFJqCZ_1aYNEGWa2R&sz=w1200','Tan Navy Jacket photoshoot view',1,false from public.products where slug='drive-jackets-02-tan-navy'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1Njgu5uZddMuuVtsiJKc5-o79AX5Dscqc')::uuid,id,'https://drive.google.com/thumbnail?id=1Njgu5uZddMuuVtsiJKc5-o79AX5Dscqc&sz=w1200','Tan Navy Jacket back view',2,false from public.products where slug='drive-jackets-02-tan-navy'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1JW1KzWrxjuY5QeuET9Ue2bV7IkCcD-Mz')::uuid,id,'https://drive.google.com/thumbnail?id=1JW1KzWrxjuY5QeuET9Ue2bV7IkCcD-Mz&sz=w1200','Tan Navy Jacket accessories view',3,false from public.products where slug='drive-jackets-02-tan-navy'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1KJIcxSv9IGe5zYin8fHwPRpd7ytdXGwe')::uuid,id,'https://drive.google.com/thumbnail?id=1KJIcxSv9IGe5zYin8fHwPRpd7ytdXGwe&sz=w1200','Tan Navy Jacket collar view',4,false from public.products where slug='drive-jackets-02-tan-navy'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1-zsqEq1vxxiBh8i8pa6_a_s1Et21tvUM')::uuid,id,'https://drive.google.com/thumbnail?id=1-zsqEq1vxxiBh8i8pa6_a_s1Et21tvUM&sz=w1200','Tan Navy Jacket cuff view',5,false from public.products where slug='drive-jackets-02-tan-navy'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1Bde7y_xqciCLGY2e38xUsdEPVYSxkfj0')::uuid,id,'https://drive.google.com/thumbnail?id=1Bde7y_xqciCLGY2e38xUsdEPVYSxkfj0&sz=w1200','Tan Navy Jacket fabric view',6,false from public.products where slug='drive-jackets-02-tan-navy'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1iD7iNJHtBL7O8BSB38Nuwlo4TqOR9Fwh')::uuid,id,'https://drive.google.com/thumbnail?id=1iD7iNJHtBL7O8BSB38Nuwlo4TqOR9Fwh&sz=w1200','Tan Navy Jacket inner view',7,false from public.products where slug='drive-jackets-02-tan-navy'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-JAC-02-TAN-NAVY-S')::uuid,id,'DRV-JAC-02-TAN-NAVY-S','S','As shown','#111111',0 from public.products where slug='drive-jackets-02-tan-navy'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-JAC-02-TAN-NAVY-M')::uuid,id,'DRV-JAC-02-TAN-NAVY-M','M','As shown','#111111',0 from public.products where slug='drive-jackets-02-tan-navy'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-JAC-02-TAN-NAVY-L')::uuid,id,'DRV-JAC-02-TAN-NAVY-L','L','As shown','#111111',0 from public.products where slug='drive-jackets-02-tan-navy'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-JAC-02-TAN-NAVY-XL')::uuid,id,'DRV-JAC-02-TAN-NAVY-XL','XL','As shown','#111111',0 from public.products where slug='drive-jackets-02-tan-navy'
on conflict (sku) do nothing;
insert into public.products (id,department_id,category_id,brand,name,slug,description,base_price,compare_at_price,sku,is_featured,is_active,rating_avg,rating_count)
select md5('shop13-drive-drive-jackets-03-grey-black')::uuid,d.id,c.id,'Manjit Collections','Grey Black Jacket','drive-jackets-03-grey-black','Grey Black Jacket from Manjit Collections. Front and back views shown.',2499,3499,'DRV-JAC-03-GREY-BLACK',false,true,0,0
from public.departments d join public.categories c on c.department_id=d.id and c.slug='jackets' where d.slug='men'
on conflict (slug) do update set name=excluded.name,base_price=excluded.base_price,compare_at_price=excluded.compare_at_price,is_active=true;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1X63uMlqFlZPZ983kVxFQOzKIUJ0QsJOT')::uuid,id,'https://drive.google.com/thumbnail?id=1X63uMlqFlZPZ983kVxFQOzKIUJ0QsJOT&sz=w1200','Grey Black Jacket front view',0,true from public.products where slug='drive-jackets-03-grey-black'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1sTt8vnHjRJLfzMKBr92IGB2bZeZvZsee')::uuid,id,'https://drive.google.com/thumbnail?id=1sTt8vnHjRJLfzMKBr92IGB2bZeZvZsee&sz=w1200','Grey Black Jacket photoshoot view',1,false from public.products where slug='drive-jackets-03-grey-black'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1bGqEUzKZS9r4dLF6PRYNZzyyFNUy4LhN')::uuid,id,'https://drive.google.com/thumbnail?id=1bGqEUzKZS9r4dLF6PRYNZzyyFNUy4LhN&sz=w1200','Grey Black Jacket back view',2,false from public.products where slug='drive-jackets-03-grey-black'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1UYwsS541Rf3YdAUNpQmCpPvW8f8m-ve6')::uuid,id,'https://drive.google.com/thumbnail?id=1UYwsS541Rf3YdAUNpQmCpPvW8f8m-ve6&sz=w1200','Grey Black Jacket accessories view',3,false from public.products where slug='drive-jackets-03-grey-black'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1K1zhARnIBIPqmRfADXx1ilfoBdt_vI1G')::uuid,id,'https://drive.google.com/thumbnail?id=1K1zhARnIBIPqmRfADXx1ilfoBdt_vI1G&sz=w1200','Grey Black Jacket collar view',4,false from public.products where slug='drive-jackets-03-grey-black'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1Cp7j2IPZ7otCGyXft21uZpreOjZHAzr3')::uuid,id,'https://drive.google.com/thumbnail?id=1Cp7j2IPZ7otCGyXft21uZpreOjZHAzr3&sz=w1200','Grey Black Jacket cuff view',5,false from public.products where slug='drive-jackets-03-grey-black'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1dpgcps3XHjmlcZcYr3L5-GDq-juzQbjd')::uuid,id,'https://drive.google.com/thumbnail?id=1dpgcps3XHjmlcZcYr3L5-GDq-juzQbjd&sz=w1200','Grey Black Jacket fabric view',6,false from public.products where slug='drive-jackets-03-grey-black'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1-4y__--8GCM2b9M99ctWKOnxb9O3EYVR')::uuid,id,'https://drive.google.com/thumbnail?id=1-4y__--8GCM2b9M99ctWKOnxb9O3EYVR&sz=w1200','Grey Black Jacket inner view',7,false from public.products where slug='drive-jackets-03-grey-black'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-JAC-03-GREY-BLACK-S')::uuid,id,'DRV-JAC-03-GREY-BLACK-S','S','As shown','#111111',0 from public.products where slug='drive-jackets-03-grey-black'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-JAC-03-GREY-BLACK-M')::uuid,id,'DRV-JAC-03-GREY-BLACK-M','M','As shown','#111111',0 from public.products where slug='drive-jackets-03-grey-black'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-JAC-03-GREY-BLACK-L')::uuid,id,'DRV-JAC-03-GREY-BLACK-L','L','As shown','#111111',0 from public.products where slug='drive-jackets-03-grey-black'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-JAC-03-GREY-BLACK-XL')::uuid,id,'DRV-JAC-03-GREY-BLACK-XL','XL','As shown','#111111',0 from public.products where slug='drive-jackets-03-grey-black'
on conflict (sku) do nothing;
insert into public.products (id,department_id,category_id,brand,name,slug,description,base_price,compare_at_price,sku,is_featured,is_active,rating_avg,rating_count)
select md5('shop13-drive-drive-jackets-04-black-olive')::uuid,d.id,c.id,'Manjit Collections','Black Olive Jacket','drive-jackets-04-black-olive','Black Olive Jacket from Manjit Collections. Front and back views shown.',2499,3499,'DRV-JAC-04-BLACK-OLIVE',false,true,0,0
from public.departments d join public.categories c on c.department_id=d.id and c.slug='jackets' where d.slug='men'
on conflict (slug) do update set name=excluded.name,base_price=excluded.base_price,compare_at_price=excluded.compare_at_price,is_active=true;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-10mYH7oMe0aNUqLyVTsKjBzAPVTintriO')::uuid,id,'https://drive.google.com/thumbnail?id=10mYH7oMe0aNUqLyVTsKjBzAPVTintriO&sz=w1200','Black Olive Jacket front view',0,true from public.products where slug='drive-jackets-04-black-olive'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1VKIFxBRC0fmGuK8ccChbqBolQaKPY99v')::uuid,id,'https://drive.google.com/thumbnail?id=1VKIFxBRC0fmGuK8ccChbqBolQaKPY99v&sz=w1200','Black Olive Jacket photoshoot view',1,false from public.products where slug='drive-jackets-04-black-olive'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1qhPWzrwqG-VrT---a2n3766DqOz6PRNv')::uuid,id,'https://drive.google.com/thumbnail?id=1qhPWzrwqG-VrT---a2n3766DqOz6PRNv&sz=w1200','Black Olive Jacket back view',2,false from public.products where slug='drive-jackets-04-black-olive'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1E98gyG4o3p9gAnQVniCtti0QTOHCjQWk')::uuid,id,'https://drive.google.com/thumbnail?id=1E98gyG4o3p9gAnQVniCtti0QTOHCjQWk&sz=w1200','Black Olive Jacket accessories view',3,false from public.products where slug='drive-jackets-04-black-olive'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1UDuDxlLVRu8CV6EJFjkzrXrjavPOlunk')::uuid,id,'https://drive.google.com/thumbnail?id=1UDuDxlLVRu8CV6EJFjkzrXrjavPOlunk&sz=w1200','Black Olive Jacket collar view',4,false from public.products where slug='drive-jackets-04-black-olive'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1TlmZ_uXMXzEkGEn6gkg4p6wgQCGs_UXb')::uuid,id,'https://drive.google.com/thumbnail?id=1TlmZ_uXMXzEkGEn6gkg4p6wgQCGs_UXb&sz=w1200','Black Olive Jacket cuff view',5,false from public.products where slug='drive-jackets-04-black-olive'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1PKxrkwtlltnVUpnm-tkfttkP90BktwCp')::uuid,id,'https://drive.google.com/thumbnail?id=1PKxrkwtlltnVUpnm-tkfttkP90BktwCp&sz=w1200','Black Olive Jacket fabric view',6,false from public.products where slug='drive-jackets-04-black-olive'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1uUT73pRVZ6nzmCeP8yYOhLfBZDfM-se2')::uuid,id,'https://drive.google.com/thumbnail?id=1uUT73pRVZ6nzmCeP8yYOhLfBZDfM-se2&sz=w1200','Black Olive Jacket inner view',7,false from public.products where slug='drive-jackets-04-black-olive'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-JAC-04-BLACK-OLIVE-S')::uuid,id,'DRV-JAC-04-BLACK-OLIVE-S','S','As shown','#111111',0 from public.products where slug='drive-jackets-04-black-olive'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-JAC-04-BLACK-OLIVE-M')::uuid,id,'DRV-JAC-04-BLACK-OLIVE-M','M','As shown','#111111',0 from public.products where slug='drive-jackets-04-black-olive'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-JAC-04-BLACK-OLIVE-L')::uuid,id,'DRV-JAC-04-BLACK-OLIVE-L','L','As shown','#111111',0 from public.products where slug='drive-jackets-04-black-olive'
on conflict (sku) do nothing;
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
select md5('shop13-drive-var-DRV-JAC-09-HALF-BEIGE-ARMHOLE-L')::uuid,id,'DRV-JAC-09-HALF-BEIGE-ARMHOLE-L','L','As shown','#111111',0 from public.products where slug='drive-jackets-09-half-beige-armhole'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-JAC-09-HALF-BEIGE-ARMHOLE-XL')::uuid,id,'DRV-JAC-09-HALF-BEIGE-ARMHOLE-XL','XL','As shown','#111111',0 from public.products where slug='drive-jackets-09-half-beige-armhole'
on conflict (sku) do nothing;
insert into public.products (id,department_id,category_id,brand,name,slug,description,base_price,compare_at_price,sku,is_featured,is_active,rating_avg,rating_count)
select md5('shop13-drive-drive-jackets-10-half-navy-armhole')::uuid,d.id,c.id,'Manjit Collections','Half Navy Armhole Jacket','drive-jackets-10-half-navy-armhole','Half Navy Armhole Jacket from Manjit Collections. Front and back views shown.',2499,3499,'DRV-JAC-10-HALF-NAVY-ARMHOLE',false,true,0,0
from public.departments d join public.categories c on c.department_id=d.id and c.slug='jackets' where d.slug='men'
on conflict (slug) do update set name=excluded.name,base_price=excluded.base_price,compare_at_price=excluded.compare_at_price,is_active=true;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1PYdtBataZDVVUMSI1B05kdrPdLURAljc')::uuid,id,'https://drive.google.com/thumbnail?id=1PYdtBataZDVVUMSI1B05kdrPdLURAljc&sz=w1200','Half Navy Armhole Jacket front view',0,true from public.products where slug='drive-jackets-10-half-navy-armhole'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1tU53BMf-eXDH-umYMnJXxYy2Cd_fo9ij')::uuid,id,'https://drive.google.com/thumbnail?id=1tU53BMf-eXDH-umYMnJXxYy2Cd_fo9ij&sz=w1200','Half Navy Armhole Jacket front view',1,false from public.products where slug='drive-jackets-10-half-navy-armhole'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1yte46kP0jrlnJY6vkOf1tU3JwHi9yIUn')::uuid,id,'https://drive.google.com/thumbnail?id=1yte46kP0jrlnJY6vkOf1tU3JwHi9yIUn&sz=w1200','Half Navy Armhole Jacket back view',2,false from public.products where slug='drive-jackets-10-half-navy-armhole'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1mBbXsQ6B-us1Gl0TWdW_w1uWpG9nfiiz')::uuid,id,'https://drive.google.com/thumbnail?id=1mBbXsQ6B-us1Gl0TWdW_w1uWpG9nfiiz&sz=w1200','Half Navy Armhole Jacket accessories view',3,false from public.products where slug='drive-jackets-10-half-navy-armhole'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1xEs0AKAfwMWFvjwc5bGyH7wlT2Ixc0m1')::uuid,id,'https://drive.google.com/thumbnail?id=1xEs0AKAfwMWFvjwc5bGyH7wlT2Ixc0m1&sz=w1200','Half Navy Armhole Jacket collar view',4,false from public.products where slug='drive-jackets-10-half-navy-armhole'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-17TRQ_4jzoj7zDH9jWuMJhlDJx0w_-dOn')::uuid,id,'https://drive.google.com/thumbnail?id=17TRQ_4jzoj7zDH9jWuMJhlDJx0w_-dOn&sz=w1200','Half Navy Armhole Jacket fabric view',5,false from public.products where slug='drive-jackets-10-half-navy-armhole'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1UoV5YtYba1SKLxnPiDk4WMT0jitWaV5n')::uuid,id,'https://drive.google.com/thumbnail?id=1UoV5YtYba1SKLxnPiDk4WMT0jitWaV5n&sz=w1200','Half Navy Armhole Jacket inner view',6,false from public.products where slug='drive-jackets-10-half-navy-armhole'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-JAC-10-HALF-NAVY-ARMHOLE-S')::uuid,id,'DRV-JAC-10-HALF-NAVY-ARMHOLE-S','S','As shown','#111111',0 from public.products where slug='drive-jackets-10-half-navy-armhole'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-JAC-10-HALF-NAVY-ARMHOLE-M')::uuid,id,'DRV-JAC-10-HALF-NAVY-ARMHOLE-M','M','As shown','#111111',0 from public.products where slug='drive-jackets-10-half-navy-armhole'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-JAC-10-HALF-NAVY-ARMHOLE-L')::uuid,id,'DRV-JAC-10-HALF-NAVY-ARMHOLE-L','L','As shown','#111111',0 from public.products where slug='drive-jackets-10-half-navy-armhole'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-JAC-10-HALF-NAVY-ARMHOLE-XL')::uuid,id,'DRV-JAC-10-HALF-NAVY-ARMHOLE-XL','XL','As shown','#111111',0 from public.products where slug='drive-jackets-10-half-navy-armhole'
on conflict (sku) do nothing;
insert into public.products (id,department_id,category_id,brand,name,slug,description,base_price,compare_at_price,sku,is_featured,is_active,rating_avg,rating_count)
select md5('shop13-drive-drive-jackets-11-half-brown-armhole')::uuid,d.id,c.id,'Manjit Collections','Half Brown Armhole Jacket','drive-jackets-11-half-brown-armhole','Half Brown Armhole Jacket from Manjit Collections. Front and back views shown.',2499,3499,'DRV-JAC-11-HALF-BROWN-ARMHOLE',false,true,0,0
from public.departments d join public.categories c on c.department_id=d.id and c.slug='jackets' where d.slug='men'
on conflict (slug) do update set name=excluded.name,base_price=excluded.base_price,compare_at_price=excluded.compare_at_price,is_active=true;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1E4hhqHl0SP8ePCmXmU6PMZeUA89Q4BEk')::uuid,id,'https://drive.google.com/thumbnail?id=1E4hhqHl0SP8ePCmXmU6PMZeUA89Q4BEk&sz=w1200','Half Brown Armhole Jacket front view',0,true from public.products where slug='drive-jackets-11-half-brown-armhole'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1Y5cCWK0HS8nyjQIgKYpiW67riQ9fpMpF')::uuid,id,'https://drive.google.com/thumbnail?id=1Y5cCWK0HS8nyjQIgKYpiW67riQ9fpMpF&sz=w1200','Half Brown Armhole Jacket front view',1,false from public.products where slug='drive-jackets-11-half-brown-armhole'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1FQESDNHsDJbfr5HUPspUPuP5GL8gfCGX')::uuid,id,'https://drive.google.com/thumbnail?id=1FQESDNHsDJbfr5HUPspUPuP5GL8gfCGX&sz=w1200','Half Brown Armhole Jacket back view',2,false from public.products where slug='drive-jackets-11-half-brown-armhole'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1wMX2dPFtlAMveNvxOfqkanAHj2p8g7Q6')::uuid,id,'https://drive.google.com/thumbnail?id=1wMX2dPFtlAMveNvxOfqkanAHj2p8g7Q6&sz=w1200','Half Brown Armhole Jacket accessories view',3,false from public.products where slug='drive-jackets-11-half-brown-armhole'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1ZiiU9VRfUO9r7IY49InRE58ATIt9khMv')::uuid,id,'https://drive.google.com/thumbnail?id=1ZiiU9VRfUO9r7IY49InRE58ATIt9khMv&sz=w1200','Half Brown Armhole Jacket collar view',4,false from public.products where slug='drive-jackets-11-half-brown-armhole'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1-dN-1aOwaRSF0SsVmJ1d2sOpkTL1fGve')::uuid,id,'https://drive.google.com/thumbnail?id=1-dN-1aOwaRSF0SsVmJ1d2sOpkTL1fGve&sz=w1200','Half Brown Armhole Jacket fabric view',5,false from public.products where slug='drive-jackets-11-half-brown-armhole'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1fi5tutrdO1CWg_2miSjEVtfNCVY5gvM6')::uuid,id,'https://drive.google.com/thumbnail?id=1fi5tutrdO1CWg_2miSjEVtfNCVY5gvM6&sz=w1200','Half Brown Armhole Jacket inner view',6,false from public.products where slug='drive-jackets-11-half-brown-armhole'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-JAC-11-HALF-BROWN-ARMHOLE-S')::uuid,id,'DRV-JAC-11-HALF-BROWN-ARMHOLE-S','S','As shown','#111111',0 from public.products where slug='drive-jackets-11-half-brown-armhole'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-JAC-11-HALF-BROWN-ARMHOLE-M')::uuid,id,'DRV-JAC-11-HALF-BROWN-ARMHOLE-M','M','As shown','#111111',0 from public.products where slug='drive-jackets-11-half-brown-armhole'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-JAC-11-HALF-BROWN-ARMHOLE-L')::uuid,id,'DRV-JAC-11-HALF-BROWN-ARMHOLE-L','L','As shown','#111111',0 from public.products where slug='drive-jackets-11-half-brown-armhole'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-JAC-11-HALF-BROWN-ARMHOLE-XL')::uuid,id,'DRV-JAC-11-HALF-BROWN-ARMHOLE-XL','XL','As shown','#111111',0 from public.products where slug='drive-jackets-11-half-brown-armhole'
on conflict (sku) do nothing;
insert into public.products (id,department_id,category_id,brand,name,slug,description,base_price,compare_at_price,sku,is_featured,is_active,rating_avg,rating_count)
select md5('shop13-drive-drive-jackets-12-half-grey-armhole')::uuid,d.id,c.id,'Manjit Collections','Half Grey Armhole Jacket','drive-jackets-12-half-grey-armhole','Half Grey Armhole Jacket from Manjit Collections. Front and back views shown.',2499,3499,'DRV-JAC-12-HALF-GREY-ARMHOLE',false,true,0,0
from public.departments d join public.categories c on c.department_id=d.id and c.slug='jackets' where d.slug='men'
on conflict (slug) do update set name=excluded.name,base_price=excluded.base_price,compare_at_price=excluded.compare_at_price,is_active=true;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1wFSbBdXCdORWpjy2FDdBkuiG2TDtH9tM')::uuid,id,'https://drive.google.com/thumbnail?id=1wFSbBdXCdORWpjy2FDdBkuiG2TDtH9tM&sz=w1200','Half Grey Armhole Jacket front view',0,true from public.products where slug='drive-jackets-12-half-grey-armhole'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1uHZVdHfTULubNeMgmz6fxm4fLOBYZ19c')::uuid,id,'https://drive.google.com/thumbnail?id=1uHZVdHfTULubNeMgmz6fxm4fLOBYZ19c&sz=w1200','Half Grey Armhole Jacket front view',1,false from public.products where slug='drive-jackets-12-half-grey-armhole'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-12esgBRA6wwXsW1wqSJ9kVM9kd2SY7Wks')::uuid,id,'https://drive.google.com/thumbnail?id=12esgBRA6wwXsW1wqSJ9kVM9kd2SY7Wks&sz=w1200','Half Grey Armhole Jacket back view',2,false from public.products where slug='drive-jackets-12-half-grey-armhole'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1kY0djtMyDMK6DSPd9lvst4MzjsIH6NYS')::uuid,id,'https://drive.google.com/thumbnail?id=1kY0djtMyDMK6DSPd9lvst4MzjsIH6NYS&sz=w1200','Half Grey Armhole Jacket accessories view',3,false from public.products where slug='drive-jackets-12-half-grey-armhole'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1lPGG6i83pohXMLuWfzijaiETWMikjZUM')::uuid,id,'https://drive.google.com/thumbnail?id=1lPGG6i83pohXMLuWfzijaiETWMikjZUM&sz=w1200','Half Grey Armhole Jacket collar view',4,false from public.products where slug='drive-jackets-12-half-grey-armhole'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1A6DooqBHY2wqLN_6iRnJWWb5NF0GXdhI')::uuid,id,'https://drive.google.com/thumbnail?id=1A6DooqBHY2wqLN_6iRnJWWb5NF0GXdhI&sz=w1200','Half Grey Armhole Jacket fabric view',5,false from public.products where slug='drive-jackets-12-half-grey-armhole'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-12ry7bJWhWx0G_Ra2Mk4PpTQhY6SmlZZt')::uuid,id,'https://drive.google.com/thumbnail?id=12ry7bJWhWx0G_Ra2Mk4PpTQhY6SmlZZt&sz=w1200','Half Grey Armhole Jacket inner view',6,false from public.products where slug='drive-jackets-12-half-grey-armhole'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-JAC-12-HALF-GREY-ARMHOLE-S')::uuid,id,'DRV-JAC-12-HALF-GREY-ARMHOLE-S','S','As shown','#111111',0 from public.products where slug='drive-jackets-12-half-grey-armhole'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-JAC-12-HALF-GREY-ARMHOLE-M')::uuid,id,'DRV-JAC-12-HALF-GREY-ARMHOLE-M','M','As shown','#111111',0 from public.products where slug='drive-jackets-12-half-grey-armhole'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-JAC-12-HALF-GREY-ARMHOLE-L')::uuid,id,'DRV-JAC-12-HALF-GREY-ARMHOLE-L','L','As shown','#111111',0 from public.products where slug='drive-jackets-12-half-grey-armhole'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-JAC-12-HALF-GREY-ARMHOLE-XL')::uuid,id,'DRV-JAC-12-HALF-GREY-ARMHOLE-XL','XL','As shown','#111111',0 from public.products where slug='drive-jackets-12-half-grey-armhole'
on conflict (sku) do nothing;
insert into public.products (id,department_id,category_id,brand,name,slug,description,base_price,compare_at_price,sku,is_featured,is_active,rating_avg,rating_count)
select md5('shop13-drive-drive-jackets-13-half-sage-green-armhole')::uuid,d.id,c.id,'Manjit Collections','Half Sage Green Armhole Jacket','drive-jackets-13-half-sage-green-armhole','Half Sage Green Armhole Jacket from Manjit Collections. Front and back views shown.',2499,3499,'DRV-JAC-13-HALF-SAGE-GREEN-ARMHOLE',false,true,0,0
from public.departments d join public.categories c on c.department_id=d.id and c.slug='jackets' where d.slug='men'
on conflict (slug) do update set name=excluded.name,base_price=excluded.base_price,compare_at_price=excluded.compare_at_price,is_active=true;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1XNI2eWC4-vY8YPMO0Gpv5gfi1sBQNDWZ')::uuid,id,'https://drive.google.com/thumbnail?id=1XNI2eWC4-vY8YPMO0Gpv5gfi1sBQNDWZ&sz=w1200','Half Sage Green Armhole Jacket front view',0,true from public.products where slug='drive-jackets-13-half-sage-green-armhole'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1ExoJy1ZUVcNHEb4iYvX91aGNLrcmdno0')::uuid,id,'https://drive.google.com/thumbnail?id=1ExoJy1ZUVcNHEb4iYvX91aGNLrcmdno0&sz=w1200','Half Sage Green Armhole Jacket front view',1,false from public.products where slug='drive-jackets-13-half-sage-green-armhole'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1uxkcbs4HqW0BXa_ricAQZflG1gteDmpm')::uuid,id,'https://drive.google.com/thumbnail?id=1uxkcbs4HqW0BXa_ricAQZflG1gteDmpm&sz=w1200','Half Sage Green Armhole Jacket back view',2,false from public.products where slug='drive-jackets-13-half-sage-green-armhole'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1q_bB4UwyCebbuTVMHMkr2onyivu448AF')::uuid,id,'https://drive.google.com/thumbnail?id=1q_bB4UwyCebbuTVMHMkr2onyivu448AF&sz=w1200','Half Sage Green Armhole Jacket accessories view',3,false from public.products where slug='drive-jackets-13-half-sage-green-armhole'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1VeqVkQBiyJL2bMAr5PBc6mDUee6isorL')::uuid,id,'https://drive.google.com/thumbnail?id=1VeqVkQBiyJL2bMAr5PBc6mDUee6isorL&sz=w1200','Half Sage Green Armhole Jacket collar view',4,false from public.products where slug='drive-jackets-13-half-sage-green-armhole'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1LJP6LgzDrZ9KuiwhZNY7BAm4ytQCmSv1')::uuid,id,'https://drive.google.com/thumbnail?id=1LJP6LgzDrZ9KuiwhZNY7BAm4ytQCmSv1&sz=w1200','Half Sage Green Armhole Jacket fabric view',5,false from public.products where slug='drive-jackets-13-half-sage-green-armhole'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1GeLFTxiHqisSYlKeuHcC9dcWqkP3U1aZ')::uuid,id,'https://drive.google.com/thumbnail?id=1GeLFTxiHqisSYlKeuHcC9dcWqkP3U1aZ&sz=w1200','Half Sage Green Armhole Jacket inner view',6,false from public.products where slug='drive-jackets-13-half-sage-green-armhole'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-JAC-13-HALF-SAGE-GREEN-ARMHOLE-S')::uuid,id,'DRV-JAC-13-HALF-SAGE-GREEN-ARMHOLE-S','S','As shown','#111111',0 from public.products where slug='drive-jackets-13-half-sage-green-armhole'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-JAC-13-HALF-SAGE-GREEN-ARMHOLE-M')::uuid,id,'DRV-JAC-13-HALF-SAGE-GREEN-ARMHOLE-M','M','As shown','#111111',0 from public.products where slug='drive-jackets-13-half-sage-green-armhole'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-JAC-13-HALF-SAGE-GREEN-ARMHOLE-L')::uuid,id,'DRV-JAC-13-HALF-SAGE-GREEN-ARMHOLE-L','L','As shown','#111111',0 from public.products where slug='drive-jackets-13-half-sage-green-armhole'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-JAC-13-HALF-SAGE-GREEN-ARMHOLE-XL')::uuid,id,'DRV-JAC-13-HALF-SAGE-GREEN-ARMHOLE-XL','XL','As shown','#111111',0 from public.products where slug='drive-jackets-13-half-sage-green-armhole'
on conflict (sku) do nothing;
insert into public.products (id,department_id,category_id,brand,name,slug,description,base_price,compare_at_price,sku,is_featured,is_active,rating_avg,rating_count)
select md5('shop13-drive-drive-jackets-14-half-royal-navy-armhole')::uuid,d.id,c.id,'Manjit Collections','Half Royal Navy Armhole Jacket','drive-jackets-14-half-royal-navy-armhole','Half Royal Navy Armhole Jacket from Manjit Collections. Front and back views shown.',2499,3499,'DRV-JAC-14-HALF-ROYAL-NAVY-ARMHOLE',false,true,0,0
from public.departments d join public.categories c on c.department_id=d.id and c.slug='jackets' where d.slug='men'
on conflict (slug) do update set name=excluded.name,base_price=excluded.base_price,compare_at_price=excluded.compare_at_price,is_active=true;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1rvWTrDwEL-7ZSXHnXdYW3zIzTgRJovtO')::uuid,id,'https://drive.google.com/thumbnail?id=1rvWTrDwEL-7ZSXHnXdYW3zIzTgRJovtO&sz=w1200','Half Royal Navy Armhole Jacket front view',0,true from public.products where slug='drive-jackets-14-half-royal-navy-armhole'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1BvH2Fh1nqEETy9Po9rH632lGusjfJWLd')::uuid,id,'https://drive.google.com/thumbnail?id=1BvH2Fh1nqEETy9Po9rH632lGusjfJWLd&sz=w1200','Half Royal Navy Armhole Jacket front view',1,false from public.products where slug='drive-jackets-14-half-royal-navy-armhole'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1i1UHpH8pQ811uG3zzmCemwsjTiOL7nIX')::uuid,id,'https://drive.google.com/thumbnail?id=1i1UHpH8pQ811uG3zzmCemwsjTiOL7nIX&sz=w1200','Half Royal Navy Armhole Jacket back view',2,false from public.products where slug='drive-jackets-14-half-royal-navy-armhole'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1du_Qu1BbuxMehqtIlZLYxmY0mbaHDgYk')::uuid,id,'https://drive.google.com/thumbnail?id=1du_Qu1BbuxMehqtIlZLYxmY0mbaHDgYk&sz=w1200','Half Royal Navy Armhole Jacket accessories view',3,false from public.products where slug='drive-jackets-14-half-royal-navy-armhole'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1zlt4nU-buugTNRlCvRMRz7L2bXBGBy3V')::uuid,id,'https://drive.google.com/thumbnail?id=1zlt4nU-buugTNRlCvRMRz7L2bXBGBy3V&sz=w1200','Half Royal Navy Armhole Jacket collar view',4,false from public.products where slug='drive-jackets-14-half-royal-navy-armhole'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1dHq0F-ZktQbROv_n2FF1aiwjymkVr7XK')::uuid,id,'https://drive.google.com/thumbnail?id=1dHq0F-ZktQbROv_n2FF1aiwjymkVr7XK&sz=w1200','Half Royal Navy Armhole Jacket fabric view',5,false from public.products where slug='drive-jackets-14-half-royal-navy-armhole'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1LSAIqIiHyLahF2b2mAbI_Ot5q9palz3A')::uuid,id,'https://drive.google.com/thumbnail?id=1LSAIqIiHyLahF2b2mAbI_Ot5q9palz3A&sz=w1200','Half Royal Navy Armhole Jacket inner view',6,false from public.products where slug='drive-jackets-14-half-royal-navy-armhole'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-JAC-14-HALF-ROYAL-NAVY-ARMHOLE-S')::uuid,id,'DRV-JAC-14-HALF-ROYAL-NAVY-ARMHOLE-S','S','As shown','#111111',0 from public.products where slug='drive-jackets-14-half-royal-navy-armhole'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-JAC-14-HALF-ROYAL-NAVY-ARMHOLE-M')::uuid,id,'DRV-JAC-14-HALF-ROYAL-NAVY-ARMHOLE-M','M','As shown','#111111',0 from public.products where slug='drive-jackets-14-half-royal-navy-armhole'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-JAC-14-HALF-ROYAL-NAVY-ARMHOLE-L')::uuid,id,'DRV-JAC-14-HALF-ROYAL-NAVY-ARMHOLE-L','L','As shown','#111111',0 from public.products where slug='drive-jackets-14-half-royal-navy-armhole'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-JAC-14-HALF-ROYAL-NAVY-ARMHOLE-XL')::uuid,id,'DRV-JAC-14-HALF-ROYAL-NAVY-ARMHOLE-XL','XL','As shown','#111111',0 from public.products where slug='drive-jackets-14-half-royal-navy-armhole'
on conflict (sku) do nothing;
insert into public.products (id,department_id,category_id,brand,name,slug,description,base_price,compare_at_price,sku,is_featured,is_active,rating_avg,rating_count)
select md5('shop13-drive-drive-jackets-quilted-beige')::uuid,d.id,c.id,'Manjit Collections','Quilted Beige Jacket','drive-jackets-quilted-beige','Quilted Beige Jacket from Manjit Collections. Front and back views shown.',2499,3499,'DRV-JAC-QUILTED-BEIGE',false,true,0,0
from public.departments d join public.categories c on c.department_id=d.id and c.slug='jackets' where d.slug='men'
on conflict (slug) do update set name=excluded.name,base_price=excluded.base_price,compare_at_price=excluded.compare_at_price,is_active=true;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1AYMOKmN_tZ3ADAsk2jHsmd0s7720YtU9')::uuid,id,'https://drive.google.com/thumbnail?id=1AYMOKmN_tZ3ADAsk2jHsmd0s7720YtU9&sz=w1200','Quilted Beige Jacket front view',0,true from public.products where slug='drive-jackets-quilted-beige'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1mKWvFVwxeT0R9MPB3oLN8i9MTjv2SZo6')::uuid,id,'https://drive.google.com/thumbnail?id=1mKWvFVwxeT0R9MPB3oLN8i9MTjv2SZo6&sz=w1200','Quilted Beige Jacket back view',1,false from public.products where slug='drive-jackets-quilted-beige'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1iuYwglNsbXI6RYu1wGQ86Wpc0-gs6c6g')::uuid,id,'https://drive.google.com/thumbnail?id=1iuYwglNsbXI6RYu1wGQ86Wpc0-gs6c6g&sz=w1200','Quilted Beige Jacket inside view',2,false from public.products where slug='drive-jackets-quilted-beige'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-19T9cyc6Gwm7nd3Bh7sYTrXv4CJKabSwL')::uuid,id,'https://drive.google.com/thumbnail?id=19T9cyc6Gwm7nd3Bh7sYTrXv4CJKabSwL&sz=w1200','Quilted Beige Jacket washcare view',3,false from public.products where slug='drive-jackets-quilted-beige'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-JAC-QUILTED-BEIGE-S')::uuid,id,'DRV-JAC-QUILTED-BEIGE-S','S','As shown','#111111',0 from public.products where slug='drive-jackets-quilted-beige'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-JAC-QUILTED-BEIGE-M')::uuid,id,'DRV-JAC-QUILTED-BEIGE-M','M','As shown','#111111',0 from public.products where slug='drive-jackets-quilted-beige'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-JAC-QUILTED-BEIGE-L')::uuid,id,'DRV-JAC-QUILTED-BEIGE-L','L','As shown','#111111',0 from public.products where slug='drive-jackets-quilted-beige'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-JAC-QUILTED-BEIGE-XL')::uuid,id,'DRV-JAC-QUILTED-BEIGE-XL','XL','As shown','#111111',0 from public.products where slug='drive-jackets-quilted-beige'
on conflict (sku) do nothing;
insert into public.products (id,department_id,category_id,brand,name,slug,description,base_price,compare_at_price,sku,is_featured,is_active,rating_avg,rating_count)
select md5('shop13-drive-drive-jackets-quilted-black')::uuid,d.id,c.id,'Manjit Collections','Quilted Black Jacket','drive-jackets-quilted-black','Quilted Black Jacket from Manjit Collections. Front and back views shown.',2499,3499,'DRV-JAC-QUILTED-BLACK',false,true,0,0
from public.departments d join public.categories c on c.department_id=d.id and c.slug='jackets' where d.slug='men'
on conflict (slug) do update set name=excluded.name,base_price=excluded.base_price,compare_at_price=excluded.compare_at_price,is_active=true;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1WFVqQsMVfJXlfz2FiSrDCF0i7Kg4mxEB')::uuid,id,'https://drive.google.com/thumbnail?id=1WFVqQsMVfJXlfz2FiSrDCF0i7Kg4mxEB&sz=w1200','Quilted Black Jacket front view',0,true from public.products where slug='drive-jackets-quilted-black'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-19r4-P-7cmPDah_qGI5XV5m9rkqdJs3Q0')::uuid,id,'https://drive.google.com/thumbnail?id=19r4-P-7cmPDah_qGI5XV5m9rkqdJs3Q0&sz=w1200','Quilted Black Jacket back view',1,false from public.products where slug='drive-jackets-quilted-black'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1_dcWA3ved_TzNgDvfte-0s1EZLQe8I1V')::uuid,id,'https://drive.google.com/thumbnail?id=1_dcWA3ved_TzNgDvfte-0s1EZLQe8I1V&sz=w1200','Quilted Black Jacket inside view',2,false from public.products where slug='drive-jackets-quilted-black'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1pDP6sK31XFngKEFOyY6uhFr8434QGgAq')::uuid,id,'https://drive.google.com/thumbnail?id=1pDP6sK31XFngKEFOyY6uhFr8434QGgAq&sz=w1200','Quilted Black Jacket washcare view',3,false from public.products where slug='drive-jackets-quilted-black'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-JAC-QUILTED-BLACK-S')::uuid,id,'DRV-JAC-QUILTED-BLACK-S','S','As shown','#111111',0 from public.products where slug='drive-jackets-quilted-black'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-JAC-QUILTED-BLACK-M')::uuid,id,'DRV-JAC-QUILTED-BLACK-M','M','As shown','#111111',0 from public.products where slug='drive-jackets-quilted-black'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-JAC-QUILTED-BLACK-L')::uuid,id,'DRV-JAC-QUILTED-BLACK-L','L','As shown','#111111',0 from public.products where slug='drive-jackets-quilted-black'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-JAC-QUILTED-BLACK-XL')::uuid,id,'DRV-JAC-QUILTED-BLACK-XL','XL','As shown','#111111',0 from public.products where slug='drive-jackets-quilted-black'
on conflict (sku) do nothing;
insert into public.products (id,department_id,category_id,brand,name,slug,description,base_price,compare_at_price,sku,is_featured,is_active,rating_avg,rating_count)
select md5('shop13-drive-drive-jackets-quilted-classic-brown')::uuid,d.id,c.id,'Manjit Collections','Quilted Classic Brown Jacket','drive-jackets-quilted-classic-brown','Quilted Classic Brown Jacket from Manjit Collections. Front and back views shown.',2499,3499,'DRV-JAC-QUILTED-CLASSIC-BROWN',false,true,0,0
from public.departments d join public.categories c on c.department_id=d.id and c.slug='jackets' where d.slug='men'
on conflict (slug) do update set name=excluded.name,base_price=excluded.base_price,compare_at_price=excluded.compare_at_price,is_active=true;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-19JBuEiKF8ptqLQfqZ_ejWjyrzfCZPJim')::uuid,id,'https://drive.google.com/thumbnail?id=19JBuEiKF8ptqLQfqZ_ejWjyrzfCZPJim&sz=w1200','Quilted Classic Brown Jacket front view',0,true from public.products where slug='drive-jackets-quilted-classic-brown'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1ZlgeYkZcDlN1JpL7n4XCEg6yK9o_FOou')::uuid,id,'https://drive.google.com/thumbnail?id=1ZlgeYkZcDlN1JpL7n4XCEg6yK9o_FOou&sz=w1200','Quilted Classic Brown Jacket back view',1,false from public.products where slug='drive-jackets-quilted-classic-brown'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1xlNULVHsNoRP3TUo7jSlhfOhMBCpnr6t')::uuid,id,'https://drive.google.com/thumbnail?id=1xlNULVHsNoRP3TUo7jSlhfOhMBCpnr6t&sz=w1200','Quilted Classic Brown Jacket inside view',2,false from public.products where slug='drive-jackets-quilted-classic-brown'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1ZV7d3XAysiVTSybFsLBF0HNDZoGS_uer')::uuid,id,'https://drive.google.com/thumbnail?id=1ZV7d3XAysiVTSybFsLBF0HNDZoGS_uer&sz=w1200','Quilted Classic Brown Jacket washcare view',3,false from public.products where slug='drive-jackets-quilted-classic-brown'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-JAC-QUILTED-CLASSIC-BROWN-S')::uuid,id,'DRV-JAC-QUILTED-CLASSIC-BROWN-S','S','As shown','#111111',0 from public.products where slug='drive-jackets-quilted-classic-brown'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-JAC-QUILTED-CLASSIC-BROWN-M')::uuid,id,'DRV-JAC-QUILTED-CLASSIC-BROWN-M','M','As shown','#111111',0 from public.products where slug='drive-jackets-quilted-classic-brown'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-JAC-QUILTED-CLASSIC-BROWN-L')::uuid,id,'DRV-JAC-QUILTED-CLASSIC-BROWN-L','L','As shown','#111111',0 from public.products where slug='drive-jackets-quilted-classic-brown'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-JAC-QUILTED-CLASSIC-BROWN-XL')::uuid,id,'DRV-JAC-QUILTED-CLASSIC-BROWN-XL','XL','As shown','#111111',0 from public.products where slug='drive-jackets-quilted-classic-brown'
on conflict (sku) do nothing;
insert into public.products (id,department_id,category_id,brand,name,slug,description,base_price,compare_at_price,sku,is_featured,is_active,rating_avg,rating_count)
select md5('shop13-drive-drive-jackets-quilted-dark-brown')::uuid,d.id,c.id,'Manjit Collections','Quilted Dark Brown Jacket','drive-jackets-quilted-dark-brown','Quilted Dark Brown Jacket from Manjit Collections. Front and back views shown.',2499,3499,'DRV-JAC-QUILTED-DARK-BROWN',false,true,0,0
from public.departments d join public.categories c on c.department_id=d.id and c.slug='jackets' where d.slug='men'
on conflict (slug) do update set name=excluded.name,base_price=excluded.base_price,compare_at_price=excluded.compare_at_price,is_active=true;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1WfcsDCIFuE5PreL4daAChDHceW22TBwR')::uuid,id,'https://drive.google.com/thumbnail?id=1WfcsDCIFuE5PreL4daAChDHceW22TBwR&sz=w1200','Quilted Dark Brown Jacket front view',0,true from public.products where slug='drive-jackets-quilted-dark-brown'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-19oblBN1QDphEb57lxECNVEAIDT6c9gI5')::uuid,id,'https://drive.google.com/thumbnail?id=19oblBN1QDphEb57lxECNVEAIDT6c9gI5&sz=w1200','Quilted Dark Brown Jacket back view',1,false from public.products where slug='drive-jackets-quilted-dark-brown'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-18Jt6j6XxBWGoJVJXJw2_cDsWT0E1Nai4')::uuid,id,'https://drive.google.com/thumbnail?id=18Jt6j6XxBWGoJVJXJw2_cDsWT0E1Nai4&sz=w1200','Quilted Dark Brown Jacket inside view',2,false from public.products where slug='drive-jackets-quilted-dark-brown'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1xSoAVugxbteyo7puQLHLEz4ztVXADy6C')::uuid,id,'https://drive.google.com/thumbnail?id=1xSoAVugxbteyo7puQLHLEz4ztVXADy6C&sz=w1200','Quilted Dark Brown Jacket washcare view',3,false from public.products where slug='drive-jackets-quilted-dark-brown'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-JAC-QUILTED-DARK-BROWN-S')::uuid,id,'DRV-JAC-QUILTED-DARK-BROWN-S','S','As shown','#111111',0 from public.products where slug='drive-jackets-quilted-dark-brown'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-JAC-QUILTED-DARK-BROWN-M')::uuid,id,'DRV-JAC-QUILTED-DARK-BROWN-M','M','As shown','#111111',0 from public.products where slug='drive-jackets-quilted-dark-brown'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-JAC-QUILTED-DARK-BROWN-L')::uuid,id,'DRV-JAC-QUILTED-DARK-BROWN-L','L','As shown','#111111',0 from public.products where slug='drive-jackets-quilted-dark-brown'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-JAC-QUILTED-DARK-BROWN-XL')::uuid,id,'DRV-JAC-QUILTED-DARK-BROWN-XL','XL','As shown','#111111',0 from public.products where slug='drive-jackets-quilted-dark-brown'
on conflict (sku) do nothing;
insert into public.products (id,department_id,category_id,brand,name,slug,description,base_price,compare_at_price,sku,is_featured,is_active,rating_avg,rating_count)
select md5('shop13-drive-drive-jackets-quilted-olive')::uuid,d.id,c.id,'Manjit Collections','Quilted Olive Jacket','drive-jackets-quilted-olive','Quilted Olive Jacket from Manjit Collections. Front and back views shown.',2499,3499,'DRV-JAC-QUILTED-OLIVE',false,true,0,0
from public.departments d join public.categories c on c.department_id=d.id and c.slug='jackets' where d.slug='men'
on conflict (slug) do update set name=excluded.name,base_price=excluded.base_price,compare_at_price=excluded.compare_at_price,is_active=true;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1DlE-T0qm1dsRtkPfZn6C6WHKaqrrtH0q')::uuid,id,'https://drive.google.com/thumbnail?id=1DlE-T0qm1dsRtkPfZn6C6WHKaqrrtH0q&sz=w1200','Quilted Olive Jacket front view',0,true from public.products where slug='drive-jackets-quilted-olive'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1_72PRfEY00KvxmLFx1tgDkwafWKNqie6')::uuid,id,'https://drive.google.com/thumbnail?id=1_72PRfEY00KvxmLFx1tgDkwafWKNqie6&sz=w1200','Quilted Olive Jacket back view',1,false from public.products where slug='drive-jackets-quilted-olive'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1jU2rC1ZhdFFH0YlEGzs2ogjJdOmqjbET')::uuid,id,'https://drive.google.com/thumbnail?id=1jU2rC1ZhdFFH0YlEGzs2ogjJdOmqjbET&sz=w1200','Quilted Olive Jacket inside view',2,false from public.products where slug='drive-jackets-quilted-olive'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1T3L8fFIncgrE_cSuF1Kbon_wRgRQtWMl')::uuid,id,'https://drive.google.com/thumbnail?id=1T3L8fFIncgrE_cSuF1Kbon_wRgRQtWMl&sz=w1200','Quilted Olive Jacket washcare view',3,false from public.products where slug='drive-jackets-quilted-olive'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-JAC-QUILTED-OLIVE-S')::uuid,id,'DRV-JAC-QUILTED-OLIVE-S','S','As shown','#111111',0 from public.products where slug='drive-jackets-quilted-olive'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-JAC-QUILTED-OLIVE-M')::uuid,id,'DRV-JAC-QUILTED-OLIVE-M','M','As shown','#111111',0 from public.products where slug='drive-jackets-quilted-olive'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-JAC-QUILTED-OLIVE-L')::uuid,id,'DRV-JAC-QUILTED-OLIVE-L','L','As shown','#111111',0 from public.products where slug='drive-jackets-quilted-olive'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-JAC-QUILTED-OLIVE-XL')::uuid,id,'DRV-JAC-QUILTED-OLIVE-XL','XL','As shown','#111111',0 from public.products where slug='drive-jackets-quilted-olive'
on conflict (sku) do nothing;
insert into public.products (id,department_id,category_id,brand,name,slug,description,base_price,compare_at_price,sku,is_featured,is_active,rating_avg,rating_count)
select md5('shop13-drive-drive-lowers-01-charcoal')::uuid,d.id,c.id,'Manjit Collections','Charcoal Lower','drive-lowers-01-charcoal','Charcoal Lower from Manjit Collections. Front and back views shown.',1199,1699,'DRV-LOW-01-CHARCOAL',false,true,0,0
from public.departments d join public.categories c on c.department_id=d.id and c.slug='lowers' where d.slug='men'
on conflict (slug) do update set name=excluded.name,base_price=excluded.base_price,compare_at_price=excluded.compare_at_price,is_active=true;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1QwIfPYMQE0S2cUb-bxv2mUJyx3m6rWrB')::uuid,id,'https://drive.google.com/thumbnail?id=1QwIfPYMQE0S2cUb-bxv2mUJyx3m6rWrB&sz=w1200','Charcoal Lower front view',0,true from public.products where slug='drive-lowers-01-charcoal'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1jUUGDjCkPMP1EcxR3U6wvl7jTJyuU8Cq')::uuid,id,'https://drive.google.com/thumbnail?id=1jUUGDjCkPMP1EcxR3U6wvl7jTJyuU8Cq&sz=w1200','Charcoal Lower back view',1,false from public.products where slug='drive-lowers-01-charcoal'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-12XuWn8hJKdae4B7kVvn-Q82ymp-Fntud')::uuid,id,'https://drive.google.com/thumbnail?id=12XuWn8hJKdae4B7kVvn-Q82ymp-Fntud&sz=w1200','Charcoal Lower accessories view',2,false from public.products where slug='drive-lowers-01-charcoal'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1fH8C63zTv8F_1HGxSpkfXCotWA90fGHx')::uuid,id,'https://drive.google.com/thumbnail?id=1fH8C63zTv8F_1HGxSpkfXCotWA90fGHx&sz=w1200','Charcoal Lower fabric view',3,false from public.products where slug='drive-lowers-01-charcoal'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1sj3Y8AYGhBNGoYDbOftUwsdxwPBg6ahI')::uuid,id,'https://drive.google.com/thumbnail?id=1sj3Y8AYGhBNGoYDbOftUwsdxwPBg6ahI&sz=w1200','Charcoal Lower inner view',4,false from public.products where slug='drive-lowers-01-charcoal'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1WMABTKukykaU3cg03abqH7kMKjnG48uQ')::uuid,id,'https://drive.google.com/thumbnail?id=1WMABTKukykaU3cg03abqH7kMKjnG48uQ&sz=w1200','Charcoal Lower bottom view',5,false from public.products where slug='drive-lowers-01-charcoal'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1qI7E3iqz6ZDy2TIMTSk9oYmJ6X77zhyR')::uuid,id,'https://drive.google.com/thumbnail?id=1qI7E3iqz6ZDy2TIMTSk9oYmJ6X77zhyR&sz=w1200','Charcoal Lower waistband view',6,false from public.products where slug='drive-lowers-01-charcoal'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-LOW-01-CHARCOAL-30')::uuid,id,'DRV-LOW-01-CHARCOAL-30','30','As shown','#111111',0 from public.products where slug='drive-lowers-01-charcoal'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-LOW-01-CHARCOAL-32')::uuid,id,'DRV-LOW-01-CHARCOAL-32','32','As shown','#111111',0 from public.products where slug='drive-lowers-01-charcoal'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-LOW-01-CHARCOAL-34')::uuid,id,'DRV-LOW-01-CHARCOAL-34','34','As shown','#111111',0 from public.products where slug='drive-lowers-01-charcoal'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-LOW-01-CHARCOAL-36')::uuid,id,'DRV-LOW-01-CHARCOAL-36','36','As shown','#111111',0 from public.products where slug='drive-lowers-01-charcoal'
on conflict (sku) do nothing;
insert into public.products (id,department_id,category_id,brand,name,slug,description,base_price,compare_at_price,sku,is_featured,is_active,rating_avg,rating_count)
select md5('shop13-drive-drive-lowers-02-beige')::uuid,d.id,c.id,'Manjit Collections','Beige Lower','drive-lowers-02-beige','Beige Lower from Manjit Collections. Front and back views shown.',1199,1699,'DRV-LOW-02-BEIGE',false,true,0,0
from public.departments d join public.categories c on c.department_id=d.id and c.slug='lowers' where d.slug='men'
on conflict (slug) do update set name=excluded.name,base_price=excluded.base_price,compare_at_price=excluded.compare_at_price,is_active=true;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-16kaqcnPH3Iq3XYmf3rbfDig3KIsY1Fiw')::uuid,id,'https://drive.google.com/thumbnail?id=16kaqcnPH3Iq3XYmf3rbfDig3KIsY1Fiw&sz=w1200','Beige Lower front view',0,true from public.products where slug='drive-lowers-02-beige'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1Hn46xQ_27D9m5nhg54otSocogzkdhZa0')::uuid,id,'https://drive.google.com/thumbnail?id=1Hn46xQ_27D9m5nhg54otSocogzkdhZa0&sz=w1200','Beige Lower back view',1,false from public.products where slug='drive-lowers-02-beige'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1jD9gz2Q6gQOCfXDdaSWT0YeqeH8ezjk0')::uuid,id,'https://drive.google.com/thumbnail?id=1jD9gz2Q6gQOCfXDdaSWT0YeqeH8ezjk0&sz=w1200','Beige Lower accessories view',2,false from public.products where slug='drive-lowers-02-beige'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1vbDJ79vLcD0NtLwOU5b6d5tOEaZy8Ryg')::uuid,id,'https://drive.google.com/thumbnail?id=1vbDJ79vLcD0NtLwOU5b6d5tOEaZy8Ryg&sz=w1200','Beige Lower fabric view',3,false from public.products where slug='drive-lowers-02-beige'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1LJ0BZVnqLdVVHgJMZzyQ1c6Jv8mCuR5-')::uuid,id,'https://drive.google.com/thumbnail?id=1LJ0BZVnqLdVVHgJMZzyQ1c6Jv8mCuR5-&sz=w1200','Beige Lower inner view',4,false from public.products where slug='drive-lowers-02-beige'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1WbrlGdTkJEDmovXc464v1uknuICzcEd9')::uuid,id,'https://drive.google.com/thumbnail?id=1WbrlGdTkJEDmovXc464v1uknuICzcEd9&sz=w1200','Beige Lower bottom view',5,false from public.products where slug='drive-lowers-02-beige'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1mCF9p6TYU9qgwzOSvTA9OidGBelE0sby')::uuid,id,'https://drive.google.com/thumbnail?id=1mCF9p6TYU9qgwzOSvTA9OidGBelE0sby&sz=w1200','Beige Lower waistband view',6,false from public.products where slug='drive-lowers-02-beige'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-LOW-02-BEIGE-30')::uuid,id,'DRV-LOW-02-BEIGE-30','30','As shown','#111111',0 from public.products where slug='drive-lowers-02-beige'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-LOW-02-BEIGE-32')::uuid,id,'DRV-LOW-02-BEIGE-32','32','As shown','#111111',0 from public.products where slug='drive-lowers-02-beige'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-LOW-02-BEIGE-34')::uuid,id,'DRV-LOW-02-BEIGE-34','34','As shown','#111111',0 from public.products where slug='drive-lowers-02-beige'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-LOW-02-BEIGE-36')::uuid,id,'DRV-LOW-02-BEIGE-36','36','As shown','#111111',0 from public.products where slug='drive-lowers-02-beige'
on conflict (sku) do nothing;
insert into public.products (id,department_id,category_id,brand,name,slug,description,base_price,compare_at_price,sku,is_featured,is_active,rating_avg,rating_count)
select md5('shop13-drive-drive-lowers-03-black')::uuid,d.id,c.id,'Manjit Collections','Black Lower','drive-lowers-03-black','Black Lower from Manjit Collections. Front and back views shown.',1199,1699,'DRV-LOW-03-BLACK',false,true,0,0
from public.departments d join public.categories c on c.department_id=d.id and c.slug='lowers' where d.slug='men'
on conflict (slug) do update set name=excluded.name,base_price=excluded.base_price,compare_at_price=excluded.compare_at_price,is_active=true;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1qhn5PDqqXJEBaZ0-mVqKk9Prq8cNAalk')::uuid,id,'https://drive.google.com/thumbnail?id=1qhn5PDqqXJEBaZ0-mVqKk9Prq8cNAalk&sz=w1200','Black Lower front view',0,true from public.products where slug='drive-lowers-03-black'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1-Z1I81SjsLNBxtSD0gviiuD2pvN4KQHH')::uuid,id,'https://drive.google.com/thumbnail?id=1-Z1I81SjsLNBxtSD0gviiuD2pvN4KQHH&sz=w1200','Black Lower back view',1,false from public.products where slug='drive-lowers-03-black'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1SybGEEnacuBTQ9xqWSFgGO2JWDrl7eb6')::uuid,id,'https://drive.google.com/thumbnail?id=1SybGEEnacuBTQ9xqWSFgGO2JWDrl7eb6&sz=w1200','Black Lower accessories view',2,false from public.products where slug='drive-lowers-03-black'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1fuyYTKNbb2kDmMt-5M5V5PkskvMLdiwx')::uuid,id,'https://drive.google.com/thumbnail?id=1fuyYTKNbb2kDmMt-5M5V5PkskvMLdiwx&sz=w1200','Black Lower fabric view',3,false from public.products where slug='drive-lowers-03-black'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-19j0IXfz1iQvSgl1X4TThrjLu8-Gl7igI')::uuid,id,'https://drive.google.com/thumbnail?id=19j0IXfz1iQvSgl1X4TThrjLu8-Gl7igI&sz=w1200','Black Lower inner view',4,false from public.products where slug='drive-lowers-03-black'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1ld70I4fWX86xpi_piI16lap1y992udEa')::uuid,id,'https://drive.google.com/thumbnail?id=1ld70I4fWX86xpi_piI16lap1y992udEa&sz=w1200','Black Lower bottom view',5,false from public.products where slug='drive-lowers-03-black'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1kmDFNTMoYF40nnzuhslHamwS_zzBMDEI')::uuid,id,'https://drive.google.com/thumbnail?id=1kmDFNTMoYF40nnzuhslHamwS_zzBMDEI&sz=w1200','Black Lower waistband view',6,false from public.products where slug='drive-lowers-03-black'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-LOW-03-BLACK-30')::uuid,id,'DRV-LOW-03-BLACK-30','30','As shown','#111111',0 from public.products where slug='drive-lowers-03-black'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-LOW-03-BLACK-32')::uuid,id,'DRV-LOW-03-BLACK-32','32','As shown','#111111',0 from public.products where slug='drive-lowers-03-black'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-LOW-03-BLACK-34')::uuid,id,'DRV-LOW-03-BLACK-34','34','As shown','#111111',0 from public.products where slug='drive-lowers-03-black'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-LOW-03-BLACK-36')::uuid,id,'DRV-LOW-03-BLACK-36','36','As shown','#111111',0 from public.products where slug='drive-lowers-03-black'
on conflict (sku) do nothing;
insert into public.products (id,department_id,category_id,brand,name,slug,description,base_price,compare_at_price,sku,is_featured,is_active,rating_avg,rating_count)
select md5('shop13-drive-drive-lowers-04-blue-fabric-closeup')::uuid,d.id,c.id,'Manjit Collections','Blue Fabric Closeup Lower','drive-lowers-04-blue-fabric-closeup','Blue Fabric Closeup Lower from Manjit Collections. Front and back views shown.',1199,1699,'DRV-LOW-04-BLUE-FABRIC-CLOSEUP',false,true,0,0
from public.departments d join public.categories c on c.department_id=d.id and c.slug='lowers' where d.slug='men'
on conflict (slug) do update set name=excluded.name,base_price=excluded.base_price,compare_at_price=excluded.compare_at_price,is_active=true;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1zndZMCJMd3gn_vXKEKBATt5i-Sf9Q57S')::uuid,id,'https://drive.google.com/thumbnail?id=1zndZMCJMd3gn_vXKEKBATt5i-Sf9Q57S&sz=w1200','Blue Fabric Closeup Lower front view',0,true from public.products where slug='drive-lowers-04-blue-fabric-closeup'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1h6kmDwEe83I6F23bKlRr-N8WUMvtCt7x')::uuid,id,'https://drive.google.com/thumbnail?id=1h6kmDwEe83I6F23bKlRr-N8WUMvtCt7x&sz=w1200','Blue Fabric Closeup Lower front view',1,false from public.products where slug='drive-lowers-04-blue-fabric-closeup'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1dVjyAqWAEr_4YObK7GpwyLn3IXZXMSiz')::uuid,id,'https://drive.google.com/thumbnail?id=1dVjyAqWAEr_4YObK7GpwyLn3IXZXMSiz&sz=w1200','Blue Fabric Closeup Lower front view',2,false from public.products where slug='drive-lowers-04-blue-fabric-closeup'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1HE8YLr6DfodhPDt0ljGnWgnIYMbiNyZZ')::uuid,id,'https://drive.google.com/thumbnail?id=1HE8YLr6DfodhPDt0ljGnWgnIYMbiNyZZ&sz=w1200','Blue Fabric Closeup Lower back view',3,false from public.products where slug='drive-lowers-04-blue-fabric-closeup'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1w_P4ySOHMWaKm9WZVtzyR8rN5Pqy4a0-')::uuid,id,'https://drive.google.com/thumbnail?id=1w_P4ySOHMWaKm9WZVtzyR8rN5Pqy4a0-&sz=w1200','Blue Fabric Closeup Lower accessories view',4,false from public.products where slug='drive-lowers-04-blue-fabric-closeup'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1iGfBvYjKazZ2R1QARTlglzWPXyrqv1SE')::uuid,id,'https://drive.google.com/thumbnail?id=1iGfBvYjKazZ2R1QARTlglzWPXyrqv1SE&sz=w1200','Blue Fabric Closeup Lower fabric view',5,false from public.products where slug='drive-lowers-04-blue-fabric-closeup'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1dEz8AyHNWrwAjQeZsZb0g2uWPxSkEPlH')::uuid,id,'https://drive.google.com/thumbnail?id=1dEz8AyHNWrwAjQeZsZb0g2uWPxSkEPlH&sz=w1200','Blue Fabric Closeup Lower inner view',6,false from public.products where slug='drive-lowers-04-blue-fabric-closeup'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1vDFwqLIKq73QLosCylfoPc0lWY-5Eygg')::uuid,id,'https://drive.google.com/thumbnail?id=1vDFwqLIKq73QLosCylfoPc0lWY-5Eygg&sz=w1200','Blue Fabric Closeup Lower bottom view',7,false from public.products where slug='drive-lowers-04-blue-fabric-closeup'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-17FzHFMNEOjDbJXG7KMfgl2gWRSheGFHu')::uuid,id,'https://drive.google.com/thumbnail?id=17FzHFMNEOjDbJXG7KMfgl2gWRSheGFHu&sz=w1200','Blue Fabric Closeup Lower waistband view',8,false from public.products where slug='drive-lowers-04-blue-fabric-closeup'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-LOW-04-BLUE-FABRIC-CLOSEUP-30')::uuid,id,'DRV-LOW-04-BLUE-FABRIC-CLOSEUP-30','30','As shown','#111111',0 from public.products where slug='drive-lowers-04-blue-fabric-closeup'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-LOW-04-BLUE-FABRIC-CLOSEUP-32')::uuid,id,'DRV-LOW-04-BLUE-FABRIC-CLOSEUP-32','32','As shown','#111111',0 from public.products where slug='drive-lowers-04-blue-fabric-closeup'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-LOW-04-BLUE-FABRIC-CLOSEUP-34')::uuid,id,'DRV-LOW-04-BLUE-FABRIC-CLOSEUP-34','34','As shown','#111111',0 from public.products where slug='drive-lowers-04-blue-fabric-closeup'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-LOW-04-BLUE-FABRIC-CLOSEUP-36')::uuid,id,'DRV-LOW-04-BLUE-FABRIC-CLOSEUP-36','36','As shown','#111111',0 from public.products where slug='drive-lowers-04-blue-fabric-closeup'
on conflict (sku) do nothing;
insert into public.products (id,department_id,category_id,brand,name,slug,description,base_price,compare_at_price,sku,is_featured,is_active,rating_avg,rating_count)
select md5('shop13-drive-drive-lowers-05-red')::uuid,d.id,c.id,'Manjit Collections','Red Lower','drive-lowers-05-red','Red Lower from Manjit Collections. Front and back views shown.',1199,1699,'DRV-LOW-05-RED',false,true,0,0
from public.departments d join public.categories c on c.department_id=d.id and c.slug='lowers' where d.slug='men'
on conflict (slug) do update set name=excluded.name,base_price=excluded.base_price,compare_at_price=excluded.compare_at_price,is_active=true;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1rjQjlTIDPYDivb5GyooZcWu3J6dPxT6S')::uuid,id,'https://drive.google.com/thumbnail?id=1rjQjlTIDPYDivb5GyooZcWu3J6dPxT6S&sz=w1200','Red Lower front view',0,true from public.products where slug='drive-lowers-05-red'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1ERcc-3HoCOhVwoDVmeV1_OPdp9ocfekX')::uuid,id,'https://drive.google.com/thumbnail?id=1ERcc-3HoCOhVwoDVmeV1_OPdp9ocfekX&sz=w1200','Red Lower back view',1,false from public.products where slug='drive-lowers-05-red'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1mEO0nTlP6OeOKLX1FGLRj8r7m0jYk5-Q')::uuid,id,'https://drive.google.com/thumbnail?id=1mEO0nTlP6OeOKLX1FGLRj8r7m0jYk5-Q&sz=w1200','Red Lower back view',2,false from public.products where slug='drive-lowers-05-red'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1EjVrl7vALeTjuO7Q8NNe5od7eOZrJTsB')::uuid,id,'https://drive.google.com/thumbnail?id=1EjVrl7vALeTjuO7Q8NNe5od7eOZrJTsB&sz=w1200','Red Lower accessories view',3,false from public.products where slug='drive-lowers-05-red'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-15fMKHhV9l056BXG0Zws7meJPwGDwi-nr')::uuid,id,'https://drive.google.com/thumbnail?id=15fMKHhV9l056BXG0Zws7meJPwGDwi-nr&sz=w1200','Red Lower fabric view',4,false from public.products where slug='drive-lowers-05-red'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1D3dpk3eNM0N-CsaIP5ZXLP_3uGjbZwRA')::uuid,id,'https://drive.google.com/thumbnail?id=1D3dpk3eNM0N-CsaIP5ZXLP_3uGjbZwRA&sz=w1200','Red Lower inner view',5,false from public.products where slug='drive-lowers-05-red'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1k3bNAwZygC7IKKwI-RAbK4y3BuBXwpl5')::uuid,id,'https://drive.google.com/thumbnail?id=1k3bNAwZygC7IKKwI-RAbK4y3BuBXwpl5&sz=w1200','Red Lower bottom view',6,false from public.products where slug='drive-lowers-05-red'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1RBpQanPB7ZrrOw7lLUQctu_msQCtCs-E')::uuid,id,'https://drive.google.com/thumbnail?id=1RBpQanPB7ZrrOw7lLUQctu_msQCtCs-E&sz=w1200','Red Lower waistband view',7,false from public.products where slug='drive-lowers-05-red'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-LOW-05-RED-30')::uuid,id,'DRV-LOW-05-RED-30','30','As shown','#111111',0 from public.products where slug='drive-lowers-05-red'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-LOW-05-RED-32')::uuid,id,'DRV-LOW-05-RED-32','32','As shown','#111111',0 from public.products where slug='drive-lowers-05-red'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-LOW-05-RED-34')::uuid,id,'DRV-LOW-05-RED-34','34','As shown','#111111',0 from public.products where slug='drive-lowers-05-red'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-LOW-05-RED-36')::uuid,id,'DRV-LOW-05-RED-36','36','As shown','#111111',0 from public.products where slug='drive-lowers-05-red'
on conflict (sku) do nothing;
insert into public.products (id,department_id,category_id,brand,name,slug,description,base_price,compare_at_price,sku,is_featured,is_active,rating_avg,rating_count)
select md5('shop13-drive-drive-lowers-06-brown')::uuid,d.id,c.id,'Manjit Collections','Brown Lower','drive-lowers-06-brown','Brown Lower from Manjit Collections. Front and back views shown.',1199,1699,'DRV-LOW-06-BROWN',false,true,0,0
from public.departments d join public.categories c on c.department_id=d.id and c.slug='lowers' where d.slug='men'
on conflict (slug) do update set name=excluded.name,base_price=excluded.base_price,compare_at_price=excluded.compare_at_price,is_active=true;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1cWauFvBqTIire7fsCfDgsLw__1Dhh6UH')::uuid,id,'https://drive.google.com/thumbnail?id=1cWauFvBqTIire7fsCfDgsLw__1Dhh6UH&sz=w1200','Brown Lower front view',0,true from public.products where slug='drive-lowers-06-brown'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-17UlvEcc4-Zds0N9Gz3fhJokpRejZU969')::uuid,id,'https://drive.google.com/thumbnail?id=17UlvEcc4-Zds0N9Gz3fhJokpRejZU969&sz=w1200','Brown Lower back view',1,false from public.products where slug='drive-lowers-06-brown'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1NfrYt3rBHUZXhFjpux4MsomC1pvu89Di')::uuid,id,'https://drive.google.com/thumbnail?id=1NfrYt3rBHUZXhFjpux4MsomC1pvu89Di&sz=w1200','Brown Lower accessories view',2,false from public.products where slug='drive-lowers-06-brown'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1PXgbAbYIXDzpTfRakZK7JEftSssAkVgp')::uuid,id,'https://drive.google.com/thumbnail?id=1PXgbAbYIXDzpTfRakZK7JEftSssAkVgp&sz=w1200','Brown Lower fabric view',3,false from public.products where slug='drive-lowers-06-brown'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1I0Qp831tPfOGtCnO9zoJ4mNM2GWv2uwZ')::uuid,id,'https://drive.google.com/thumbnail?id=1I0Qp831tPfOGtCnO9zoJ4mNM2GWv2uwZ&sz=w1200','Brown Lower inner view',4,false from public.products where slug='drive-lowers-06-brown'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1--sRxlv74rWem4xM2rM9EZVOwmuaiFBB')::uuid,id,'https://drive.google.com/thumbnail?id=1--sRxlv74rWem4xM2rM9EZVOwmuaiFBB&sz=w1200','Brown Lower bottom view',5,false from public.products where slug='drive-lowers-06-brown'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1OHS7xSfLw-41sgOZbAmqPH7U08MrU6cm')::uuid,id,'https://drive.google.com/thumbnail?id=1OHS7xSfLw-41sgOZbAmqPH7U08MrU6cm&sz=w1200','Brown Lower waistband view',6,false from public.products where slug='drive-lowers-06-brown'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-LOW-06-BROWN-30')::uuid,id,'DRV-LOW-06-BROWN-30','30','As shown','#111111',0 from public.products where slug='drive-lowers-06-brown'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-LOW-06-BROWN-32')::uuid,id,'DRV-LOW-06-BROWN-32','32','As shown','#111111',0 from public.products where slug='drive-lowers-06-brown'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-LOW-06-BROWN-34')::uuid,id,'DRV-LOW-06-BROWN-34','34','As shown','#111111',0 from public.products where slug='drive-lowers-06-brown'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-LOW-06-BROWN-36')::uuid,id,'DRV-LOW-06-BROWN-36','36','As shown','#111111',0 from public.products where slug='drive-lowers-06-brown'
on conflict (sku) do nothing;
insert into public.products (id,department_id,category_id,brand,name,slug,description,base_price,compare_at_price,sku,is_featured,is_active,rating_avg,rating_count)
select md5('shop13-drive-drive-lowers-07-light-grey')::uuid,d.id,c.id,'Manjit Collections','Light Grey Lower','drive-lowers-07-light-grey','Light Grey Lower from Manjit Collections. Front and back views shown.',1199,1699,'DRV-LOW-07-LIGHT-GREY',false,true,0,0
from public.departments d join public.categories c on c.department_id=d.id and c.slug='lowers' where d.slug='men'
on conflict (slug) do update set name=excluded.name,base_price=excluded.base_price,compare_at_price=excluded.compare_at_price,is_active=true;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1qN4yh-wVwB2WNqMttF-YI1mzaCxEZqQL')::uuid,id,'https://drive.google.com/thumbnail?id=1qN4yh-wVwB2WNqMttF-YI1mzaCxEZqQL&sz=w1200','Light Grey Lower front view',0,true from public.products where slug='drive-lowers-07-light-grey'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1aIaD-vfBnzqH80se6rVDx41iv1elg6yW')::uuid,id,'https://drive.google.com/thumbnail?id=1aIaD-vfBnzqH80se6rVDx41iv1elg6yW&sz=w1200','Light Grey Lower back view',1,false from public.products where slug='drive-lowers-07-light-grey'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1sO7IKspLNFqPVEiyxdKPqgcVD481sANJ')::uuid,id,'https://drive.google.com/thumbnail?id=1sO7IKspLNFqPVEiyxdKPqgcVD481sANJ&sz=w1200','Light Grey Lower accessories view',2,false from public.products where slug='drive-lowers-07-light-grey'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-14zLoFu0mlNdzX9vxUpO-Oha24KcSxjme')::uuid,id,'https://drive.google.com/thumbnail?id=14zLoFu0mlNdzX9vxUpO-Oha24KcSxjme&sz=w1200','Light Grey Lower fabric view',3,false from public.products where slug='drive-lowers-07-light-grey'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1gNCIVu9FzQlWNTbObACkbTcTxdPpGdIQ')::uuid,id,'https://drive.google.com/thumbnail?id=1gNCIVu9FzQlWNTbObACkbTcTxdPpGdIQ&sz=w1200','Light Grey Lower inner view',4,false from public.products where slug='drive-lowers-07-light-grey'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1RKXbdb6uYj8JrPV881lq8pD3espSJU85')::uuid,id,'https://drive.google.com/thumbnail?id=1RKXbdb6uYj8JrPV881lq8pD3espSJU85&sz=w1200','Light Grey Lower bottom view',5,false from public.products where slug='drive-lowers-07-light-grey'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1CoXjs8QuCnA4vREwaE6PhAYXQZVMmj2i')::uuid,id,'https://drive.google.com/thumbnail?id=1CoXjs8QuCnA4vREwaE6PhAYXQZVMmj2i&sz=w1200','Light Grey Lower waistband view',6,false from public.products where slug='drive-lowers-07-light-grey'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-LOW-07-LIGHT-GREY-30')::uuid,id,'DRV-LOW-07-LIGHT-GREY-30','30','As shown','#111111',0 from public.products where slug='drive-lowers-07-light-grey'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-LOW-07-LIGHT-GREY-32')::uuid,id,'DRV-LOW-07-LIGHT-GREY-32','32','As shown','#111111',0 from public.products where slug='drive-lowers-07-light-grey'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-LOW-07-LIGHT-GREY-34')::uuid,id,'DRV-LOW-07-LIGHT-GREY-34','34','As shown','#111111',0 from public.products where slug='drive-lowers-07-light-grey'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-LOW-07-LIGHT-GREY-36')::uuid,id,'DRV-LOW-07-LIGHT-GREY-36','36','As shown','#111111',0 from public.products where slug='drive-lowers-07-light-grey'
on conflict (sku) do nothing;
insert into public.products (id,department_id,category_id,brand,name,slug,description,base_price,compare_at_price,sku,is_featured,is_active,rating_avg,rating_count)
select md5('shop13-drive-drive-lowers-08-bootcut-black-oc')::uuid,d.id,c.id,'Manjit Collections','Bootcut Black Oc Lower','drive-lowers-08-bootcut-black-oc','Bootcut Black Oc Lower from Manjit Collections. Front and back views shown.',1199,1699,'DRV-LOW-08-BOOTCUT-BLACK-OC',false,true,0,0
from public.departments d join public.categories c on c.department_id=d.id and c.slug='lowers' where d.slug='men'
on conflict (slug) do update set name=excluded.name,base_price=excluded.base_price,compare_at_price=excluded.compare_at_price,is_active=true;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1e0oYUFQceCi1Gc31awi2aZfqEZPZA_uz')::uuid,id,'https://drive.google.com/thumbnail?id=1e0oYUFQceCi1Gc31awi2aZfqEZPZA_uz&sz=w1200','Bootcut Black Oc Lower front view',0,true from public.products where slug='drive-lowers-08-bootcut-black-oc'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1u2KfmDZ27bh6y_ekauOLQmnSJ6JViD1j')::uuid,id,'https://drive.google.com/thumbnail?id=1u2KfmDZ27bh6y_ekauOLQmnSJ6JViD1j&sz=w1200','Bootcut Black Oc Lower back view',1,false from public.products where slug='drive-lowers-08-bootcut-black-oc'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-16tld86KgRbr01vf7VKoQCQdgsmcmvJ1U')::uuid,id,'https://drive.google.com/thumbnail?id=16tld86KgRbr01vf7VKoQCQdgsmcmvJ1U&sz=w1200','Bootcut Black Oc Lower accessories view',2,false from public.products where slug='drive-lowers-08-bootcut-black-oc'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-12GknKPRmTE1cTvzvtpa8NWnmDckVl4Gl')::uuid,id,'https://drive.google.com/thumbnail?id=12GknKPRmTE1cTvzvtpa8NWnmDckVl4Gl&sz=w1200','Bootcut Black Oc Lower fabric view',3,false from public.products where slug='drive-lowers-08-bootcut-black-oc'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1YC6wcuWufHe_WbJdHKUw4hpyUcB4NHzG')::uuid,id,'https://drive.google.com/thumbnail?id=1YC6wcuWufHe_WbJdHKUw4hpyUcB4NHzG&sz=w1200','Bootcut Black Oc Lower inner view',4,false from public.products where slug='drive-lowers-08-bootcut-black-oc'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1v0d9SDj_54Sbw5h16fHUPfr7xUQ9vD2O')::uuid,id,'https://drive.google.com/thumbnail?id=1v0d9SDj_54Sbw5h16fHUPfr7xUQ9vD2O&sz=w1200','Bootcut Black Oc Lower bottom view',5,false from public.products where slug='drive-lowers-08-bootcut-black-oc'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1493mBBJly3fRd9gFgKJCVUYZ-xQ-Ru_K')::uuid,id,'https://drive.google.com/thumbnail?id=1493mBBJly3fRd9gFgKJCVUYZ-xQ-Ru_K&sz=w1200','Bootcut Black Oc Lower waistband view',6,false from public.products where slug='drive-lowers-08-bootcut-black-oc'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-LOW-08-BOOTCUT-BLACK-OC-30')::uuid,id,'DRV-LOW-08-BOOTCUT-BLACK-OC-30','30','As shown','#111111',0 from public.products where slug='drive-lowers-08-bootcut-black-oc'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-LOW-08-BOOTCUT-BLACK-OC-32')::uuid,id,'DRV-LOW-08-BOOTCUT-BLACK-OC-32','32','As shown','#111111',0 from public.products where slug='drive-lowers-08-bootcut-black-oc'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-LOW-08-BOOTCUT-BLACK-OC-34')::uuid,id,'DRV-LOW-08-BOOTCUT-BLACK-OC-34','34','As shown','#111111',0 from public.products where slug='drive-lowers-08-bootcut-black-oc'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-LOW-08-BOOTCUT-BLACK-OC-36')::uuid,id,'DRV-LOW-08-BOOTCUT-BLACK-OC-36','36','As shown','#111111',0 from public.products where slug='drive-lowers-08-bootcut-black-oc'
on conflict (sku) do nothing;
insert into public.products (id,department_id,category_id,brand,name,slug,description,base_price,compare_at_price,sku,is_featured,is_active,rating_avg,rating_count)
select md5('shop13-drive-drive-lowers-09-bootcut-black-youngla-inner-fleece')::uuid,d.id,c.id,'Manjit Collections','Bootcut Black Youngla Inner Fleece Lower','drive-lowers-09-bootcut-black-youngla-inner-fleece','Bootcut Black Youngla Inner Fleece Lower from Manjit Collections. Front and back views shown.',1199,1699,'DRV-LOW-09-BOOTCUT-BLACK-YOUNGLA-INNER-FLEECE',false,true,0,0
from public.departments d join public.categories c on c.department_id=d.id and c.slug='lowers' where d.slug='men'
on conflict (slug) do update set name=excluded.name,base_price=excluded.base_price,compare_at_price=excluded.compare_at_price,is_active=true;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-198dPFD_QLS0MROTpgjdtVMrss4UMIajD')::uuid,id,'https://drive.google.com/thumbnail?id=198dPFD_QLS0MROTpgjdtVMrss4UMIajD&sz=w1200','Bootcut Black Youngla Inner Fleece Lower front view',0,true from public.products where slug='drive-lowers-09-bootcut-black-youngla-inner-fleece'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1x9lAvBkofZavfhD7J_2P7Ohnpi1wjh8g')::uuid,id,'https://drive.google.com/thumbnail?id=1x9lAvBkofZavfhD7J_2P7Ohnpi1wjh8g&sz=w1200','Bootcut Black Youngla Inner Fleece Lower front view',1,false from public.products where slug='drive-lowers-09-bootcut-black-youngla-inner-fleece'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1FyHKhQrqndVJXyU1IauH7AR_nOdTRHIq')::uuid,id,'https://drive.google.com/thumbnail?id=1FyHKhQrqndVJXyU1IauH7AR_nOdTRHIq&sz=w1200','Bootcut Black Youngla Inner Fleece Lower back view',2,false from public.products where slug='drive-lowers-09-bootcut-black-youngla-inner-fleece'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1w-3v3Mcx5PxxGI77MwBVdY2JZCae4r3W')::uuid,id,'https://drive.google.com/thumbnail?id=1w-3v3Mcx5PxxGI77MwBVdY2JZCae4r3W&sz=w1200','Bootcut Black Youngla Inner Fleece Lower accessories view',3,false from public.products where slug='drive-lowers-09-bootcut-black-youngla-inner-fleece'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-164iI4FIYHstLWoMJIs4sxJtYLiEdG_0o')::uuid,id,'https://drive.google.com/thumbnail?id=164iI4FIYHstLWoMJIs4sxJtYLiEdG_0o&sz=w1200','Bootcut Black Youngla Inner Fleece Lower fabric view',4,false from public.products where slug='drive-lowers-09-bootcut-black-youngla-inner-fleece'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1HPlhrj3cXhxFPetqKQlrPfeDozkNGlDh')::uuid,id,'https://drive.google.com/thumbnail?id=1HPlhrj3cXhxFPetqKQlrPfeDozkNGlDh&sz=w1200','Bootcut Black Youngla Inner Fleece Lower inner view',5,false from public.products where slug='drive-lowers-09-bootcut-black-youngla-inner-fleece'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-19FROi0ClFtcu_2xd9Vns34k35qDHOK8K')::uuid,id,'https://drive.google.com/thumbnail?id=19FROi0ClFtcu_2xd9Vns34k35qDHOK8K&sz=w1200','Bootcut Black Youngla Inner Fleece Lower bottom view',6,false from public.products where slug='drive-lowers-09-bootcut-black-youngla-inner-fleece'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1cnMryT0k8sJclb5NRU8BhbYGmrZ9zX-O')::uuid,id,'https://drive.google.com/thumbnail?id=1cnMryT0k8sJclb5NRU8BhbYGmrZ9zX-O&sz=w1200','Bootcut Black Youngla Inner Fleece Lower waistband view',7,false from public.products where slug='drive-lowers-09-bootcut-black-youngla-inner-fleece'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-LOW-09-BOOTCUT-BLACK-YOUNGLA-INNER-FLEECE-30')::uuid,id,'DRV-LOW-09-BOOTCUT-BLACK-YOUNGLA-INNER-FLEECE-30','30','As shown','#111111',0 from public.products where slug='drive-lowers-09-bootcut-black-youngla-inner-fleece'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-LOW-09-BOOTCUT-BLACK-YOUNGLA-INNER-FLEECE-32')::uuid,id,'DRV-LOW-09-BOOTCUT-BLACK-YOUNGLA-INNER-FLEECE-32','32','As shown','#111111',0 from public.products where slug='drive-lowers-09-bootcut-black-youngla-inner-fleece'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-LOW-09-BOOTCUT-BLACK-YOUNGLA-INNER-FLEECE-34')::uuid,id,'DRV-LOW-09-BOOTCUT-BLACK-YOUNGLA-INNER-FLEECE-34','34','As shown','#111111',0 from public.products where slug='drive-lowers-09-bootcut-black-youngla-inner-fleece'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-LOW-09-BOOTCUT-BLACK-YOUNGLA-INNER-FLEECE-36')::uuid,id,'DRV-LOW-09-BOOTCUT-BLACK-YOUNGLA-INNER-FLEECE-36','36','As shown','#111111',0 from public.products where slug='drive-lowers-09-bootcut-black-youngla-inner-fleece'
on conflict (sku) do nothing;
insert into public.products (id,department_id,category_id,brand,name,slug,description,base_price,compare_at_price,sku,is_featured,is_active,rating_avg,rating_count)
select md5('shop13-drive-drive-lowers-10-bootcut-black-adidas')::uuid,d.id,c.id,'Manjit Collections','Bootcut Black Adidas Lower','drive-lowers-10-bootcut-black-adidas','Bootcut Black Adidas Lower from Manjit Collections. Front and back views shown.',1199,1699,'DRV-LOW-10-BOOTCUT-BLACK-ADIDAS',false,true,0,0
from public.departments d join public.categories c on c.department_id=d.id and c.slug='lowers' where d.slug='men'
on conflict (slug) do update set name=excluded.name,base_price=excluded.base_price,compare_at_price=excluded.compare_at_price,is_active=true;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1n1InFMvCTKJff6njVCdG7GQKGLLRipjc')::uuid,id,'https://drive.google.com/thumbnail?id=1n1InFMvCTKJff6njVCdG7GQKGLLRipjc&sz=w1200','Bootcut Black Adidas Lower front view',0,true from public.products where slug='drive-lowers-10-bootcut-black-adidas'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-18ZNufWJSP7sts6ozCYMtCfoQ4M0cJLa6')::uuid,id,'https://drive.google.com/thumbnail?id=18ZNufWJSP7sts6ozCYMtCfoQ4M0cJLa6&sz=w1200','Bootcut Black Adidas Lower back view',1,false from public.products where slug='drive-lowers-10-bootcut-black-adidas'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1dzicoMNBvVrCjnrTgbV2lou1liQVcYsF')::uuid,id,'https://drive.google.com/thumbnail?id=1dzicoMNBvVrCjnrTgbV2lou1liQVcYsF&sz=w1200','Bootcut Black Adidas Lower accessories view',2,false from public.products where slug='drive-lowers-10-bootcut-black-adidas'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1HbgdquQTY1abi1_jPCVIw0fOkC4O4jWn')::uuid,id,'https://drive.google.com/thumbnail?id=1HbgdquQTY1abi1_jPCVIw0fOkC4O4jWn&sz=w1200','Bootcut Black Adidas Lower fabric view',3,false from public.products where slug='drive-lowers-10-bootcut-black-adidas'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-167dH5k5VmPJ9yV6eiNjib-moDaqvc_Xv')::uuid,id,'https://drive.google.com/thumbnail?id=167dH5k5VmPJ9yV6eiNjib-moDaqvc_Xv&sz=w1200','Bootcut Black Adidas Lower inner view',4,false from public.products where slug='drive-lowers-10-bootcut-black-adidas'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1luZuUOOtBgxBKZrRMJqx3KzTP7Zg7YYI')::uuid,id,'https://drive.google.com/thumbnail?id=1luZuUOOtBgxBKZrRMJqx3KzTP7Zg7YYI&sz=w1200','Bootcut Black Adidas Lower bottom view',5,false from public.products where slug='drive-lowers-10-bootcut-black-adidas'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1Ju_O4KYvqDpWA1-jRL58I1DlQqU4M_z5')::uuid,id,'https://drive.google.com/thumbnail?id=1Ju_O4KYvqDpWA1-jRL58I1DlQqU4M_z5&sz=w1200','Bootcut Black Adidas Lower waistband view',6,false from public.products where slug='drive-lowers-10-bootcut-black-adidas'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-LOW-10-BOOTCUT-BLACK-ADIDAS-30')::uuid,id,'DRV-LOW-10-BOOTCUT-BLACK-ADIDAS-30','30','As shown','#111111',0 from public.products where slug='drive-lowers-10-bootcut-black-adidas'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-LOW-10-BOOTCUT-BLACK-ADIDAS-32')::uuid,id,'DRV-LOW-10-BOOTCUT-BLACK-ADIDAS-32','32','As shown','#111111',0 from public.products where slug='drive-lowers-10-bootcut-black-adidas'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-LOW-10-BOOTCUT-BLACK-ADIDAS-34')::uuid,id,'DRV-LOW-10-BOOTCUT-BLACK-ADIDAS-34','34','As shown','#111111',0 from public.products where slug='drive-lowers-10-bootcut-black-adidas'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-LOW-10-BOOTCUT-BLACK-ADIDAS-36')::uuid,id,'DRV-LOW-10-BOOTCUT-BLACK-ADIDAS-36','36','As shown','#111111',0 from public.products where slug='drive-lowers-10-bootcut-black-adidas'
on conflict (sku) do nothing;
insert into public.products (id,department_id,category_id,brand,name,slug,description,base_price,compare_at_price,sku,is_featured,is_active,rating_avg,rating_count)
select md5('shop13-drive-drive-lowers-11-bootcut-black-asics-bottom-flare-hem')::uuid,d.id,c.id,'Manjit Collections','Bootcut Black Asics Bottom Flare Hem Lower','drive-lowers-11-bootcut-black-asics-bottom-flare-hem','Bootcut Black Asics Bottom Flare Hem Lower from Manjit Collections. Front and back views shown.',1199,1699,'DRV-LOW-11-BOOTCUT-BLACK-ASICS-BOTTOM-FLARE-HEM',false,true,0,0
from public.departments d join public.categories c on c.department_id=d.id and c.slug='lowers' where d.slug='men'
on conflict (slug) do update set name=excluded.name,base_price=excluded.base_price,compare_at_price=excluded.compare_at_price,is_active=true;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1xG_XYcIXJSUDiw-inoWDWnuwFPttbZZU')::uuid,id,'https://drive.google.com/thumbnail?id=1xG_XYcIXJSUDiw-inoWDWnuwFPttbZZU&sz=w1200','Bootcut Black Asics Bottom Flare Hem Lower front view',0,true from public.products where slug='drive-lowers-11-bootcut-black-asics-bottom-flare-hem'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1UvA6tFCIQ-jEgkpM2ZSWCgL0ucQ-qVUX')::uuid,id,'https://drive.google.com/thumbnail?id=1UvA6tFCIQ-jEgkpM2ZSWCgL0ucQ-qVUX&sz=w1200','Bootcut Black Asics Bottom Flare Hem Lower front view',1,false from public.products where slug='drive-lowers-11-bootcut-black-asics-bottom-flare-hem'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1IZ456-CzrVRpUnMbJXeZHal8yJRXWty1')::uuid,id,'https://drive.google.com/thumbnail?id=1IZ456-CzrVRpUnMbJXeZHal8yJRXWty1&sz=w1200','Bootcut Black Asics Bottom Flare Hem Lower front view',2,false from public.products where slug='drive-lowers-11-bootcut-black-asics-bottom-flare-hem'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1s8420xZqy2T0gGG9kDoAKIBl4oilgtEw')::uuid,id,'https://drive.google.com/thumbnail?id=1s8420xZqy2T0gGG9kDoAKIBl4oilgtEw&sz=w1200','Bootcut Black Asics Bottom Flare Hem Lower front view',3,false from public.products where slug='drive-lowers-11-bootcut-black-asics-bottom-flare-hem'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1CznM_bUQcnYdBjYTqeaZsKE3jL0q59My')::uuid,id,'https://drive.google.com/thumbnail?id=1CznM_bUQcnYdBjYTqeaZsKE3jL0q59My&sz=w1200','Bootcut Black Asics Bottom Flare Hem Lower back view',4,false from public.products where slug='drive-lowers-11-bootcut-black-asics-bottom-flare-hem'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1f3C4anXCzHBYpyZUN5_VRiC4m4vdYQzx')::uuid,id,'https://drive.google.com/thumbnail?id=1f3C4anXCzHBYpyZUN5_VRiC4m4vdYQzx&sz=w1200','Bootcut Black Asics Bottom Flare Hem Lower accessories view',5,false from public.products where slug='drive-lowers-11-bootcut-black-asics-bottom-flare-hem'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1fGOaOhJi_hov3ct8xhlXv39L3AsXhDn6')::uuid,id,'https://drive.google.com/thumbnail?id=1fGOaOhJi_hov3ct8xhlXv39L3AsXhDn6&sz=w1200','Bootcut Black Asics Bottom Flare Hem Lower fabric view',6,false from public.products where slug='drive-lowers-11-bootcut-black-asics-bottom-flare-hem'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-19fQcxjj_SD_Vm93saAL_4TRQ3EgVjENL')::uuid,id,'https://drive.google.com/thumbnail?id=19fQcxjj_SD_Vm93saAL_4TRQ3EgVjENL&sz=w1200','Bootcut Black Asics Bottom Flare Hem Lower inner view',7,false from public.products where slug='drive-lowers-11-bootcut-black-asics-bottom-flare-hem'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1VuNYT2XBpNv19xMirSOQwnplw8ZcjznZ')::uuid,id,'https://drive.google.com/thumbnail?id=1VuNYT2XBpNv19xMirSOQwnplw8ZcjznZ&sz=w1200','Bootcut Black Asics Bottom Flare Hem Lower bottom view',8,false from public.products where slug='drive-lowers-11-bootcut-black-asics-bottom-flare-hem'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1m9H2v7bnFdKBZ4P8WxdBaddr45MvO4FI')::uuid,id,'https://drive.google.com/thumbnail?id=1m9H2v7bnFdKBZ4P8WxdBaddr45MvO4FI&sz=w1200','Bootcut Black Asics Bottom Flare Hem Lower waistband view',9,false from public.products where slug='drive-lowers-11-bootcut-black-asics-bottom-flare-hem'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-LOW-11-BOOTCUT-BLACK-ASICS-BOTTOM-FLARE-HEM-30')::uuid,id,'DRV-LOW-11-BOOTCUT-BLACK-ASICS-BOTTOM-FLARE-HEM-30','30','As shown','#111111',0 from public.products where slug='drive-lowers-11-bootcut-black-asics-bottom-flare-hem'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-LOW-11-BOOTCUT-BLACK-ASICS-BOTTOM-FLARE-HEM-32')::uuid,id,'DRV-LOW-11-BOOTCUT-BLACK-ASICS-BOTTOM-FLARE-HEM-32','32','As shown','#111111',0 from public.products where slug='drive-lowers-11-bootcut-black-asics-bottom-flare-hem'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-LOW-11-BOOTCUT-BLACK-ASICS-BOTTOM-FLARE-HEM-34')::uuid,id,'DRV-LOW-11-BOOTCUT-BLACK-ASICS-BOTTOM-FLARE-HEM-34','34','As shown','#111111',0 from public.products where slug='drive-lowers-11-bootcut-black-asics-bottom-flare-hem'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-LOW-11-BOOTCUT-BLACK-ASICS-BOTTOM-FLARE-HEM-36')::uuid,id,'DRV-LOW-11-BOOTCUT-BLACK-ASICS-BOTTOM-FLARE-HEM-36','36','As shown','#111111',0 from public.products where slug='drive-lowers-11-bootcut-black-asics-bottom-flare-hem'
on conflict (sku) do nothing;
insert into public.products (id,department_id,category_id,brand,name,slug,description,base_price,compare_at_price,sku,is_featured,is_active,rating_avg,rating_count)
select md5('shop13-drive-drive-lowers-12-bootcut-black-nike-bottom-flare-hem')::uuid,d.id,c.id,'Manjit Collections','Bootcut Black Nike Bottom Flare Hem Lower','drive-lowers-12-bootcut-black-nike-bottom-flare-hem','Bootcut Black Nike Bottom Flare Hem Lower from Manjit Collections. Front and back views shown.',1199,1699,'DRV-LOW-12-BOOTCUT-BLACK-NIKE-BOTTOM-FLARE-HEM',false,true,0,0
from public.departments d join public.categories c on c.department_id=d.id and c.slug='lowers' where d.slug='men'
on conflict (slug) do update set name=excluded.name,base_price=excluded.base_price,compare_at_price=excluded.compare_at_price,is_active=true;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1Za_CZcIrGudrIbfujQsjpPdw4vptJns3')::uuid,id,'https://drive.google.com/thumbnail?id=1Za_CZcIrGudrIbfujQsjpPdw4vptJns3&sz=w1200','Bootcut Black Nike Bottom Flare Hem Lower front view',0,true from public.products where slug='drive-lowers-12-bootcut-black-nike-bottom-flare-hem'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1_FBuzv1VUxh0RDZ5c9OmPuPdf4GObPmd')::uuid,id,'https://drive.google.com/thumbnail?id=1_FBuzv1VUxh0RDZ5c9OmPuPdf4GObPmd&sz=w1200','Bootcut Black Nike Bottom Flare Hem Lower front view',1,false from public.products where slug='drive-lowers-12-bootcut-black-nike-bottom-flare-hem'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1I6IQ63Fy6WdKNYgJRCZ0MAZ3xtYXyJ19')::uuid,id,'https://drive.google.com/thumbnail?id=1I6IQ63Fy6WdKNYgJRCZ0MAZ3xtYXyJ19&sz=w1200','Bootcut Black Nike Bottom Flare Hem Lower back view',2,false from public.products where slug='drive-lowers-12-bootcut-black-nike-bottom-flare-hem'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1mvRJGuMsOGBh597lC_EiyncH0JnJOS5t')::uuid,id,'https://drive.google.com/thumbnail?id=1mvRJGuMsOGBh597lC_EiyncH0JnJOS5t&sz=w1200','Bootcut Black Nike Bottom Flare Hem Lower accessories view',3,false from public.products where slug='drive-lowers-12-bootcut-black-nike-bottom-flare-hem'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1U-ZNrjrNctsFw_3ImJM_HLluv8ZCTMSU')::uuid,id,'https://drive.google.com/thumbnail?id=1U-ZNrjrNctsFw_3ImJM_HLluv8ZCTMSU&sz=w1200','Bootcut Black Nike Bottom Flare Hem Lower fabric view',4,false from public.products where slug='drive-lowers-12-bootcut-black-nike-bottom-flare-hem'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1LX9wZ9vTKX5RdEbv8RC1bi63IT8ooJ0E')::uuid,id,'https://drive.google.com/thumbnail?id=1LX9wZ9vTKX5RdEbv8RC1bi63IT8ooJ0E&sz=w1200','Bootcut Black Nike Bottom Flare Hem Lower inner view',5,false from public.products where slug='drive-lowers-12-bootcut-black-nike-bottom-flare-hem'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1IBD4N5SOQGWMld_WglGFF4wzkIXBSfpG')::uuid,id,'https://drive.google.com/thumbnail?id=1IBD4N5SOQGWMld_WglGFF4wzkIXBSfpG&sz=w1200','Bootcut Black Nike Bottom Flare Hem Lower bottom view',6,false from public.products where slug='drive-lowers-12-bootcut-black-nike-bottom-flare-hem'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1k_Vvy13NmMtqk3hgrVQpDwmPIKKvog7l')::uuid,id,'https://drive.google.com/thumbnail?id=1k_Vvy13NmMtqk3hgrVQpDwmPIKKvog7l&sz=w1200','Bootcut Black Nike Bottom Flare Hem Lower waistband view',7,false from public.products where slug='drive-lowers-12-bootcut-black-nike-bottom-flare-hem'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-LOW-12-BOOTCUT-BLACK-NIKE-BOTTOM-FLARE-HEM-30')::uuid,id,'DRV-LOW-12-BOOTCUT-BLACK-NIKE-BOTTOM-FLARE-HEM-30','30','As shown','#111111',0 from public.products where slug='drive-lowers-12-bootcut-black-nike-bottom-flare-hem'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-LOW-12-BOOTCUT-BLACK-NIKE-BOTTOM-FLARE-HEM-32')::uuid,id,'DRV-LOW-12-BOOTCUT-BLACK-NIKE-BOTTOM-FLARE-HEM-32','32','As shown','#111111',0 from public.products where slug='drive-lowers-12-bootcut-black-nike-bottom-flare-hem'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-LOW-12-BOOTCUT-BLACK-NIKE-BOTTOM-FLARE-HEM-34')::uuid,id,'DRV-LOW-12-BOOTCUT-BLACK-NIKE-BOTTOM-FLARE-HEM-34','34','As shown','#111111',0 from public.products where slug='drive-lowers-12-bootcut-black-nike-bottom-flare-hem'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-LOW-12-BOOTCUT-BLACK-NIKE-BOTTOM-FLARE-HEM-36')::uuid,id,'DRV-LOW-12-BOOTCUT-BLACK-NIKE-BOTTOM-FLARE-HEM-36','36','As shown','#111111',0 from public.products where slug='drive-lowers-12-bootcut-black-nike-bottom-flare-hem'
on conflict (sku) do nothing;
insert into public.products (id,department_id,category_id,brand,name,slug,description,base_price,compare_at_price,sku,is_featured,is_active,rating_avg,rating_count)
select md5('shop13-drive-drive-lowers-13-bootcut-black-gymshark-bottom-flare-hem')::uuid,d.id,c.id,'Manjit Collections','Bootcut Black Gymshark Bottom Flare Hem Lower','drive-lowers-13-bootcut-black-gymshark-bottom-flare-hem','Bootcut Black Gymshark Bottom Flare Hem Lower from Manjit Collections. Front and back views shown.',1199,1699,'DRV-LOW-13-BOOTCUT-BLACK-GYMSHARK-BOTTOM-FLARE-HEM',false,true,0,0
from public.departments d join public.categories c on c.department_id=d.id and c.slug='lowers' where d.slug='men'
on conflict (slug) do update set name=excluded.name,base_price=excluded.base_price,compare_at_price=excluded.compare_at_price,is_active=true;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1fxK6Qv2sgD532P9280QrhklEc6QGn9Tq')::uuid,id,'https://drive.google.com/thumbnail?id=1fxK6Qv2sgD532P9280QrhklEc6QGn9Tq&sz=w1200','Bootcut Black Gymshark Bottom Flare Hem Lower front view',0,true from public.products where slug='drive-lowers-13-bootcut-black-gymshark-bottom-flare-hem'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1zlSJkUS8EqjAOCoGIckeIB0PU_btxeVA')::uuid,id,'https://drive.google.com/thumbnail?id=1zlSJkUS8EqjAOCoGIckeIB0PU_btxeVA&sz=w1200','Bootcut Black Gymshark Bottom Flare Hem Lower front view',1,false from public.products where slug='drive-lowers-13-bootcut-black-gymshark-bottom-flare-hem'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1tkXE26NhFZTKpNWWceB-iRP_rmP9Uy1J')::uuid,id,'https://drive.google.com/thumbnail?id=1tkXE26NhFZTKpNWWceB-iRP_rmP9Uy1J&sz=w1200','Bootcut Black Gymshark Bottom Flare Hem Lower front view',2,false from public.products where slug='drive-lowers-13-bootcut-black-gymshark-bottom-flare-hem'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1zxzahjB8cbaZMJk_YpyeA4gCajxrs4qv')::uuid,id,'https://drive.google.com/thumbnail?id=1zxzahjB8cbaZMJk_YpyeA4gCajxrs4qv&sz=w1200','Bootcut Black Gymshark Bottom Flare Hem Lower back view',3,false from public.products where slug='drive-lowers-13-bootcut-black-gymshark-bottom-flare-hem'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1_oV5VNiUuloXG7vjAoIwqC78Zwj16_5u')::uuid,id,'https://drive.google.com/thumbnail?id=1_oV5VNiUuloXG7vjAoIwqC78Zwj16_5u&sz=w1200','Bootcut Black Gymshark Bottom Flare Hem Lower accessories view',4,false from public.products where slug='drive-lowers-13-bootcut-black-gymshark-bottom-flare-hem'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-15gd6AWTjMRDeCxr4K5LY4-qybiOx-2C7')::uuid,id,'https://drive.google.com/thumbnail?id=15gd6AWTjMRDeCxr4K5LY4-qybiOx-2C7&sz=w1200','Bootcut Black Gymshark Bottom Flare Hem Lower fabric view',5,false from public.products where slug='drive-lowers-13-bootcut-black-gymshark-bottom-flare-hem'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-15GR_oYW5Ya_M8nRPyqAXM7zcTlXuvFBG')::uuid,id,'https://drive.google.com/thumbnail?id=15GR_oYW5Ya_M8nRPyqAXM7zcTlXuvFBG&sz=w1200','Bootcut Black Gymshark Bottom Flare Hem Lower inner view',6,false from public.products where slug='drive-lowers-13-bootcut-black-gymshark-bottom-flare-hem'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1SM4jCidg_5IboaFxzgu60cTH8J8X1kmb')::uuid,id,'https://drive.google.com/thumbnail?id=1SM4jCidg_5IboaFxzgu60cTH8J8X1kmb&sz=w1200','Bootcut Black Gymshark Bottom Flare Hem Lower bottom view',7,false from public.products where slug='drive-lowers-13-bootcut-black-gymshark-bottom-flare-hem'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1VjKgqvP0W9tWNW7v6Ik7DH_jRwylYNF0')::uuid,id,'https://drive.google.com/thumbnail?id=1VjKgqvP0W9tWNW7v6Ik7DH_jRwylYNF0&sz=w1200','Bootcut Black Gymshark Bottom Flare Hem Lower waistband view',8,false from public.products where slug='drive-lowers-13-bootcut-black-gymshark-bottom-flare-hem'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-LOW-13-BOOTCUT-BLACK-GYMSHARK-BOTTOM-FLARE-HEM-30')::uuid,id,'DRV-LOW-13-BOOTCUT-BLACK-GYMSHARK-BOTTOM-FLARE-HEM-30','30','As shown','#111111',0 from public.products where slug='drive-lowers-13-bootcut-black-gymshark-bottom-flare-hem'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-LOW-13-BOOTCUT-BLACK-GYMSHARK-BOTTOM-FLARE-HEM-32')::uuid,id,'DRV-LOW-13-BOOTCUT-BLACK-GYMSHARK-BOTTOM-FLARE-HEM-32','32','As shown','#111111',0 from public.products where slug='drive-lowers-13-bootcut-black-gymshark-bottom-flare-hem'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-LOW-13-BOOTCUT-BLACK-GYMSHARK-BOTTOM-FLARE-HEM-34')::uuid,id,'DRV-LOW-13-BOOTCUT-BLACK-GYMSHARK-BOTTOM-FLARE-HEM-34','34','As shown','#111111',0 from public.products where slug='drive-lowers-13-bootcut-black-gymshark-bottom-flare-hem'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-LOW-13-BOOTCUT-BLACK-GYMSHARK-BOTTOM-FLARE-HEM-36')::uuid,id,'DRV-LOW-13-BOOTCUT-BLACK-GYMSHARK-BOTTOM-FLARE-HEM-36','36','As shown','#111111',0 from public.products where slug='drive-lowers-13-bootcut-black-gymshark-bottom-flare-hem'
on conflict (sku) do nothing;
insert into public.products (id,department_id,category_id,brand,name,slug,description,base_price,compare_at_price,sku,is_featured,is_active,rating_avg,rating_count)
select md5('shop13-drive-drive-lowers-14-straight-black-ax')::uuid,d.id,c.id,'Manjit Collections','Straight Black Ax Lower','drive-lowers-14-straight-black-ax','Straight Black Ax Lower from Manjit Collections. Front and back views shown.',1199,1699,'DRV-LOW-14-STRAIGHT-BLACK-AX',false,true,0,0
from public.departments d join public.categories c on c.department_id=d.id and c.slug='lowers' where d.slug='men'
on conflict (slug) do update set name=excluded.name,base_price=excluded.base_price,compare_at_price=excluded.compare_at_price,is_active=true;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1-zC0oBpcRrYfuwu958r1bvqUAFsjl7xC')::uuid,id,'https://drive.google.com/thumbnail?id=1-zC0oBpcRrYfuwu958r1bvqUAFsjl7xC&sz=w1200','Straight Black Ax Lower front view',0,true from public.products where slug='drive-lowers-14-straight-black-ax'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1FpbmS7SS6hawWPE2klfCbABndiL_1kdN')::uuid,id,'https://drive.google.com/thumbnail?id=1FpbmS7SS6hawWPE2klfCbABndiL_1kdN&sz=w1200','Straight Black Ax Lower back view',1,false from public.products where slug='drive-lowers-14-straight-black-ax'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1T8zC-lUuftt8cda_f0BCyUkJz1pIWY9q')::uuid,id,'https://drive.google.com/thumbnail?id=1T8zC-lUuftt8cda_f0BCyUkJz1pIWY9q&sz=w1200','Straight Black Ax Lower accessories view',2,false from public.products where slug='drive-lowers-14-straight-black-ax'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1IrUsQOZpZcsWwEYZiB-DVUOmmlwaXSzw')::uuid,id,'https://drive.google.com/thumbnail?id=1IrUsQOZpZcsWwEYZiB-DVUOmmlwaXSzw&sz=w1200','Straight Black Ax Lower fabric view',3,false from public.products where slug='drive-lowers-14-straight-black-ax'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1fuGox4VoT66oJFM_r22ErRp2pNkrT5PV')::uuid,id,'https://drive.google.com/thumbnail?id=1fuGox4VoT66oJFM_r22ErRp2pNkrT5PV&sz=w1200','Straight Black Ax Lower inner view',4,false from public.products where slug='drive-lowers-14-straight-black-ax'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1z2KX8BANJgvT00owlj61jhrEConXafBE')::uuid,id,'https://drive.google.com/thumbnail?id=1z2KX8BANJgvT00owlj61jhrEConXafBE&sz=w1200','Straight Black Ax Lower bottom view',5,false from public.products where slug='drive-lowers-14-straight-black-ax'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1RZYGabCHKkS3vTjc8iJmjIDDhoLjqywa')::uuid,id,'https://drive.google.com/thumbnail?id=1RZYGabCHKkS3vTjc8iJmjIDDhoLjqywa&sz=w1200','Straight Black Ax Lower waistband view',6,false from public.products where slug='drive-lowers-14-straight-black-ax'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-LOW-14-STRAIGHT-BLACK-AX-30')::uuid,id,'DRV-LOW-14-STRAIGHT-BLACK-AX-30','30','As shown','#111111',0 from public.products where slug='drive-lowers-14-straight-black-ax'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-LOW-14-STRAIGHT-BLACK-AX-32')::uuid,id,'DRV-LOW-14-STRAIGHT-BLACK-AX-32','32','As shown','#111111',0 from public.products where slug='drive-lowers-14-straight-black-ax'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-LOW-14-STRAIGHT-BLACK-AX-34')::uuid,id,'DRV-LOW-14-STRAIGHT-BLACK-AX-34','34','As shown','#111111',0 from public.products where slug='drive-lowers-14-straight-black-ax'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-LOW-14-STRAIGHT-BLACK-AX-36')::uuid,id,'DRV-LOW-14-STRAIGHT-BLACK-AX-36','36','As shown','#111111',0 from public.products where slug='drive-lowers-14-straight-black-ax'
on conflict (sku) do nothing;
insert into public.products (id,department_id,category_id,brand,name,slug,description,base_price,compare_at_price,sku,is_featured,is_active,rating_avg,rating_count)
select md5('shop13-drive-drive-lowers-15-straight-grey-ax')::uuid,d.id,c.id,'Manjit Collections','Straight Grey Ax Lower','drive-lowers-15-straight-grey-ax','Straight Grey Ax Lower from Manjit Collections. Front and back views shown.',1199,1699,'DRV-LOW-15-STRAIGHT-GREY-AX',false,true,0,0
from public.departments d join public.categories c on c.department_id=d.id and c.slug='lowers' where d.slug='men'
on conflict (slug) do update set name=excluded.name,base_price=excluded.base_price,compare_at_price=excluded.compare_at_price,is_active=true;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1Wriqko6ZSVITh3uErfBI_T4xbWKAK5-F')::uuid,id,'https://drive.google.com/thumbnail?id=1Wriqko6ZSVITh3uErfBI_T4xbWKAK5-F&sz=w1200','Straight Grey Ax Lower front view',0,true from public.products where slug='drive-lowers-15-straight-grey-ax'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1pTmn--7ryiFsllMaXl956wc4AQqfd_oL')::uuid,id,'https://drive.google.com/thumbnail?id=1pTmn--7ryiFsllMaXl956wc4AQqfd_oL&sz=w1200','Straight Grey Ax Lower back view',1,false from public.products where slug='drive-lowers-15-straight-grey-ax'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1-PWEOBFo52C46lBD_s_0HBr5p766kGHZ')::uuid,id,'https://drive.google.com/thumbnail?id=1-PWEOBFo52C46lBD_s_0HBr5p766kGHZ&sz=w1200','Straight Grey Ax Lower accessories view',2,false from public.products where slug='drive-lowers-15-straight-grey-ax'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1lN895BtR8V3a7o_jjaNts8mUjWSw4OcL')::uuid,id,'https://drive.google.com/thumbnail?id=1lN895BtR8V3a7o_jjaNts8mUjWSw4OcL&sz=w1200','Straight Grey Ax Lower fabric view',3,false from public.products where slug='drive-lowers-15-straight-grey-ax'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1EF2MX36DhxTjBVA2Fm7S264HcGT_ruQu')::uuid,id,'https://drive.google.com/thumbnail?id=1EF2MX36DhxTjBVA2Fm7S264HcGT_ruQu&sz=w1200','Straight Grey Ax Lower inner view',4,false from public.products where slug='drive-lowers-15-straight-grey-ax'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1nvgbKhYQptnNsqieegkiJ_QK8OzY7eTN')::uuid,id,'https://drive.google.com/thumbnail?id=1nvgbKhYQptnNsqieegkiJ_QK8OzY7eTN&sz=w1200','Straight Grey Ax Lower bottom view',5,false from public.products where slug='drive-lowers-15-straight-grey-ax'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1AVgZ6DvLClDa7ffwycZLIaXf8-p_E90q')::uuid,id,'https://drive.google.com/thumbnail?id=1AVgZ6DvLClDa7ffwycZLIaXf8-p_E90q&sz=w1200','Straight Grey Ax Lower waistband view',6,false from public.products where slug='drive-lowers-15-straight-grey-ax'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-LOW-15-STRAIGHT-GREY-AX-30')::uuid,id,'DRV-LOW-15-STRAIGHT-GREY-AX-30','30','As shown','#111111',0 from public.products where slug='drive-lowers-15-straight-grey-ax'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-LOW-15-STRAIGHT-GREY-AX-32')::uuid,id,'DRV-LOW-15-STRAIGHT-GREY-AX-32','32','As shown','#111111',0 from public.products where slug='drive-lowers-15-straight-grey-ax'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-LOW-15-STRAIGHT-GREY-AX-34')::uuid,id,'DRV-LOW-15-STRAIGHT-GREY-AX-34','34','As shown','#111111',0 from public.products where slug='drive-lowers-15-straight-grey-ax'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-LOW-15-STRAIGHT-GREY-AX-36')::uuid,id,'DRV-LOW-15-STRAIGHT-GREY-AX-36','36','As shown','#111111',0 from public.products where slug='drive-lowers-15-straight-grey-ax'
on conflict (sku) do nothing;
insert into public.products (id,department_id,category_id,brand,name,slug,description,base_price,compare_at_price,sku,is_featured,is_active,rating_avg,rating_count)
select md5('shop13-drive-drive-lowers-16-straight-black-oc')::uuid,d.id,c.id,'Manjit Collections','Straight Black Oc Lower','drive-lowers-16-straight-black-oc','Straight Black Oc Lower from Manjit Collections. Front and back views shown.',1199,1699,'DRV-LOW-16-STRAIGHT-BLACK-OC',false,true,0,0
from public.departments d join public.categories c on c.department_id=d.id and c.slug='lowers' where d.slug='men'
on conflict (slug) do update set name=excluded.name,base_price=excluded.base_price,compare_at_price=excluded.compare_at_price,is_active=true;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1QnNwdTSsVYkTOIzzWDDe3kTnmZD7pGsh')::uuid,id,'https://drive.google.com/thumbnail?id=1QnNwdTSsVYkTOIzzWDDe3kTnmZD7pGsh&sz=w1200','Straight Black Oc Lower front view',0,true from public.products where slug='drive-lowers-16-straight-black-oc'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1auvJFQG8g5L8oMFF6ovupOsB6JVFKiOr')::uuid,id,'https://drive.google.com/thumbnail?id=1auvJFQG8g5L8oMFF6ovupOsB6JVFKiOr&sz=w1200','Straight Black Oc Lower back view',1,false from public.products where slug='drive-lowers-16-straight-black-oc'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1lcGaXz1c47ikNc5SWNoBoVLbIZy259Gq')::uuid,id,'https://drive.google.com/thumbnail?id=1lcGaXz1c47ikNc5SWNoBoVLbIZy259Gq&sz=w1200','Straight Black Oc Lower accessories view',2,false from public.products where slug='drive-lowers-16-straight-black-oc'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1NutBylMqvrZWW75soHeHW5ZgfGHFSUhT')::uuid,id,'https://drive.google.com/thumbnail?id=1NutBylMqvrZWW75soHeHW5ZgfGHFSUhT&sz=w1200','Straight Black Oc Lower fabric view',3,false from public.products where slug='drive-lowers-16-straight-black-oc'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1uJZ48ZKheF-3gOErZfzbuz1aR0MQd8OD')::uuid,id,'https://drive.google.com/thumbnail?id=1uJZ48ZKheF-3gOErZfzbuz1aR0MQd8OD&sz=w1200','Straight Black Oc Lower inner view',4,false from public.products where slug='drive-lowers-16-straight-black-oc'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1pkzfbiKejxysOdmy4bpJn7SB0nK_c7_0')::uuid,id,'https://drive.google.com/thumbnail?id=1pkzfbiKejxysOdmy4bpJn7SB0nK_c7_0&sz=w1200','Straight Black Oc Lower bottom view',5,false from public.products where slug='drive-lowers-16-straight-black-oc'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1MVFr8UYXOMYBfrTWisi73UZPdzPsNON4')::uuid,id,'https://drive.google.com/thumbnail?id=1MVFr8UYXOMYBfrTWisi73UZPdzPsNON4&sz=w1200','Straight Black Oc Lower waistband view',6,false from public.products where slug='drive-lowers-16-straight-black-oc'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-LOW-16-STRAIGHT-BLACK-OC-30')::uuid,id,'DRV-LOW-16-STRAIGHT-BLACK-OC-30','30','As shown','#111111',0 from public.products where slug='drive-lowers-16-straight-black-oc'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-LOW-16-STRAIGHT-BLACK-OC-32')::uuid,id,'DRV-LOW-16-STRAIGHT-BLACK-OC-32','32','As shown','#111111',0 from public.products where slug='drive-lowers-16-straight-black-oc'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-LOW-16-STRAIGHT-BLACK-OC-34')::uuid,id,'DRV-LOW-16-STRAIGHT-BLACK-OC-34','34','As shown','#111111',0 from public.products where slug='drive-lowers-16-straight-black-oc'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-LOW-16-STRAIGHT-BLACK-OC-36')::uuid,id,'DRV-LOW-16-STRAIGHT-BLACK-OC-36','36','As shown','#111111',0 from public.products where slug='drive-lowers-16-straight-black-oc'
on conflict (sku) do nothing;
insert into public.products (id,department_id,category_id,brand,name,slug,description,base_price,compare_at_price,sku,is_featured,is_active,rating_avg,rating_count)
select md5('shop13-drive-drive-lowers-17-straight-grey-oc')::uuid,d.id,c.id,'Manjit Collections','Straight Grey Oc Lower','drive-lowers-17-straight-grey-oc','Straight Grey Oc Lower from Manjit Collections. Front and back views shown.',1199,1699,'DRV-LOW-17-STRAIGHT-GREY-OC',false,true,0,0
from public.departments d join public.categories c on c.department_id=d.id and c.slug='lowers' where d.slug='men'
on conflict (slug) do update set name=excluded.name,base_price=excluded.base_price,compare_at_price=excluded.compare_at_price,is_active=true;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1ixWhjCgc4LRkos5f6M3qDqWKgghAmSGB')::uuid,id,'https://drive.google.com/thumbnail?id=1ixWhjCgc4LRkos5f6M3qDqWKgghAmSGB&sz=w1200','Straight Grey Oc Lower front view',0,true from public.products where slug='drive-lowers-17-straight-grey-oc'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1B7TIUvfXsYrZcQdYi2wR1U8Eez6Sumpg')::uuid,id,'https://drive.google.com/thumbnail?id=1B7TIUvfXsYrZcQdYi2wR1U8Eez6Sumpg&sz=w1200','Straight Grey Oc Lower back view',1,false from public.products where slug='drive-lowers-17-straight-grey-oc'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1YsILTEGl-S70ucR_bma2zvirXlzh8L7G')::uuid,id,'https://drive.google.com/thumbnail?id=1YsILTEGl-S70ucR_bma2zvirXlzh8L7G&sz=w1200','Straight Grey Oc Lower accessories view',2,false from public.products where slug='drive-lowers-17-straight-grey-oc'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1jUhFGnBdDMoZL74QixHUwAOOiEdMQaWz')::uuid,id,'https://drive.google.com/thumbnail?id=1jUhFGnBdDMoZL74QixHUwAOOiEdMQaWz&sz=w1200','Straight Grey Oc Lower fabric view',3,false from public.products where slug='drive-lowers-17-straight-grey-oc'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1QhhA7yZCF3Nq5ed_YKAwQXLSzIBKL5QE')::uuid,id,'https://drive.google.com/thumbnail?id=1QhhA7yZCF3Nq5ed_YKAwQXLSzIBKL5QE&sz=w1200','Straight Grey Oc Lower inner view',4,false from public.products where slug='drive-lowers-17-straight-grey-oc'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1rB_SiGDkAunjFft6xxxcKCmqzwkZ0ejV')::uuid,id,'https://drive.google.com/thumbnail?id=1rB_SiGDkAunjFft6xxxcKCmqzwkZ0ejV&sz=w1200','Straight Grey Oc Lower bottom view',5,false from public.products where slug='drive-lowers-17-straight-grey-oc'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-12gRFSChZUqZ8U0tQA5CE1Z-EewQor6Uk')::uuid,id,'https://drive.google.com/thumbnail?id=12gRFSChZUqZ8U0tQA5CE1Z-EewQor6Uk&sz=w1200','Straight Grey Oc Lower waistband view',6,false from public.products where slug='drive-lowers-17-straight-grey-oc'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-LOW-17-STRAIGHT-GREY-OC-30')::uuid,id,'DRV-LOW-17-STRAIGHT-GREY-OC-30','30','As shown','#111111',0 from public.products where slug='drive-lowers-17-straight-grey-oc'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-LOW-17-STRAIGHT-GREY-OC-32')::uuid,id,'DRV-LOW-17-STRAIGHT-GREY-OC-32','32','As shown','#111111',0 from public.products where slug='drive-lowers-17-straight-grey-oc'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-LOW-17-STRAIGHT-GREY-OC-34')::uuid,id,'DRV-LOW-17-STRAIGHT-GREY-OC-34','34','As shown','#111111',0 from public.products where slug='drive-lowers-17-straight-grey-oc'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-LOW-17-STRAIGHT-GREY-OC-36')::uuid,id,'DRV-LOW-17-STRAIGHT-GREY-OC-36','36','As shown','#111111',0 from public.products where slug='drive-lowers-17-straight-grey-oc'
on conflict (sku) do nothing;
insert into public.products (id,department_id,category_id,brand,name,slug,description,base_price,compare_at_price,sku,is_featured,is_active,rating_avg,rating_count)
select md5('shop13-drive-drive-lowers-18-straight-black-polo')::uuid,d.id,c.id,'Manjit Collections','Straight Black Polo Lower','drive-lowers-18-straight-black-polo','Straight Black Polo Lower from Manjit Collections. Front and back views shown.',1199,1699,'DRV-LOW-18-STRAIGHT-BLACK-POLO',false,true,0,0
from public.departments d join public.categories c on c.department_id=d.id and c.slug='lowers' where d.slug='men'
on conflict (slug) do update set name=excluded.name,base_price=excluded.base_price,compare_at_price=excluded.compare_at_price,is_active=true;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1pCWrpH-0SHBtYdQdze1dBSVhmEM_VUG2')::uuid,id,'https://drive.google.com/thumbnail?id=1pCWrpH-0SHBtYdQdze1dBSVhmEM_VUG2&sz=w1200','Straight Black Polo Lower front view',0,true from public.products where slug='drive-lowers-18-straight-black-polo'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1wWgKDn9OKrglLMGDke1-gSJEkbmeRsg9')::uuid,id,'https://drive.google.com/thumbnail?id=1wWgKDn9OKrglLMGDke1-gSJEkbmeRsg9&sz=w1200','Straight Black Polo Lower back view',1,false from public.products where slug='drive-lowers-18-straight-black-polo'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1qK9GIbge3l9mCwa7i5LlOotJrlr840a1')::uuid,id,'https://drive.google.com/thumbnail?id=1qK9GIbge3l9mCwa7i5LlOotJrlr840a1&sz=w1200','Straight Black Polo Lower accessories view',2,false from public.products where slug='drive-lowers-18-straight-black-polo'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1WDwK67GbzTqpCBTPZcedVSFshsnqQa_-')::uuid,id,'https://drive.google.com/thumbnail?id=1WDwK67GbzTqpCBTPZcedVSFshsnqQa_-&sz=w1200','Straight Black Polo Lower fabric view',3,false from public.products where slug='drive-lowers-18-straight-black-polo'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1vPgkGkRUbHu9wCznLdSoGxRpyMDaacB-')::uuid,id,'https://drive.google.com/thumbnail?id=1vPgkGkRUbHu9wCznLdSoGxRpyMDaacB-&sz=w1200','Straight Black Polo Lower inner view',4,false from public.products where slug='drive-lowers-18-straight-black-polo'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1nt-hEfQSnu5JH6farDac18e3nOS02RUQ')::uuid,id,'https://drive.google.com/thumbnail?id=1nt-hEfQSnu5JH6farDac18e3nOS02RUQ&sz=w1200','Straight Black Polo Lower bottom view',5,false from public.products where slug='drive-lowers-18-straight-black-polo'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1r9An8pY5wLig6XWvsu0M25k7BHm55gb2')::uuid,id,'https://drive.google.com/thumbnail?id=1r9An8pY5wLig6XWvsu0M25k7BHm55gb2&sz=w1200','Straight Black Polo Lower waistband view',6,false from public.products where slug='drive-lowers-18-straight-black-polo'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-LOW-18-STRAIGHT-BLACK-POLO-30')::uuid,id,'DRV-LOW-18-STRAIGHT-BLACK-POLO-30','30','As shown','#111111',0 from public.products where slug='drive-lowers-18-straight-black-polo'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-LOW-18-STRAIGHT-BLACK-POLO-32')::uuid,id,'DRV-LOW-18-STRAIGHT-BLACK-POLO-32','32','As shown','#111111',0 from public.products where slug='drive-lowers-18-straight-black-polo'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-LOW-18-STRAIGHT-BLACK-POLO-34')::uuid,id,'DRV-LOW-18-STRAIGHT-BLACK-POLO-34','34','As shown','#111111',0 from public.products where slug='drive-lowers-18-straight-black-polo'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-LOW-18-STRAIGHT-BLACK-POLO-36')::uuid,id,'DRV-LOW-18-STRAIGHT-BLACK-POLO-36','36','As shown','#111111',0 from public.products where slug='drive-lowers-18-straight-black-polo'
on conflict (sku) do nothing;
insert into public.products (id,department_id,category_id,brand,name,slug,description,base_price,compare_at_price,sku,is_featured,is_active,rating_avg,rating_count)
select md5('shop13-drive-drive-lowers-19-straight-grey-polo')::uuid,d.id,c.id,'Manjit Collections','Straight Grey Polo Lower','drive-lowers-19-straight-grey-polo','Straight Grey Polo Lower from Manjit Collections. Front and back views shown.',1199,1699,'DRV-LOW-19-STRAIGHT-GREY-POLO',false,true,0,0
from public.departments d join public.categories c on c.department_id=d.id and c.slug='lowers' where d.slug='men'
on conflict (slug) do update set name=excluded.name,base_price=excluded.base_price,compare_at_price=excluded.compare_at_price,is_active=true;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1_hHX5vLufjOQ7AIy8m3rBL53nzfjWaAy')::uuid,id,'https://drive.google.com/thumbnail?id=1_hHX5vLufjOQ7AIy8m3rBL53nzfjWaAy&sz=w1200','Straight Grey Polo Lower front view',0,true from public.products where slug='drive-lowers-19-straight-grey-polo'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1YhtzrPxvpxmEgeGFv8yXHlJnSMGTuAd-')::uuid,id,'https://drive.google.com/thumbnail?id=1YhtzrPxvpxmEgeGFv8yXHlJnSMGTuAd-&sz=w1200','Straight Grey Polo Lower back view',1,false from public.products where slug='drive-lowers-19-straight-grey-polo'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-133ge7evl-zO2X_OjtVcS6kinBCMttZo4')::uuid,id,'https://drive.google.com/thumbnail?id=133ge7evl-zO2X_OjtVcS6kinBCMttZo4&sz=w1200','Straight Grey Polo Lower accessories view',2,false from public.products where slug='drive-lowers-19-straight-grey-polo'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1EEHqgkhpSVoQFUxPGv70QIvqIsNe8jtM')::uuid,id,'https://drive.google.com/thumbnail?id=1EEHqgkhpSVoQFUxPGv70QIvqIsNe8jtM&sz=w1200','Straight Grey Polo Lower fabric view',3,false from public.products where slug='drive-lowers-19-straight-grey-polo'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1_NEJWCDBGObF5OON-AHbIiBPT3Lw-Bz7')::uuid,id,'https://drive.google.com/thumbnail?id=1_NEJWCDBGObF5OON-AHbIiBPT3Lw-Bz7&sz=w1200','Straight Grey Polo Lower inner view',4,false from public.products where slug='drive-lowers-19-straight-grey-polo'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1Tjn1CuX9S12W42PJr1kWZFJLweG5UYOD')::uuid,id,'https://drive.google.com/thumbnail?id=1Tjn1CuX9S12W42PJr1kWZFJLweG5UYOD&sz=w1200','Straight Grey Polo Lower bottom view',5,false from public.products where slug='drive-lowers-19-straight-grey-polo'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1U_MKgWwQoP08n03-4GfHVTgPpxUXSbXX')::uuid,id,'https://drive.google.com/thumbnail?id=1U_MKgWwQoP08n03-4GfHVTgPpxUXSbXX&sz=w1200','Straight Grey Polo Lower waistband view',6,false from public.products where slug='drive-lowers-19-straight-grey-polo'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-LOW-19-STRAIGHT-GREY-POLO-30')::uuid,id,'DRV-LOW-19-STRAIGHT-GREY-POLO-30','30','As shown','#111111',0 from public.products where slug='drive-lowers-19-straight-grey-polo'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-LOW-19-STRAIGHT-GREY-POLO-32')::uuid,id,'DRV-LOW-19-STRAIGHT-GREY-POLO-32','32','As shown','#111111',0 from public.products where slug='drive-lowers-19-straight-grey-polo'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-LOW-19-STRAIGHT-GREY-POLO-34')::uuid,id,'DRV-LOW-19-STRAIGHT-GREY-POLO-34','34','As shown','#111111',0 from public.products where slug='drive-lowers-19-straight-grey-polo'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-LOW-19-STRAIGHT-GREY-POLO-36')::uuid,id,'DRV-LOW-19-STRAIGHT-GREY-POLO-36','36','As shown','#111111',0 from public.products where slug='drive-lowers-19-straight-grey-polo'
on conflict (sku) do nothing;
insert into public.products (id,department_id,category_id,brand,name,slug,description,base_price,compare_at_price,sku,is_featured,is_active,rating_avg,rating_count)
select md5('shop13-drive-drive-lowers-20-straight-black-columbia')::uuid,d.id,c.id,'Manjit Collections','Straight Black Columbia Lower','drive-lowers-20-straight-black-columbia','Straight Black Columbia Lower from Manjit Collections. Front and back views shown.',1199,1699,'DRV-LOW-20-STRAIGHT-BLACK-COLUMBIA',false,true,0,0
from public.departments d join public.categories c on c.department_id=d.id and c.slug='lowers' where d.slug='men'
on conflict (slug) do update set name=excluded.name,base_price=excluded.base_price,compare_at_price=excluded.compare_at_price,is_active=true;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-14yHxUFbgsXmfPgOKzgiJaD9PLpaJRbgo')::uuid,id,'https://drive.google.com/thumbnail?id=14yHxUFbgsXmfPgOKzgiJaD9PLpaJRbgo&sz=w1200','Straight Black Columbia Lower front view',0,true from public.products where slug='drive-lowers-20-straight-black-columbia'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-11LttT670O39sBPU7QXe6RyzFhxPYz582')::uuid,id,'https://drive.google.com/thumbnail?id=11LttT670O39sBPU7QXe6RyzFhxPYz582&sz=w1200','Straight Black Columbia Lower back view',1,false from public.products where slug='drive-lowers-20-straight-black-columbia'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1IJ97ybIAZEn1qgmlmXix7OIOwzAtAeNB')::uuid,id,'https://drive.google.com/thumbnail?id=1IJ97ybIAZEn1qgmlmXix7OIOwzAtAeNB&sz=w1200','Straight Black Columbia Lower accessories view',2,false from public.products where slug='drive-lowers-20-straight-black-columbia'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1hQpBGaF8m7yhNfBC70hh2ayjgHmdOUhb')::uuid,id,'https://drive.google.com/thumbnail?id=1hQpBGaF8m7yhNfBC70hh2ayjgHmdOUhb&sz=w1200','Straight Black Columbia Lower fabric view',3,false from public.products where slug='drive-lowers-20-straight-black-columbia'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1gw4rvzYt925dKRMBHLe6Hc51gIYvknWE')::uuid,id,'https://drive.google.com/thumbnail?id=1gw4rvzYt925dKRMBHLe6Hc51gIYvknWE&sz=w1200','Straight Black Columbia Lower inner view',4,false from public.products where slug='drive-lowers-20-straight-black-columbia'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1AjHAkXhZNFibExUXabiSeMfypuXyW6Kn')::uuid,id,'https://drive.google.com/thumbnail?id=1AjHAkXhZNFibExUXabiSeMfypuXyW6Kn&sz=w1200','Straight Black Columbia Lower bottom view',5,false from public.products where slug='drive-lowers-20-straight-black-columbia'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-134dHtAXmrzTLOo2QInBRn1aTXruvHvFd')::uuid,id,'https://drive.google.com/thumbnail?id=134dHtAXmrzTLOo2QInBRn1aTXruvHvFd&sz=w1200','Straight Black Columbia Lower waistband view',6,false from public.products where slug='drive-lowers-20-straight-black-columbia'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-LOW-20-STRAIGHT-BLACK-COLUMBIA-30')::uuid,id,'DRV-LOW-20-STRAIGHT-BLACK-COLUMBIA-30','30','As shown','#111111',0 from public.products where slug='drive-lowers-20-straight-black-columbia'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-LOW-20-STRAIGHT-BLACK-COLUMBIA-32')::uuid,id,'DRV-LOW-20-STRAIGHT-BLACK-COLUMBIA-32','32','As shown','#111111',0 from public.products where slug='drive-lowers-20-straight-black-columbia'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-LOW-20-STRAIGHT-BLACK-COLUMBIA-34')::uuid,id,'DRV-LOW-20-STRAIGHT-BLACK-COLUMBIA-34','34','As shown','#111111',0 from public.products where slug='drive-lowers-20-straight-black-columbia'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-LOW-20-STRAIGHT-BLACK-COLUMBIA-36')::uuid,id,'DRV-LOW-20-STRAIGHT-BLACK-COLUMBIA-36','36','As shown','#111111',0 from public.products where slug='drive-lowers-20-straight-black-columbia'
on conflict (sku) do nothing;
insert into public.products (id,department_id,category_id,brand,name,slug,description,base_price,compare_at_price,sku,is_featured,is_active,rating_avg,rating_count)
select md5('shop13-drive-drive-lowers-21-straight-grey-columbia')::uuid,d.id,c.id,'Manjit Collections','Straight Grey Columbia Lower','drive-lowers-21-straight-grey-columbia','Straight Grey Columbia Lower from Manjit Collections. Front and back views shown.',1199,1699,'DRV-LOW-21-STRAIGHT-GREY-COLUMBIA',false,true,0,0
from public.departments d join public.categories c on c.department_id=d.id and c.slug='lowers' where d.slug='men'
on conflict (slug) do update set name=excluded.name,base_price=excluded.base_price,compare_at_price=excluded.compare_at_price,is_active=true;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1BYsAtBiEK391n7Cg8x5b5iHQ7asYuklY')::uuid,id,'https://drive.google.com/thumbnail?id=1BYsAtBiEK391n7Cg8x5b5iHQ7asYuklY&sz=w1200','Straight Grey Columbia Lower front view',0,true from public.products where slug='drive-lowers-21-straight-grey-columbia'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1A9CH5Qco46RqeLFFfuPJ3GBHOnLZcYgO')::uuid,id,'https://drive.google.com/thumbnail?id=1A9CH5Qco46RqeLFFfuPJ3GBHOnLZcYgO&sz=w1200','Straight Grey Columbia Lower back view',1,false from public.products where slug='drive-lowers-21-straight-grey-columbia'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1WCBLxmUzisi-R4gzHzsFMT6L7UBVSiuv')::uuid,id,'https://drive.google.com/thumbnail?id=1WCBLxmUzisi-R4gzHzsFMT6L7UBVSiuv&sz=w1200','Straight Grey Columbia Lower accessories view',2,false from public.products where slug='drive-lowers-21-straight-grey-columbia'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-14rPqN7fXfIq5q8jXzSEaUpBBEhuLOlCi')::uuid,id,'https://drive.google.com/thumbnail?id=14rPqN7fXfIq5q8jXzSEaUpBBEhuLOlCi&sz=w1200','Straight Grey Columbia Lower fabric view',3,false from public.products where slug='drive-lowers-21-straight-grey-columbia'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1nascfibzMOfaBa00evrV51U5HIfg15UX')::uuid,id,'https://drive.google.com/thumbnail?id=1nascfibzMOfaBa00evrV51U5HIfg15UX&sz=w1200','Straight Grey Columbia Lower inner view',4,false from public.products where slug='drive-lowers-21-straight-grey-columbia'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1HhkbEsk2TBUhbF-Hb9KbYRmPDBUh928Y')::uuid,id,'https://drive.google.com/thumbnail?id=1HhkbEsk2TBUhbF-Hb9KbYRmPDBUh928Y&sz=w1200','Straight Grey Columbia Lower bottom view',5,false from public.products where slug='drive-lowers-21-straight-grey-columbia'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1fmPHaoUi1TmhFY1pY_k6SAh7JyyVrLdO')::uuid,id,'https://drive.google.com/thumbnail?id=1fmPHaoUi1TmhFY1pY_k6SAh7JyyVrLdO&sz=w1200','Straight Grey Columbia Lower waistband view',6,false from public.products where slug='drive-lowers-21-straight-grey-columbia'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-LOW-21-STRAIGHT-GREY-COLUMBIA-30')::uuid,id,'DRV-LOW-21-STRAIGHT-GREY-COLUMBIA-30','30','As shown','#111111',0 from public.products where slug='drive-lowers-21-straight-grey-columbia'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-LOW-21-STRAIGHT-GREY-COLUMBIA-32')::uuid,id,'DRV-LOW-21-STRAIGHT-GREY-COLUMBIA-32','32','As shown','#111111',0 from public.products where slug='drive-lowers-21-straight-grey-columbia'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-LOW-21-STRAIGHT-GREY-COLUMBIA-34')::uuid,id,'DRV-LOW-21-STRAIGHT-GREY-COLUMBIA-34','34','As shown','#111111',0 from public.products where slug='drive-lowers-21-straight-grey-columbia'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-LOW-21-STRAIGHT-GREY-COLUMBIA-36')::uuid,id,'DRV-LOW-21-STRAIGHT-GREY-COLUMBIA-36','36','As shown','#111111',0 from public.products where slug='drive-lowers-21-straight-grey-columbia'
on conflict (sku) do nothing;
insert into public.products (id,department_id,category_id,brand,name,slug,description,base_price,compare_at_price,sku,is_featured,is_active,rating_avg,rating_count)
select md5('shop13-drive-drive-jeans-01-bootcut-light-faded')::uuid,d.id,c.id,'Manjit Collections','Bootcut Light Faded Jeans','drive-jeans-01-bootcut-light-faded','Bootcut Light Faded Jeans from Manjit Collections. Front and back views shown.',1499,2199,'DRV-JEA-01-BOOTCUT-LIGHT-FADED',false,true,0,0
from public.departments d join public.categories c on c.department_id=d.id and c.slug='jeans' where d.slug='men'
on conflict (slug) do update set name=excluded.name,base_price=excluded.base_price,compare_at_price=excluded.compare_at_price,is_active=true;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1mrbp9N4ZpSVQyal3Oippz8qF_5Nu73yj')::uuid,id,'https://drive.google.com/thumbnail?id=1mrbp9N4ZpSVQyal3Oippz8qF_5Nu73yj&sz=w1200','Bootcut Light Faded Jeans front view',0,true from public.products where slug='drive-jeans-01-bootcut-light-faded'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1LCh8cJNwVAvK8yEzituI2hdJerxuZZbB')::uuid,id,'https://drive.google.com/thumbnail?id=1LCh8cJNwVAvK8yEzituI2hdJerxuZZbB&sz=w1200','Bootcut Light Faded Jeans back view',1,false from public.products where slug='drive-jeans-01-bootcut-light-faded'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1oX0DUoQAw5hLEjV6nEG0WBI_XlDQYA_R')::uuid,id,'https://drive.google.com/thumbnail?id=1oX0DUoQAw5hLEjV6nEG0WBI_XlDQYA_R&sz=w1200','Bootcut Light Faded Jeans accessories view',2,false from public.products where slug='drive-jeans-01-bootcut-light-faded'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1FQ3NW0Om2mPtZnJH2pmpmq0GBSQy3c0s')::uuid,id,'https://drive.google.com/thumbnail?id=1FQ3NW0Om2mPtZnJH2pmpmq0GBSQy3c0s&sz=w1200','Bootcut Light Faded Jeans fabric view',3,false from public.products where slug='drive-jeans-01-bootcut-light-faded'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1GOZj703Rwy56KoN_jydELzf04ZV8luUh')::uuid,id,'https://drive.google.com/thumbnail?id=1GOZj703Rwy56KoN_jydELzf04ZV8luUh&sz=w1200','Bootcut Light Faded Jeans inner view',4,false from public.products where slug='drive-jeans-01-bootcut-light-faded'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1pWxccyUwXbaqzb5aZ6iH02s2A1_TIAHi')::uuid,id,'https://drive.google.com/thumbnail?id=1pWxccyUwXbaqzb5aZ6iH02s2A1_TIAHi&sz=w1200','Bootcut Light Faded Jeans bottom view',5,false from public.products where slug='drive-jeans-01-bootcut-light-faded'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-179Q9OW3UeH_I5Qn9mmwAkpUCoS-UOKky')::uuid,id,'https://drive.google.com/thumbnail?id=179Q9OW3UeH_I5Qn9mmwAkpUCoS-UOKky&sz=w1200','Bootcut Light Faded Jeans waistband view',6,false from public.products where slug='drive-jeans-01-bootcut-light-faded'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-JEA-01-BOOTCUT-LIGHT-FADED-30')::uuid,id,'DRV-JEA-01-BOOTCUT-LIGHT-FADED-30','30','As shown','#111111',0 from public.products where slug='drive-jeans-01-bootcut-light-faded'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-JEA-01-BOOTCUT-LIGHT-FADED-32')::uuid,id,'DRV-JEA-01-BOOTCUT-LIGHT-FADED-32','32','As shown','#111111',0 from public.products where slug='drive-jeans-01-bootcut-light-faded'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-JEA-01-BOOTCUT-LIGHT-FADED-34')::uuid,id,'DRV-JEA-01-BOOTCUT-LIGHT-FADED-34','34','As shown','#111111',0 from public.products where slug='drive-jeans-01-bootcut-light-faded'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-JEA-01-BOOTCUT-LIGHT-FADED-36')::uuid,id,'DRV-JEA-01-BOOTCUT-LIGHT-FADED-36','36','As shown','#111111',0 from public.products where slug='drive-jeans-01-bootcut-light-faded'
on conflict (sku) do nothing;
insert into public.products (id,department_id,category_id,brand,name,slug,description,base_price,compare_at_price,sku,is_featured,is_active,rating_avg,rating_count)
select md5('shop13-drive-drive-jeans-02-bootcut-dark-indigo')::uuid,d.id,c.id,'Manjit Collections','Bootcut Dark Indigo Jeans','drive-jeans-02-bootcut-dark-indigo','Bootcut Dark Indigo Jeans from Manjit Collections. Front and back views shown.',1499,2199,'DRV-JEA-02-BOOTCUT-DARK-INDIGO',false,true,0,0
from public.departments d join public.categories c on c.department_id=d.id and c.slug='jeans' where d.slug='men'
on conflict (slug) do update set name=excluded.name,base_price=excluded.base_price,compare_at_price=excluded.compare_at_price,is_active=true;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1K-Nk38r_FMSElperwUSVwYtltEHljbV0')::uuid,id,'https://drive.google.com/thumbnail?id=1K-Nk38r_FMSElperwUSVwYtltEHljbV0&sz=w1200','Bootcut Dark Indigo Jeans front view',0,true from public.products where slug='drive-jeans-02-bootcut-dark-indigo'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1_exJm0wCvV5Vbg9DaURtdSt7UG2DJ-T4')::uuid,id,'https://drive.google.com/thumbnail?id=1_exJm0wCvV5Vbg9DaURtdSt7UG2DJ-T4&sz=w1200','Bootcut Dark Indigo Jeans back view',1,false from public.products where slug='drive-jeans-02-bootcut-dark-indigo'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1SoZXYM7daRNWscr7e0zF10eg1Y0IivPv')::uuid,id,'https://drive.google.com/thumbnail?id=1SoZXYM7daRNWscr7e0zF10eg1Y0IivPv&sz=w1200','Bootcut Dark Indigo Jeans accessories view',2,false from public.products where slug='drive-jeans-02-bootcut-dark-indigo'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-14D156B0tWjHflYy8NzvpriZClCnOn0DR')::uuid,id,'https://drive.google.com/thumbnail?id=14D156B0tWjHflYy8NzvpriZClCnOn0DR&sz=w1200','Bootcut Dark Indigo Jeans fabric view',3,false from public.products where slug='drive-jeans-02-bootcut-dark-indigo'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1dXypTEXnJ-EE4wM8KbA73r6cHDxpS8KD')::uuid,id,'https://drive.google.com/thumbnail?id=1dXypTEXnJ-EE4wM8KbA73r6cHDxpS8KD&sz=w1200','Bootcut Dark Indigo Jeans inner view',4,false from public.products where slug='drive-jeans-02-bootcut-dark-indigo'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1hsnNIfxhhTPwJ9cm6aEMtofelRptWIeL')::uuid,id,'https://drive.google.com/thumbnail?id=1hsnNIfxhhTPwJ9cm6aEMtofelRptWIeL&sz=w1200','Bootcut Dark Indigo Jeans bottom view',5,false from public.products where slug='drive-jeans-02-bootcut-dark-indigo'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1FsgSpDOs0r4rwszWKY78IiBIlgt2It0-')::uuid,id,'https://drive.google.com/thumbnail?id=1FsgSpDOs0r4rwszWKY78IiBIlgt2It0-&sz=w1200','Bootcut Dark Indigo Jeans waistband view',6,false from public.products where slug='drive-jeans-02-bootcut-dark-indigo'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-JEA-02-BOOTCUT-DARK-INDIGO-30')::uuid,id,'DRV-JEA-02-BOOTCUT-DARK-INDIGO-30','30','As shown','#111111',0 from public.products where slug='drive-jeans-02-bootcut-dark-indigo'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-JEA-02-BOOTCUT-DARK-INDIGO-32')::uuid,id,'DRV-JEA-02-BOOTCUT-DARK-INDIGO-32','32','As shown','#111111',0 from public.products where slug='drive-jeans-02-bootcut-dark-indigo'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-JEA-02-BOOTCUT-DARK-INDIGO-34')::uuid,id,'DRV-JEA-02-BOOTCUT-DARK-INDIGO-34','34','As shown','#111111',0 from public.products where slug='drive-jeans-02-bootcut-dark-indigo'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-JEA-02-BOOTCUT-DARK-INDIGO-36')::uuid,id,'DRV-JEA-02-BOOTCUT-DARK-INDIGO-36','36','As shown','#111111',0 from public.products where slug='drive-jeans-02-bootcut-dark-indigo'
on conflict (sku) do nothing;
insert into public.products (id,department_id,category_id,brand,name,slug,description,base_price,compare_at_price,sku,is_featured,is_active,rating_avg,rating_count)
select md5('shop13-drive-drive-jeans-03-bootcut-mid-blue')::uuid,d.id,c.id,'Manjit Collections','Bootcut Mid Blue Jeans','drive-jeans-03-bootcut-mid-blue','Bootcut Mid Blue Jeans from Manjit Collections. Front and back views shown.',1499,2199,'DRV-JEA-03-BOOTCUT-MID-BLUE',false,true,0,0
from public.departments d join public.categories c on c.department_id=d.id and c.slug='jeans' where d.slug='men'
on conflict (slug) do update set name=excluded.name,base_price=excluded.base_price,compare_at_price=excluded.compare_at_price,is_active=true;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1pH7nhyYzR18MocFRGsWodudmw8Ge6BXY')::uuid,id,'https://drive.google.com/thumbnail?id=1pH7nhyYzR18MocFRGsWodudmw8Ge6BXY&sz=w1200','Bootcut Mid Blue Jeans front view',0,true from public.products where slug='drive-jeans-03-bootcut-mid-blue'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-10iKBZlmIHW1ncuJgy2yJnENbVkzaeOf0')::uuid,id,'https://drive.google.com/thumbnail?id=10iKBZlmIHW1ncuJgy2yJnENbVkzaeOf0&sz=w1200','Bootcut Mid Blue Jeans back view',1,false from public.products where slug='drive-jeans-03-bootcut-mid-blue'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1l-qYAkM_AkkweUJEpRFjFiyO4JZpZaDl')::uuid,id,'https://drive.google.com/thumbnail?id=1l-qYAkM_AkkweUJEpRFjFiyO4JZpZaDl&sz=w1200','Bootcut Mid Blue Jeans accessories view',2,false from public.products where slug='drive-jeans-03-bootcut-mid-blue'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1PpYUXUju3t7sNGjuVdB-lLCk9-XJNnmt')::uuid,id,'https://drive.google.com/thumbnail?id=1PpYUXUju3t7sNGjuVdB-lLCk9-XJNnmt&sz=w1200','Bootcut Mid Blue Jeans fabric view',3,false from public.products where slug='drive-jeans-03-bootcut-mid-blue'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1obKjyZcwkDjJdYU3mKWMCP_6FAR0bkqV')::uuid,id,'https://drive.google.com/thumbnail?id=1obKjyZcwkDjJdYU3mKWMCP_6FAR0bkqV&sz=w1200','Bootcut Mid Blue Jeans inner view',4,false from public.products where slug='drive-jeans-03-bootcut-mid-blue'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1m4TduaOVpqp9AsYvXfmqHw-_28F-Tejq')::uuid,id,'https://drive.google.com/thumbnail?id=1m4TduaOVpqp9AsYvXfmqHw-_28F-Tejq&sz=w1200','Bootcut Mid Blue Jeans bottom view',5,false from public.products where slug='drive-jeans-03-bootcut-mid-blue'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1wPWDEZwvCzPn0p_ufz2Z2SDMriRelrN3')::uuid,id,'https://drive.google.com/thumbnail?id=1wPWDEZwvCzPn0p_ufz2Z2SDMriRelrN3&sz=w1200','Bootcut Mid Blue Jeans waistband view',6,false from public.products where slug='drive-jeans-03-bootcut-mid-blue'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-JEA-03-BOOTCUT-MID-BLUE-30')::uuid,id,'DRV-JEA-03-BOOTCUT-MID-BLUE-30','30','As shown','#111111',0 from public.products where slug='drive-jeans-03-bootcut-mid-blue'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-JEA-03-BOOTCUT-MID-BLUE-32')::uuid,id,'DRV-JEA-03-BOOTCUT-MID-BLUE-32','32','As shown','#111111',0 from public.products where slug='drive-jeans-03-bootcut-mid-blue'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-JEA-03-BOOTCUT-MID-BLUE-34')::uuid,id,'DRV-JEA-03-BOOTCUT-MID-BLUE-34','34','As shown','#111111',0 from public.products where slug='drive-jeans-03-bootcut-mid-blue'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-JEA-03-BOOTCUT-MID-BLUE-36')::uuid,id,'DRV-JEA-03-BOOTCUT-MID-BLUE-36','36','As shown','#111111',0 from public.products where slug='drive-jeans-03-bootcut-mid-blue'
on conflict (sku) do nothing;
insert into public.products (id,department_id,category_id,brand,name,slug,description,base_price,compare_at_price,sku,is_featured,is_active,rating_avg,rating_count)
select md5('shop13-drive-drive-jeans-04-bootcut-light-blue')::uuid,d.id,c.id,'Manjit Collections','Bootcut Light Blue Jeans','drive-jeans-04-bootcut-light-blue','Bootcut Light Blue Jeans from Manjit Collections. Front and back views shown.',1499,2199,'DRV-JEA-04-BOOTCUT-LIGHT-BLUE',false,true,0,0
from public.departments d join public.categories c on c.department_id=d.id and c.slug='jeans' where d.slug='men'
on conflict (slug) do update set name=excluded.name,base_price=excluded.base_price,compare_at_price=excluded.compare_at_price,is_active=true;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1Q7SYqoi_gpG0sgMbSRHN2m-aHcbbxnoM')::uuid,id,'https://drive.google.com/thumbnail?id=1Q7SYqoi_gpG0sgMbSRHN2m-aHcbbxnoM&sz=w1200','Bootcut Light Blue Jeans front view',0,true from public.products where slug='drive-jeans-04-bootcut-light-blue'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1Dt_0HztH0AVahM0z_vyDgTHK6tG6i4lg')::uuid,id,'https://drive.google.com/thumbnail?id=1Dt_0HztH0AVahM0z_vyDgTHK6tG6i4lg&sz=w1200','Bootcut Light Blue Jeans back view',1,false from public.products where slug='drive-jeans-04-bootcut-light-blue'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-12J-fV7YKZyVPh97LS_qffFPlMKEwFCL4')::uuid,id,'https://drive.google.com/thumbnail?id=12J-fV7YKZyVPh97LS_qffFPlMKEwFCL4&sz=w1200','Bootcut Light Blue Jeans accessories view',2,false from public.products where slug='drive-jeans-04-bootcut-light-blue'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1NsqU9OqKQsrv-7rgS_CLoALTr_xBd2iC')::uuid,id,'https://drive.google.com/thumbnail?id=1NsqU9OqKQsrv-7rgS_CLoALTr_xBd2iC&sz=w1200','Bootcut Light Blue Jeans fabric view',3,false from public.products where slug='drive-jeans-04-bootcut-light-blue'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1Wue4xLtG5v80BYjlSBiXZVK4ic8WrxIy')::uuid,id,'https://drive.google.com/thumbnail?id=1Wue4xLtG5v80BYjlSBiXZVK4ic8WrxIy&sz=w1200','Bootcut Light Blue Jeans inner view',4,false from public.products where slug='drive-jeans-04-bootcut-light-blue'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1GHCW4R24hFcprYiLb6wB315NQ-bosWyo')::uuid,id,'https://drive.google.com/thumbnail?id=1GHCW4R24hFcprYiLb6wB315NQ-bosWyo&sz=w1200','Bootcut Light Blue Jeans bottom view',5,false from public.products where slug='drive-jeans-04-bootcut-light-blue'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1sLJoIUXrRg8e2GsPTsRAok3WfUjcYior')::uuid,id,'https://drive.google.com/thumbnail?id=1sLJoIUXrRg8e2GsPTsRAok3WfUjcYior&sz=w1200','Bootcut Light Blue Jeans waistband view',6,false from public.products where slug='drive-jeans-04-bootcut-light-blue'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-JEA-04-BOOTCUT-LIGHT-BLUE-30')::uuid,id,'DRV-JEA-04-BOOTCUT-LIGHT-BLUE-30','30','As shown','#111111',0 from public.products where slug='drive-jeans-04-bootcut-light-blue'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-JEA-04-BOOTCUT-LIGHT-BLUE-32')::uuid,id,'DRV-JEA-04-BOOTCUT-LIGHT-BLUE-32','32','As shown','#111111',0 from public.products where slug='drive-jeans-04-bootcut-light-blue'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-JEA-04-BOOTCUT-LIGHT-BLUE-34')::uuid,id,'DRV-JEA-04-BOOTCUT-LIGHT-BLUE-34','34','As shown','#111111',0 from public.products where slug='drive-jeans-04-bootcut-light-blue'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-JEA-04-BOOTCUT-LIGHT-BLUE-36')::uuid,id,'DRV-JEA-04-BOOTCUT-LIGHT-BLUE-36','36','As shown','#111111',0 from public.products where slug='drive-jeans-04-bootcut-light-blue'
on conflict (sku) do nothing;
insert into public.inventory (id,variant_id,quantity,reserved,low_stock_threshold)
select md5('shop13-drive-inv-'||pv.sku)::uuid,pv.id,20,0,5 from public.product_variants pv where pv.sku like 'DRV-%'
on conflict (variant_id) do nothing;
commit;
