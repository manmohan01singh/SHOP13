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
