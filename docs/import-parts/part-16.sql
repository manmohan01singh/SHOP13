select md5('shop13-drive-img-1I6IQ63Fy6WdKNYgJRCZ0MAZ3xtYXyJ19')::uuid,id,'https://drive.google.com/thumbnail?id=1I6IQ63Fy6WdKNYgJRCZ0MAZ3xtYXyJ19&sz=w1200','Bootcut Black Nike Bottom Flare Hem Lower back view',2,false from public.products where slug='drive-lowers-12-bootcut-black-nike-bottom-flare-hem'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1mvRJGuMsOGBh597lC_EiyncH0JnJOS5t')::uuid,id,'https://drive.google.com/thumbnail?id=1mvRJGuMsOGBh597lC_EiyncH0JnJOS5t&sz=w1200','Bootcut Black Nike Bottom Flare Hem Lower accessories view',3,false from public.products where slug='drive-lowers-12-bootcut-black-nike-bottom-flare-hem'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1U-ZNrjrNctsFw_3ImJM_HLluv8ZCTMSU')::uuid,id,'https://drive.google.com/thumbnail?id=1U-ZNrjrNctsFw_3ImJM_HLluv8ZCTMSU&sz=w1200','Bootcut Black Nike Bottom Flare Hem Lower fabric view',4,false from public.products where slug='drive-lowers-12-bootcut-black-nike-bottom-flare-hem'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1LX9wZ9vTKX5RdEbv8RC1bi63IT8ooJ0E')::uuid,id,'https://drive.google.com/thumbnail?id=1LX9wZ9vTKX5RdEbv8RC1bi63IT8ooJ0E&sz=w1200','Bootcut Black Nike Bottom Flare Hem Lower inner view',5,false from public.products where slug='drive-lowers-12-bootcut-black-nike-bottom-flare-hem'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1IBD4N5SOQGWMld_WglGFF4wzkIXBSfpG')::uuid,id,'https://drive.google.com/thumbnail?id=1IBD4N5SOQGWMld_WglGFF4wzkIXBSfpG&sz=w1200','Bootcut Black Nike Bottom Flare Hem Lower bottom view',6,false from public.products where slug='drive-lowers-12-bootcut-black-nike-bottom-flare-hem'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1k_Vvy13NmMtqk3hgrVQpDwmPIKKvog7l')::uuid,id,'https://drive.google.com/thumbnail?id=1k_Vvy13NmMtqk3hgrVQpDwmPIKKvog7l&sz=w1200','Bootcut Black Nike Bottom Flare Hem Lower waistband view',7,false from public.products where slug='drive-lowers-12-bootcut-black-nike-bottom-flare-hem'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-LOW-12-BOOTCUT-BLACK-NIKE-BOTTOM-FLARE-HEM-30')::uuid,id,'DRV-LOW-12-BOOTCUT-BLACK-NIKE-BOTTOM-FLARE-HEM-30','30','As shown','#111111',0 from public.products where slug='drive-lowers-12-bootcut-black-nike-bottom-flare-hem'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-LOW-12-BOOTCUT-BLACK-NIKE-BOTTOM-FLARE-HEM-32')::uuid,id,'DRV-LOW-12-BOOTCUT-BLACK-NIKE-BOTTOM-FLARE-HEM-32','32','As shown','#111111',0 from public.products where slug='drive-lowers-12-bootcut-black-nike-bottom-flare-hem'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-LOW-12-BOOTCUT-BLACK-NIKE-BOTTOM-FLARE-HEM-34')::uuid,id,'DRV-LOW-12-BOOTCUT-BLACK-NIKE-BOTTOM-FLARE-HEM-34','34','As shown','#111111',0 from public.products where slug='drive-lowers-12-bootcut-black-nike-bottom-flare-hem'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-LOW-12-BOOTCUT-BLACK-NIKE-BOTTOM-FLARE-HEM-36')::uuid,id,'DRV-LOW-12-BOOTCUT-BLACK-NIKE-BOTTOM-FLARE-HEM-36','36','As shown','#111111',0 from public.products where slug='drive-lowers-12-bootcut-black-nike-bottom-flare-hem'
on conflict (sku) do nothing;
insert into public.products (id,department_id,category_id,brand,name,slug,description,base_price,compare_at_price,sku,is_featured,is_active,rating_avg,rating_count)
select md5('shop13-drive-drive-lowers-13-bootcut-black-gymshark-bottom-flare-hem')::uuid,d.id,c.id,'Manjit Collections','Bootcut Black Gymshark Bottom Flare Hem Lower','drive-lowers-13-bootcut-black-gymshark-bottom-flare-hem','Bootcut Black Gymshark Bottom Flare Hem Lower from Manjit Collections. Front and back views shown.',1199,1699,'DRV-LOW-13-BOOTCUT-BLACK-GYMSHARK-BOTTOM-FLARE-HEM',false,true,0,0
from public.departments d join public.categories c on c.department_id=d.id and c.slug='lowers' where d.slug='men'
on conflict (slug) do update set name=excluded.name,base_price=excluded.base_price,compare_at_price=excluded.compare_at_price,is_active=true;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1fxK6Qv2sgD532P9280QrhklEc6QGn9Tq')::uuid,id,'https://drive.google.com/thumbnail?id=1fxK6Qv2sgD532P9280QrhklEc6QGn9Tq&sz=w1200','Bootcut Black Gymshark Bottom Flare Hem Lower front view',0,true from public.products where slug='drive-lowers-13-bootcut-black-gymshark-bottom-flare-hem'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1zlSJkUS8EqjAOCoGIckeIB0PU_btxeVA')::uuid,id,'https://drive.google.com/thumbnail?id=1zlSJkUS8EqjAOCoGIckeIB0PU_btxeVA&sz=w1200','Bootcut Black Gymshark Bottom Flare Hem Lower front view',1,false from public.products where slug='drive-lowers-13-bootcut-black-gymshark-bottom-flare-hem'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1tkXE26NhFZTKpNWWceB-iRP_rmP9Uy1J')::uuid,id,'https://drive.google.com/thumbnail?id=1tkXE26NhFZTKpNWWceB-iRP_rmP9Uy1J&sz=w1200','Bootcut Black Gymshark Bottom Flare Hem Lower front view',2,false from public.products where slug='drive-lowers-13-bootcut-black-gymshark-bottom-flare-hem'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1zxzahjB8cbaZMJk_YpyeA4gCajxrs4qv')::uuid,id,'https://drive.google.com/thumbnail?id=1zxzahjB8cbaZMJk_YpyeA4gCajxrs4qv&sz=w1200','Bootcut Black Gymshark Bottom Flare Hem Lower back view',3,false from public.products where slug='drive-lowers-13-bootcut-black-gymshark-bottom-flare-hem'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1_oV5VNiUuloXG7vjAoIwqC78Zwj16_5u')::uuid,id,'https://drive.google.com/thumbnail?id=1_oV5VNiUuloXG7vjAoIwqC78Zwj16_5u&sz=w1200','Bootcut Black Gymshark Bottom Flare Hem Lower accessories view',4,false from public.products where slug='drive-lowers-13-bootcut-black-gymshark-bottom-flare-hem'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-15gd6AWTjMRDeCxr4K5LY4-qybiOx-2C7')::uuid,id,'https://drive.google.com/thumbnail?id=15gd6AWTjMRDeCxr4K5LY4-qybiOx-2C7&sz=w1200','Bootcut Black Gymshark Bottom Flare Hem Lower fabric view',5,false from public.products where slug='drive-lowers-13-bootcut-black-gymshark-bottom-flare-hem'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-15GR_oYW5Ya_M8nRPyqAXM7zcTlXuvFBG')::uuid,id,'https://drive.google.com/thumbnail?id=15GR_oYW5Ya_M8nRPyqAXM7zcTlXuvFBG&sz=w1200','Bootcut Black Gymshark Bottom Flare Hem Lower inner view',6,false from public.products where slug='drive-lowers-13-bootcut-black-gymshark-bottom-flare-hem'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1SM4jCidg_5IboaFxzgu60cTH8J8X1kmb')::uuid,id,'https://drive.google.com/thumbnail?id=1SM4jCidg_5IboaFxzgu60cTH8J8X1kmb&sz=w1200','Bootcut Black Gymshark Bottom Flare Hem Lower bottom view',7,false from public.products where slug='drive-lowers-13-bootcut-black-gymshark-bottom-flare-hem'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1VjKgqvP0W9tWNW7v6Ik7DH_jRwylYNF0')::uuid,id,'https://drive.google.com/thumbnail?id=1VjKgqvP0W9tWNW7v6Ik7DH_jRwylYNF0&sz=w1200','Bootcut Black Gymshark Bottom Flare Hem Lower waistband view',8,false from public.products where slug='drive-lowers-13-bootcut-black-gymshark-bottom-flare-hem'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-LOW-13-BOOTCUT-BLACK-GYMSHARK-BOTTOM-FLARE-HEM-30')::uuid,id,'DRV-LOW-13-BOOTCUT-BLACK-GYMSHARK-BOTTOM-FLARE-HEM-30','30','As shown','#111111',0 from public.products where slug='drive-lowers-13-bootcut-black-gymshark-bottom-flare-hem'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-LOW-13-BOOTCUT-BLACK-GYMSHARK-BOTTOM-FLARE-HEM-32')::uuid,id,'DRV-LOW-13-BOOTCUT-BLACK-GYMSHARK-BOTTOM-FLARE-HEM-32','32','As shown','#111111',0 from public.products where slug='drive-lowers-13-bootcut-black-gymshark-bottom-flare-hem'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-LOW-13-BOOTCUT-BLACK-GYMSHARK-BOTTOM-FLARE-HEM-34')::uuid,id,'DRV-LOW-13-BOOTCUT-BLACK-GYMSHARK-BOTTOM-FLARE-HEM-34','34','As shown','#111111',0 from public.products where slug='drive-lowers-13-bootcut-black-gymshark-bottom-flare-hem'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-LOW-13-BOOTCUT-BLACK-GYMSHARK-BOTTOM-FLARE-HEM-36')::uuid,id,'DRV-LOW-13-BOOTCUT-BLACK-GYMSHARK-BOTTOM-FLARE-HEM-36','36','As shown','#111111',0 from public.products where slug='drive-lowers-13-bootcut-black-gymshark-bottom-flare-hem'
on conflict (sku) do nothing;
insert into public.products (id,department_id,category_id,brand,name,slug,description,base_price,compare_at_price,sku,is_featured,is_active,rating_avg,rating_count)
select md5('shop13-drive-drive-lowers-14-straight-black-ax')::uuid,d.id,c.id,'Manjit Collections','Straight Black Ax Lower','drive-lowers-14-straight-black-ax','Straight Black Ax Lower from Manjit Collections. Front and back views shown.',1199,1699,'DRV-LOW-14-STRAIGHT-BLACK-AX',false,true,0,0
from public.departments d join public.categories c on c.department_id=d.id and c.slug='lowers' where d.slug='men'
on conflict (slug) do update set name=excluded.name,base_price=excluded.base_price,compare_at_price=excluded.compare_at_price,is_active=true;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1-zC0oBpcRrYfuwu958r1bvqUAFsjl7xC')::uuid,id,'https://drive.google.com/thumbnail?id=1-zC0oBpcRrYfuwu958r1bvqUAFsjl7xC&sz=w1200','Straight Black Ax Lower front view',0,true from public.products where slug='drive-lowers-14-straight-black-ax'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1FpbmS7SS6hawWPE2klfCbABndiL_1kdN')::uuid,id,'https://drive.google.com/thumbnail?id=1FpbmS7SS6hawWPE2klfCbABndiL_1kdN&sz=w1200','Straight Black Ax Lower back view',1,false from public.products where slug='drive-lowers-14-straight-black-ax'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1T8zC-lUuftt8cda_f0BCyUkJz1pIWY9q')::uuid,id,'https://drive.google.com/thumbnail?id=1T8zC-lUuftt8cda_f0BCyUkJz1pIWY9q&sz=w1200','Straight Black Ax Lower accessories view',2,false from public.products where slug='drive-lowers-14-straight-black-ax'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
