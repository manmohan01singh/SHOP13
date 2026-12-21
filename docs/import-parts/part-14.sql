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
