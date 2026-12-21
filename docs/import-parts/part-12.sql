on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1mCF9p6TYU9qgwzOSvTA9OidGBelE0sby')::uuid,id,'https://drive.google.com/thumbnail?id=1mCF9p6TYU9qgwzOSvTA9OidGBelE0sby&sz=w1200','Beige Lower waistband view',6,false from public.products where slug='drive-lowers-02-beige'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-LOW-02-BEIGE-30')::uuid,id,'DRV-LOW-02-BEIGE-30','30','As shown','#111111',0 from public.products where slug='drive-lowers-02-beige'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-LOW-02-BEIGE-32')::uuid,id,'DRV-LOW-02-BEIGE-32','32','As shown','#111111',0 from public.products where slug='drive-lowers-02-beige'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-LOW-02-BEIGE-34')::uuid,id,'DRV-LOW-02-BEIGE-34','34','As shown','#111111',0 from public.products where slug='drive-lowers-02-beige'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-LOW-02-BEIGE-36')::uuid,id,'DRV-LOW-02-BEIGE-36','36','As shown','#111111',0 from public.products where slug='drive-lowers-02-beige'
on conflict (sku) do nothing;
insert into public.products (id,department_id,category_id,brand,name,slug,description,base_price,compare_at_price,sku,is_featured,is_active,rating_avg,rating_count)
select md5('shop13-drive-drive-lowers-03-black')::uuid,d.id,c.id,'Manjit Collections','Black Lower','drive-lowers-03-black','Black Lower from Manjit Collections. Front and back views shown.',1199,1699,'DRV-LOW-03-BLACK',false,true,0,0
from public.departments d join public.categories c on c.department_id=d.id and c.slug='lowers' where d.slug='men'
on conflict (slug) do update set name=excluded.name,base_price=excluded.base_price,compare_at_price=excluded.compare_at_price,is_active=true;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1qhn5PDqqXJEBaZ0-mVqKk9Prq8cNAalk')::uuid,id,'https://drive.google.com/thumbnail?id=1qhn5PDqqXJEBaZ0-mVqKk9Prq8cNAalk&sz=w1200','Black Lower front view',0,true from public.products where slug='drive-lowers-03-black'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1-Z1I81SjsLNBxtSD0gviiuD2pvN4KQHH')::uuid,id,'https://drive.google.com/thumbnail?id=1-Z1I81SjsLNBxtSD0gviiuD2pvN4KQHH&sz=w1200','Black Lower back view',1,false from public.products where slug='drive-lowers-03-black'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1SybGEEnacuBTQ9xqWSFgGO2JWDrl7eb6')::uuid,id,'https://drive.google.com/thumbnail?id=1SybGEEnacuBTQ9xqWSFgGO2JWDrl7eb6&sz=w1200','Black Lower accessories view',2,false from public.products where slug='drive-lowers-03-black'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1fuyYTKNbb2kDmMt-5M5V5PkskvMLdiwx')::uuid,id,'https://drive.google.com/thumbnail?id=1fuyYTKNbb2kDmMt-5M5V5PkskvMLdiwx&sz=w1200','Black Lower fabric view',3,false from public.products where slug='drive-lowers-03-black'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-19j0IXfz1iQvSgl1X4TThrjLu8-Gl7igI')::uuid,id,'https://drive.google.com/thumbnail?id=19j0IXfz1iQvSgl1X4TThrjLu8-Gl7igI&sz=w1200','Black Lower inner view',4,false from public.products where slug='drive-lowers-03-black'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1ld70I4fWX86xpi_piI16lap1y992udEa')::uuid,id,'https://drive.google.com/thumbnail?id=1ld70I4fWX86xpi_piI16lap1y992udEa&sz=w1200','Black Lower bottom view',5,false from public.products where slug='drive-lowers-03-black'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1kmDFNTMoYF40nnzuhslHamwS_zzBMDEI')::uuid,id,'https://drive.google.com/thumbnail?id=1kmDFNTMoYF40nnzuhslHamwS_zzBMDEI&sz=w1200','Black Lower waistband view',6,false from public.products where slug='drive-lowers-03-black'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-LOW-03-BLACK-30')::uuid,id,'DRV-LOW-03-BLACK-30','30','As shown','#111111',0 from public.products where slug='drive-lowers-03-black'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-LOW-03-BLACK-32')::uuid,id,'DRV-LOW-03-BLACK-32','32','As shown','#111111',0 from public.products where slug='drive-lowers-03-black'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-LOW-03-BLACK-34')::uuid,id,'DRV-LOW-03-BLACK-34','34','As shown','#111111',0 from public.products where slug='drive-lowers-03-black'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-LOW-03-BLACK-36')::uuid,id,'DRV-LOW-03-BLACK-36','36','As shown','#111111',0 from public.products where slug='drive-lowers-03-black'
on conflict (sku) do nothing;
insert into public.products (id,department_id,category_id,brand,name,slug,description,base_price,compare_at_price,sku,is_featured,is_active,rating_avg,rating_count)
select md5('shop13-drive-drive-lowers-04-blue-fabric-closeup')::uuid,d.id,c.id,'Manjit Collections','Blue Fabric Closeup Lower','drive-lowers-04-blue-fabric-closeup','Blue Fabric Closeup Lower from Manjit Collections. Front and back views shown.',1199,1699,'DRV-LOW-04-BLUE-FABRIC-CLOSEUP',false,true,0,0
from public.departments d join public.categories c on c.department_id=d.id and c.slug='lowers' where d.slug='men'
on conflict (slug) do update set name=excluded.name,base_price=excluded.base_price,compare_at_price=excluded.compare_at_price,is_active=true;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1zndZMCJMd3gn_vXKEKBATt5i-Sf9Q57S')::uuid,id,'https://drive.google.com/thumbnail?id=1zndZMCJMd3gn_vXKEKBATt5i-Sf9Q57S&sz=w1200','Blue Fabric Closeup Lower front view',0,true from public.products where slug='drive-lowers-04-blue-fabric-closeup'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1h6kmDwEe83I6F23bKlRr-N8WUMvtCt7x')::uuid,id,'https://drive.google.com/thumbnail?id=1h6kmDwEe83I6F23bKlRr-N8WUMvtCt7x&sz=w1200','Blue Fabric Closeup Lower front view',1,false from public.products where slug='drive-lowers-04-blue-fabric-closeup'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1dVjyAqWAEr_4YObK7GpwyLn3IXZXMSiz')::uuid,id,'https://drive.google.com/thumbnail?id=1dVjyAqWAEr_4YObK7GpwyLn3IXZXMSiz&sz=w1200','Blue Fabric Closeup Lower front view',2,false from public.products where slug='drive-lowers-04-blue-fabric-closeup'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1HE8YLr6DfodhPDt0ljGnWgnIYMbiNyZZ')::uuid,id,'https://drive.google.com/thumbnail?id=1HE8YLr6DfodhPDt0ljGnWgnIYMbiNyZZ&sz=w1200','Blue Fabric Closeup Lower back view',3,false from public.products where slug='drive-lowers-04-blue-fabric-closeup'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1w_P4ySOHMWaKm9WZVtzyR8rN5Pqy4a0-')::uuid,id,'https://drive.google.com/thumbnail?id=1w_P4ySOHMWaKm9WZVtzyR8rN5Pqy4a0-&sz=w1200','Blue Fabric Closeup Lower accessories view',4,false from public.products where slug='drive-lowers-04-blue-fabric-closeup'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1iGfBvYjKazZ2R1QARTlglzWPXyrqv1SE')::uuid,id,'https://drive.google.com/thumbnail?id=1iGfBvYjKazZ2R1QARTlglzWPXyrqv1SE&sz=w1200','Blue Fabric Closeup Lower fabric view',5,false from public.products where slug='drive-lowers-04-blue-fabric-closeup'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1dEz8AyHNWrwAjQeZsZb0g2uWPxSkEPlH')::uuid,id,'https://drive.google.com/thumbnail?id=1dEz8AyHNWrwAjQeZsZb0g2uWPxSkEPlH&sz=w1200','Blue Fabric Closeup Lower inner view',6,false from public.products where slug='drive-lowers-04-blue-fabric-closeup'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1vDFwqLIKq73QLosCylfoPc0lWY-5Eygg')::uuid,id,'https://drive.google.com/thumbnail?id=1vDFwqLIKq73QLosCylfoPc0lWY-5Eygg&sz=w1200','Blue Fabric Closeup Lower bottom view',7,false from public.products where slug='drive-lowers-04-blue-fabric-closeup'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-17FzHFMNEOjDbJXG7KMfgl2gWRSheGFHu')::uuid,id,'https://drive.google.com/thumbnail?id=17FzHFMNEOjDbJXG7KMfgl2gWRSheGFHu&sz=w1200','Blue Fabric Closeup Lower waistband view',8,false from public.products where slug='drive-lowers-04-blue-fabric-closeup'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-LOW-04-BLUE-FABRIC-CLOSEUP-30')::uuid,id,'DRV-LOW-04-BLUE-FABRIC-CLOSEUP-30','30','As shown','#111111',0 from public.products where slug='drive-lowers-04-blue-fabric-closeup'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-LOW-04-BLUE-FABRIC-CLOSEUP-32')::uuid,id,'DRV-LOW-04-BLUE-FABRIC-CLOSEUP-32','32','As shown','#111111',0 from public.products where slug='drive-lowers-04-blue-fabric-closeup'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-LOW-04-BLUE-FABRIC-CLOSEUP-34')::uuid,id,'DRV-LOW-04-BLUE-FABRIC-CLOSEUP-34','34','As shown','#111111',0 from public.products where slug='drive-lowers-04-blue-fabric-closeup'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-LOW-04-BLUE-FABRIC-CLOSEUP-36')::uuid,id,'DRV-LOW-04-BLUE-FABRIC-CLOSEUP-36','36','As shown','#111111',0 from public.products where slug='drive-lowers-04-blue-fabric-closeup'
on conflict (sku) do nothing;
insert into public.products (id,department_id,category_id,brand,name,slug,description,base_price,compare_at_price,sku,is_featured,is_active,rating_avg,rating_count)
select md5('shop13-drive-drive-lowers-05-red')::uuid,d.id,c.id,'Manjit Collections','Red Lower','drive-lowers-05-red','Red Lower from Manjit Collections. Front and back views shown.',1199,1699,'DRV-LOW-05-RED',false,true,0,0
from public.departments d join public.categories c on c.department_id=d.id and c.slug='lowers' where d.slug='men'
on conflict (slug) do update set name=excluded.name,base_price=excluded.base_price,compare_at_price=excluded.compare_at_price,is_active=true;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
