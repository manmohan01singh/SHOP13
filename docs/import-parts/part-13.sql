select md5('shop13-drive-img-1rjQjlTIDPYDivb5GyooZcWu3J6dPxT6S')::uuid,id,'https://drive.google.com/thumbnail?id=1rjQjlTIDPYDivb5GyooZcWu3J6dPxT6S&sz=w1200','Red Lower front view',0,true from public.products where slug='drive-lowers-05-red'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1ERcc-3HoCOhVwoDVmeV1_OPdp9ocfekX')::uuid,id,'https://drive.google.com/thumbnail?id=1ERcc-3HoCOhVwoDVmeV1_OPdp9ocfekX&sz=w1200','Red Lower back view',1,false from public.products where slug='drive-lowers-05-red'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1mEO0nTlP6OeOKLX1FGLRj8r7m0jYk5-Q')::uuid,id,'https://drive.google.com/thumbnail?id=1mEO0nTlP6OeOKLX1FGLRj8r7m0jYk5-Q&sz=w1200','Red Lower back view',2,false from public.products where slug='drive-lowers-05-red'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1EjVrl7vALeTjuO7Q8NNe5od7eOZrJTsB')::uuid,id,'https://drive.google.com/thumbnail?id=1EjVrl7vALeTjuO7Q8NNe5od7eOZrJTsB&sz=w1200','Red Lower accessories view',3,false from public.products where slug='drive-lowers-05-red'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-15fMKHhV9l056BXG0Zws7meJPwGDwi-nr')::uuid,id,'https://drive.google.com/thumbnail?id=15fMKHhV9l056BXG0Zws7meJPwGDwi-nr&sz=w1200','Red Lower fabric view',4,false from public.products where slug='drive-lowers-05-red'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1D3dpk3eNM0N-CsaIP5ZXLP_3uGjbZwRA')::uuid,id,'https://drive.google.com/thumbnail?id=1D3dpk3eNM0N-CsaIP5ZXLP_3uGjbZwRA&sz=w1200','Red Lower inner view',5,false from public.products where slug='drive-lowers-05-red'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1k3bNAwZygC7IKKwI-RAbK4y3BuBXwpl5')::uuid,id,'https://drive.google.com/thumbnail?id=1k3bNAwZygC7IKKwI-RAbK4y3BuBXwpl5&sz=w1200','Red Lower bottom view',6,false from public.products where slug='drive-lowers-05-red'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1RBpQanPB7ZrrOw7lLUQctu_msQCtCs-E')::uuid,id,'https://drive.google.com/thumbnail?id=1RBpQanPB7ZrrOw7lLUQctu_msQCtCs-E&sz=w1200','Red Lower waistband view',7,false from public.products where slug='drive-lowers-05-red'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-LOW-05-RED-30')::uuid,id,'DRV-LOW-05-RED-30','30','As shown','#111111',0 from public.products where slug='drive-lowers-05-red'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-LOW-05-RED-32')::uuid,id,'DRV-LOW-05-RED-32','32','As shown','#111111',0 from public.products where slug='drive-lowers-05-red'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-LOW-05-RED-34')::uuid,id,'DRV-LOW-05-RED-34','34','As shown','#111111',0 from public.products where slug='drive-lowers-05-red'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-LOW-05-RED-36')::uuid,id,'DRV-LOW-05-RED-36','36','As shown','#111111',0 from public.products where slug='drive-lowers-05-red'
on conflict (sku) do nothing;
insert into public.products (id,department_id,category_id,brand,name,slug,description,base_price,compare_at_price,sku,is_featured,is_active,rating_avg,rating_count)
select md5('shop13-drive-drive-lowers-06-brown')::uuid,d.id,c.id,'Manjit Collections','Brown Lower','drive-lowers-06-brown','Brown Lower from Manjit Collections. Front and back views shown.',1199,1699,'DRV-LOW-06-BROWN',false,true,0,0
from public.departments d join public.categories c on c.department_id=d.id and c.slug='lowers' where d.slug='men'
on conflict (slug) do update set name=excluded.name,base_price=excluded.base_price,compare_at_price=excluded.compare_at_price,is_active=true;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1cWauFvBqTIire7fsCfDgsLw__1Dhh6UH')::uuid,id,'https://drive.google.com/thumbnail?id=1cWauFvBqTIire7fsCfDgsLw__1Dhh6UH&sz=w1200','Brown Lower front view',0,true from public.products where slug='drive-lowers-06-brown'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-17UlvEcc4-Zds0N9Gz3fhJokpRejZU969')::uuid,id,'https://drive.google.com/thumbnail?id=17UlvEcc4-Zds0N9Gz3fhJokpRejZU969&sz=w1200','Brown Lower back view',1,false from public.products where slug='drive-lowers-06-brown'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1NfrYt3rBHUZXhFjpux4MsomC1pvu89Di')::uuid,id,'https://drive.google.com/thumbnail?id=1NfrYt3rBHUZXhFjpux4MsomC1pvu89Di&sz=w1200','Brown Lower accessories view',2,false from public.products where slug='drive-lowers-06-brown'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1PXgbAbYIXDzpTfRakZK7JEftSssAkVgp')::uuid,id,'https://drive.google.com/thumbnail?id=1PXgbAbYIXDzpTfRakZK7JEftSssAkVgp&sz=w1200','Brown Lower fabric view',3,false from public.products where slug='drive-lowers-06-brown'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1I0Qp831tPfOGtCnO9zoJ4mNM2GWv2uwZ')::uuid,id,'https://drive.google.com/thumbnail?id=1I0Qp831tPfOGtCnO9zoJ4mNM2GWv2uwZ&sz=w1200','Brown Lower inner view',4,false from public.products where slug='drive-lowers-06-brown'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1--sRxlv74rWem4xM2rM9EZVOwmuaiFBB')::uuid,id,'https://drive.google.com/thumbnail?id=1--sRxlv74rWem4xM2rM9EZVOwmuaiFBB&sz=w1200','Brown Lower bottom view',5,false from public.products where slug='drive-lowers-06-brown'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1OHS7xSfLw-41sgOZbAmqPH7U08MrU6cm')::uuid,id,'https://drive.google.com/thumbnail?id=1OHS7xSfLw-41sgOZbAmqPH7U08MrU6cm&sz=w1200','Brown Lower waistband view',6,false from public.products where slug='drive-lowers-06-brown'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-LOW-06-BROWN-30')::uuid,id,'DRV-LOW-06-BROWN-30','30','As shown','#111111',0 from public.products where slug='drive-lowers-06-brown'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-LOW-06-BROWN-32')::uuid,id,'DRV-LOW-06-BROWN-32','32','As shown','#111111',0 from public.products where slug='drive-lowers-06-brown'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-LOW-06-BROWN-34')::uuid,id,'DRV-LOW-06-BROWN-34','34','As shown','#111111',0 from public.products where slug='drive-lowers-06-brown'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-LOW-06-BROWN-36')::uuid,id,'DRV-LOW-06-BROWN-36','36','As shown','#111111',0 from public.products where slug='drive-lowers-06-brown'
on conflict (sku) do nothing;
insert into public.products (id,department_id,category_id,brand,name,slug,description,base_price,compare_at_price,sku,is_featured,is_active,rating_avg,rating_count)
select md5('shop13-drive-drive-lowers-07-light-grey')::uuid,d.id,c.id,'Manjit Collections','Light Grey Lower','drive-lowers-07-light-grey','Light Grey Lower from Manjit Collections. Front and back views shown.',1199,1699,'DRV-LOW-07-LIGHT-GREY',false,true,0,0
from public.departments d join public.categories c on c.department_id=d.id and c.slug='lowers' where d.slug='men'
on conflict (slug) do update set name=excluded.name,base_price=excluded.base_price,compare_at_price=excluded.compare_at_price,is_active=true;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1qN4yh-wVwB2WNqMttF-YI1mzaCxEZqQL')::uuid,id,'https://drive.google.com/thumbnail?id=1qN4yh-wVwB2WNqMttF-YI1mzaCxEZqQL&sz=w1200','Light Grey Lower front view',0,true from public.products where slug='drive-lowers-07-light-grey'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1aIaD-vfBnzqH80se6rVDx41iv1elg6yW')::uuid,id,'https://drive.google.com/thumbnail?id=1aIaD-vfBnzqH80se6rVDx41iv1elg6yW&sz=w1200','Light Grey Lower back view',1,false from public.products where slug='drive-lowers-07-light-grey'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1sO7IKspLNFqPVEiyxdKPqgcVD481sANJ')::uuid,id,'https://drive.google.com/thumbnail?id=1sO7IKspLNFqPVEiyxdKPqgcVD481sANJ&sz=w1200','Light Grey Lower accessories view',2,false from public.products where slug='drive-lowers-07-light-grey'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-14zLoFu0mlNdzX9vxUpO-Oha24KcSxjme')::uuid,id,'https://drive.google.com/thumbnail?id=14zLoFu0mlNdzX9vxUpO-Oha24KcSxjme&sz=w1200','Light Grey Lower fabric view',3,false from public.products where slug='drive-lowers-07-light-grey'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1gNCIVu9FzQlWNTbObACkbTcTxdPpGdIQ')::uuid,id,'https://drive.google.com/thumbnail?id=1gNCIVu9FzQlWNTbObACkbTcTxdPpGdIQ&sz=w1200','Light Grey Lower inner view',4,false from public.products where slug='drive-lowers-07-light-grey'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1RKXbdb6uYj8JrPV881lq8pD3espSJU85')::uuid,id,'https://drive.google.com/thumbnail?id=1RKXbdb6uYj8JrPV881lq8pD3espSJU85&sz=w1200','Light Grey Lower bottom view',5,false from public.products where slug='drive-lowers-07-light-grey'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1CoXjs8QuCnA4vREwaE6PhAYXQZVMmj2i')::uuid,id,'https://drive.google.com/thumbnail?id=1CoXjs8QuCnA4vREwaE6PhAYXQZVMmj2i&sz=w1200','Light Grey Lower waistband view',6,false from public.products where slug='drive-lowers-07-light-grey'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-LOW-07-LIGHT-GREY-30')::uuid,id,'DRV-LOW-07-LIGHT-GREY-30','30','As shown','#111111',0 from public.products where slug='drive-lowers-07-light-grey'
on conflict (sku) do nothing;
