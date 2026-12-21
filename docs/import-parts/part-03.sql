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
