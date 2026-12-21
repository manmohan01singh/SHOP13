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
