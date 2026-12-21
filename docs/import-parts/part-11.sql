insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1xSoAVugxbteyo7puQLHLEz4ztVXADy6C')::uuid,id,'https://drive.google.com/thumbnail?id=1xSoAVugxbteyo7puQLHLEz4ztVXADy6C&sz=w1200','Quilted Dark Brown Jacket washcare view',3,false from public.products where slug='drive-jackets-quilted-dark-brown'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-JAC-QUILTED-DARK-BROWN-S')::uuid,id,'DRV-JAC-QUILTED-DARK-BROWN-S','S','As shown','#111111',0 from public.products where slug='drive-jackets-quilted-dark-brown'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-JAC-QUILTED-DARK-BROWN-M')::uuid,id,'DRV-JAC-QUILTED-DARK-BROWN-M','M','As shown','#111111',0 from public.products where slug='drive-jackets-quilted-dark-brown'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-JAC-QUILTED-DARK-BROWN-L')::uuid,id,'DRV-JAC-QUILTED-DARK-BROWN-L','L','As shown','#111111',0 from public.products where slug='drive-jackets-quilted-dark-brown'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-JAC-QUILTED-DARK-BROWN-XL')::uuid,id,'DRV-JAC-QUILTED-DARK-BROWN-XL','XL','As shown','#111111',0 from public.products where slug='drive-jackets-quilted-dark-brown'
on conflict (sku) do nothing;
insert into public.products (id,department_id,category_id,brand,name,slug,description,base_price,compare_at_price,sku,is_featured,is_active,rating_avg,rating_count)
select md5('shop13-drive-drive-jackets-quilted-olive')::uuid,d.id,c.id,'Manjit Collections','Quilted Olive Jacket','drive-jackets-quilted-olive','Quilted Olive Jacket from Manjit Collections. Front and back views shown.',2499,3499,'DRV-JAC-QUILTED-OLIVE',false,true,0,0
from public.departments d join public.categories c on c.department_id=d.id and c.slug='jackets' where d.slug='men'
on conflict (slug) do update set name=excluded.name,base_price=excluded.base_price,compare_at_price=excluded.compare_at_price,is_active=true;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1DlE-T0qm1dsRtkPfZn6C6WHKaqrrtH0q')::uuid,id,'https://drive.google.com/thumbnail?id=1DlE-T0qm1dsRtkPfZn6C6WHKaqrrtH0q&sz=w1200','Quilted Olive Jacket front view',0,true from public.products where slug='drive-jackets-quilted-olive'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1_72PRfEY00KvxmLFx1tgDkwafWKNqie6')::uuid,id,'https://drive.google.com/thumbnail?id=1_72PRfEY00KvxmLFx1tgDkwafWKNqie6&sz=w1200','Quilted Olive Jacket back view',1,false from public.products where slug='drive-jackets-quilted-olive'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1jU2rC1ZhdFFH0YlEGzs2ogjJdOmqjbET')::uuid,id,'https://drive.google.com/thumbnail?id=1jU2rC1ZhdFFH0YlEGzs2ogjJdOmqjbET&sz=w1200','Quilted Olive Jacket inside view',2,false from public.products where slug='drive-jackets-quilted-olive'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1T3L8fFIncgrE_cSuF1Kbon_wRgRQtWMl')::uuid,id,'https://drive.google.com/thumbnail?id=1T3L8fFIncgrE_cSuF1Kbon_wRgRQtWMl&sz=w1200','Quilted Olive Jacket washcare view',3,false from public.products where slug='drive-jackets-quilted-olive'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-JAC-QUILTED-OLIVE-S')::uuid,id,'DRV-JAC-QUILTED-OLIVE-S','S','As shown','#111111',0 from public.products where slug='drive-jackets-quilted-olive'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-JAC-QUILTED-OLIVE-M')::uuid,id,'DRV-JAC-QUILTED-OLIVE-M','M','As shown','#111111',0 from public.products where slug='drive-jackets-quilted-olive'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-JAC-QUILTED-OLIVE-L')::uuid,id,'DRV-JAC-QUILTED-OLIVE-L','L','As shown','#111111',0 from public.products where slug='drive-jackets-quilted-olive'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-JAC-QUILTED-OLIVE-XL')::uuid,id,'DRV-JAC-QUILTED-OLIVE-XL','XL','As shown','#111111',0 from public.products where slug='drive-jackets-quilted-olive'
on conflict (sku) do nothing;
insert into public.products (id,department_id,category_id,brand,name,slug,description,base_price,compare_at_price,sku,is_featured,is_active,rating_avg,rating_count)
select md5('shop13-drive-drive-lowers-01-charcoal')::uuid,d.id,c.id,'Manjit Collections','Charcoal Lower','drive-lowers-01-charcoal','Charcoal Lower from Manjit Collections. Front and back views shown.',1199,1699,'DRV-LOW-01-CHARCOAL',false,true,0,0
from public.departments d join public.categories c on c.department_id=d.id and c.slug='lowers' where d.slug='men'
on conflict (slug) do update set name=excluded.name,base_price=excluded.base_price,compare_at_price=excluded.compare_at_price,is_active=true;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1QwIfPYMQE0S2cUb-bxv2mUJyx3m6rWrB')::uuid,id,'https://drive.google.com/thumbnail?id=1QwIfPYMQE0S2cUb-bxv2mUJyx3m6rWrB&sz=w1200','Charcoal Lower front view',0,true from public.products where slug='drive-lowers-01-charcoal'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1jUUGDjCkPMP1EcxR3U6wvl7jTJyuU8Cq')::uuid,id,'https://drive.google.com/thumbnail?id=1jUUGDjCkPMP1EcxR3U6wvl7jTJyuU8Cq&sz=w1200','Charcoal Lower back view',1,false from public.products where slug='drive-lowers-01-charcoal'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-12XuWn8hJKdae4B7kVvn-Q82ymp-Fntud')::uuid,id,'https://drive.google.com/thumbnail?id=12XuWn8hJKdae4B7kVvn-Q82ymp-Fntud&sz=w1200','Charcoal Lower accessories view',2,false from public.products where slug='drive-lowers-01-charcoal'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1fH8C63zTv8F_1HGxSpkfXCotWA90fGHx')::uuid,id,'https://drive.google.com/thumbnail?id=1fH8C63zTv8F_1HGxSpkfXCotWA90fGHx&sz=w1200','Charcoal Lower fabric view',3,false from public.products where slug='drive-lowers-01-charcoal'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1sj3Y8AYGhBNGoYDbOftUwsdxwPBg6ahI')::uuid,id,'https://drive.google.com/thumbnail?id=1sj3Y8AYGhBNGoYDbOftUwsdxwPBg6ahI&sz=w1200','Charcoal Lower inner view',4,false from public.products where slug='drive-lowers-01-charcoal'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1WMABTKukykaU3cg03abqH7kMKjnG48uQ')::uuid,id,'https://drive.google.com/thumbnail?id=1WMABTKukykaU3cg03abqH7kMKjnG48uQ&sz=w1200','Charcoal Lower bottom view',5,false from public.products where slug='drive-lowers-01-charcoal'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1qI7E3iqz6ZDy2TIMTSk9oYmJ6X77zhyR')::uuid,id,'https://drive.google.com/thumbnail?id=1qI7E3iqz6ZDy2TIMTSk9oYmJ6X77zhyR&sz=w1200','Charcoal Lower waistband view',6,false from public.products where slug='drive-lowers-01-charcoal'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-LOW-01-CHARCOAL-30')::uuid,id,'DRV-LOW-01-CHARCOAL-30','30','As shown','#111111',0 from public.products where slug='drive-lowers-01-charcoal'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-LOW-01-CHARCOAL-32')::uuid,id,'DRV-LOW-01-CHARCOAL-32','32','As shown','#111111',0 from public.products where slug='drive-lowers-01-charcoal'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-LOW-01-CHARCOAL-34')::uuid,id,'DRV-LOW-01-CHARCOAL-34','34','As shown','#111111',0 from public.products where slug='drive-lowers-01-charcoal'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-LOW-01-CHARCOAL-36')::uuid,id,'DRV-LOW-01-CHARCOAL-36','36','As shown','#111111',0 from public.products where slug='drive-lowers-01-charcoal'
on conflict (sku) do nothing;
insert into public.products (id,department_id,category_id,brand,name,slug,description,base_price,compare_at_price,sku,is_featured,is_active,rating_avg,rating_count)
select md5('shop13-drive-drive-lowers-02-beige')::uuid,d.id,c.id,'Manjit Collections','Beige Lower','drive-lowers-02-beige','Beige Lower from Manjit Collections. Front and back views shown.',1199,1699,'DRV-LOW-02-BEIGE',false,true,0,0
from public.departments d join public.categories c on c.department_id=d.id and c.slug='lowers' where d.slug='men'
on conflict (slug) do update set name=excluded.name,base_price=excluded.base_price,compare_at_price=excluded.compare_at_price,is_active=true;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-16kaqcnPH3Iq3XYmf3rbfDig3KIsY1Fiw')::uuid,id,'https://drive.google.com/thumbnail?id=16kaqcnPH3Iq3XYmf3rbfDig3KIsY1Fiw&sz=w1200','Beige Lower front view',0,true from public.products where slug='drive-lowers-02-beige'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1Hn46xQ_27D9m5nhg54otSocogzkdhZa0')::uuid,id,'https://drive.google.com/thumbnail?id=1Hn46xQ_27D9m5nhg54otSocogzkdhZa0&sz=w1200','Beige Lower back view',1,false from public.products where slug='drive-lowers-02-beige'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1jD9gz2Q6gQOCfXDdaSWT0YeqeH8ezjk0')::uuid,id,'https://drive.google.com/thumbnail?id=1jD9gz2Q6gQOCfXDdaSWT0YeqeH8ezjk0&sz=w1200','Beige Lower accessories view',2,false from public.products where slug='drive-lowers-02-beige'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1vbDJ79vLcD0NtLwOU5b6d5tOEaZy8Ryg')::uuid,id,'https://drive.google.com/thumbnail?id=1vbDJ79vLcD0NtLwOU5b6d5tOEaZy8Ryg&sz=w1200','Beige Lower fabric view',3,false from public.products where slug='drive-lowers-02-beige'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1LJ0BZVnqLdVVHgJMZzyQ1c6Jv8mCuR5-')::uuid,id,'https://drive.google.com/thumbnail?id=1LJ0BZVnqLdVVHgJMZzyQ1c6Jv8mCuR5-&sz=w1200','Beige Lower inner view',4,false from public.products where slug='drive-lowers-02-beige'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1WbrlGdTkJEDmovXc464v1uknuICzcEd9')::uuid,id,'https://drive.google.com/thumbnail?id=1WbrlGdTkJEDmovXc464v1uknuICzcEd9&sz=w1200','Beige Lower bottom view',5,false from public.products where slug='drive-lowers-02-beige'
