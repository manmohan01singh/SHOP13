select md5('shop13-drive-img-1wPWDEZwvCzPn0p_ufz2Z2SDMriRelrN3')::uuid,id,'https://drive.google.com/thumbnail?id=1wPWDEZwvCzPn0p_ufz2Z2SDMriRelrN3&sz=w1200','Bootcut Mid Blue Jeans waistband view',6,false from public.products where slug='drive-jeans-03-bootcut-mid-blue'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-JEA-03-BOOTCUT-MID-BLUE-30')::uuid,id,'DRV-JEA-03-BOOTCUT-MID-BLUE-30','30','As shown','#111111',0 from public.products where slug='drive-jeans-03-bootcut-mid-blue'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-JEA-03-BOOTCUT-MID-BLUE-32')::uuid,id,'DRV-JEA-03-BOOTCUT-MID-BLUE-32','32','As shown','#111111',0 from public.products where slug='drive-jeans-03-bootcut-mid-blue'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-JEA-03-BOOTCUT-MID-BLUE-34')::uuid,id,'DRV-JEA-03-BOOTCUT-MID-BLUE-34','34','As shown','#111111',0 from public.products where slug='drive-jeans-03-bootcut-mid-blue'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-JEA-03-BOOTCUT-MID-BLUE-36')::uuid,id,'DRV-JEA-03-BOOTCUT-MID-BLUE-36','36','As shown','#111111',0 from public.products where slug='drive-jeans-03-bootcut-mid-blue'
on conflict (sku) do nothing;
insert into public.products (id,department_id,category_id,brand,name,slug,description,base_price,compare_at_price,sku,is_featured,is_active,rating_avg,rating_count)
select md5('shop13-drive-drive-jeans-04-bootcut-light-blue')::uuid,d.id,c.id,'Manjit Collections','Bootcut Light Blue Jeans','drive-jeans-04-bootcut-light-blue','Bootcut Light Blue Jeans from Manjit Collections. Front and back views shown.',1499,2199,'DRV-JEA-04-BOOTCUT-LIGHT-BLUE',false,true,0,0
from public.departments d join public.categories c on c.department_id=d.id and c.slug='jeans' where d.slug='men'
on conflict (slug) do update set name=excluded.name,base_price=excluded.base_price,compare_at_price=excluded.compare_at_price,is_active=true;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1Q7SYqoi_gpG0sgMbSRHN2m-aHcbbxnoM')::uuid,id,'https://drive.google.com/thumbnail?id=1Q7SYqoi_gpG0sgMbSRHN2m-aHcbbxnoM&sz=w1200','Bootcut Light Blue Jeans front view',0,true from public.products where slug='drive-jeans-04-bootcut-light-blue'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1Dt_0HztH0AVahM0z_vyDgTHK6tG6i4lg')::uuid,id,'https://drive.google.com/thumbnail?id=1Dt_0HztH0AVahM0z_vyDgTHK6tG6i4lg&sz=w1200','Bootcut Light Blue Jeans back view',1,false from public.products where slug='drive-jeans-04-bootcut-light-blue'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-12J-fV7YKZyVPh97LS_qffFPlMKEwFCL4')::uuid,id,'https://drive.google.com/thumbnail?id=12J-fV7YKZyVPh97LS_qffFPlMKEwFCL4&sz=w1200','Bootcut Light Blue Jeans accessories view',2,false from public.products where slug='drive-jeans-04-bootcut-light-blue'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1NsqU9OqKQsrv-7rgS_CLoALTr_xBd2iC')::uuid,id,'https://drive.google.com/thumbnail?id=1NsqU9OqKQsrv-7rgS_CLoALTr_xBd2iC&sz=w1200','Bootcut Light Blue Jeans fabric view',3,false from public.products where slug='drive-jeans-04-bootcut-light-blue'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1Wue4xLtG5v80BYjlSBiXZVK4ic8WrxIy')::uuid,id,'https://drive.google.com/thumbnail?id=1Wue4xLtG5v80BYjlSBiXZVK4ic8WrxIy&sz=w1200','Bootcut Light Blue Jeans inner view',4,false from public.products where slug='drive-jeans-04-bootcut-light-blue'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1GHCW4R24hFcprYiLb6wB315NQ-bosWyo')::uuid,id,'https://drive.google.com/thumbnail?id=1GHCW4R24hFcprYiLb6wB315NQ-bosWyo&sz=w1200','Bootcut Light Blue Jeans bottom view',5,false from public.products where slug='drive-jeans-04-bootcut-light-blue'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1sLJoIUXrRg8e2GsPTsRAok3WfUjcYior')::uuid,id,'https://drive.google.com/thumbnail?id=1sLJoIUXrRg8e2GsPTsRAok3WfUjcYior&sz=w1200','Bootcut Light Blue Jeans waistband view',6,false from public.products where slug='drive-jeans-04-bootcut-light-blue'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-JEA-04-BOOTCUT-LIGHT-BLUE-30')::uuid,id,'DRV-JEA-04-BOOTCUT-LIGHT-BLUE-30','30','As shown','#111111',0 from public.products where slug='drive-jeans-04-bootcut-light-blue'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-JEA-04-BOOTCUT-LIGHT-BLUE-32')::uuid,id,'DRV-JEA-04-BOOTCUT-LIGHT-BLUE-32','32','As shown','#111111',0 from public.products where slug='drive-jeans-04-bootcut-light-blue'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-JEA-04-BOOTCUT-LIGHT-BLUE-34')::uuid,id,'DRV-JEA-04-BOOTCUT-LIGHT-BLUE-34','34','As shown','#111111',0 from public.products where slug='drive-jeans-04-bootcut-light-blue'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-JEA-04-BOOTCUT-LIGHT-BLUE-36')::uuid,id,'DRV-JEA-04-BOOTCUT-LIGHT-BLUE-36','36','As shown','#111111',0 from public.products where slug='drive-jeans-04-bootcut-light-blue'
on conflict (sku) do nothing;
insert into public.inventory (id,variant_id,quantity,reserved,low_stock_threshold)
select md5('shop13-drive-inv-'||pv.sku)::uuid,pv.id,20,0,5 from public.product_variants pv where pv.sku like 'DRV-%'
on conflict (variant_id) do nothing;
commit;
