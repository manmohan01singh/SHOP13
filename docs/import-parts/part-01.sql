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
