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
