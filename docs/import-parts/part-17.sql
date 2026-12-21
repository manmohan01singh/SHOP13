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
