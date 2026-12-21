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
