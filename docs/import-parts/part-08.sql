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
