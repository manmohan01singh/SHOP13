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
