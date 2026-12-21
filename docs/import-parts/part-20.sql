on conflict (slug) do update set name=excluded.name,base_price=excluded.base_price,compare_at_price=excluded.compare_at_price,is_active=true;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1mrbp9N4ZpSVQyal3Oippz8qF_5Nu73yj')::uuid,id,'https://drive.google.com/thumbnail?id=1mrbp9N4ZpSVQyal3Oippz8qF_5Nu73yj&sz=w1200','Bootcut Light Faded Jeans front view',0,true from public.products where slug='drive-jeans-01-bootcut-light-faded'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1LCh8cJNwVAvK8yEzituI2hdJerxuZZbB')::uuid,id,'https://drive.google.com/thumbnail?id=1LCh8cJNwVAvK8yEzituI2hdJerxuZZbB&sz=w1200','Bootcut Light Faded Jeans back view',1,false from public.products where slug='drive-jeans-01-bootcut-light-faded'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1oX0DUoQAw5hLEjV6nEG0WBI_XlDQYA_R')::uuid,id,'https://drive.google.com/thumbnail?id=1oX0DUoQAw5hLEjV6nEG0WBI_XlDQYA_R&sz=w1200','Bootcut Light Faded Jeans accessories view',2,false from public.products where slug='drive-jeans-01-bootcut-light-faded'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1FQ3NW0Om2mPtZnJH2pmpmq0GBSQy3c0s')::uuid,id,'https://drive.google.com/thumbnail?id=1FQ3NW0Om2mPtZnJH2pmpmq0GBSQy3c0s&sz=w1200','Bootcut Light Faded Jeans fabric view',3,false from public.products where slug='drive-jeans-01-bootcut-light-faded'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1GOZj703Rwy56KoN_jydELzf04ZV8luUh')::uuid,id,'https://drive.google.com/thumbnail?id=1GOZj703Rwy56KoN_jydELzf04ZV8luUh&sz=w1200','Bootcut Light Faded Jeans inner view',4,false from public.products where slug='drive-jeans-01-bootcut-light-faded'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1pWxccyUwXbaqzb5aZ6iH02s2A1_TIAHi')::uuid,id,'https://drive.google.com/thumbnail?id=1pWxccyUwXbaqzb5aZ6iH02s2A1_TIAHi&sz=w1200','Bootcut Light Faded Jeans bottom view',5,false from public.products where slug='drive-jeans-01-bootcut-light-faded'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-179Q9OW3UeH_I5Qn9mmwAkpUCoS-UOKky')::uuid,id,'https://drive.google.com/thumbnail?id=179Q9OW3UeH_I5Qn9mmwAkpUCoS-UOKky&sz=w1200','Bootcut Light Faded Jeans waistband view',6,false from public.products where slug='drive-jeans-01-bootcut-light-faded'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-JEA-01-BOOTCUT-LIGHT-FADED-30')::uuid,id,'DRV-JEA-01-BOOTCUT-LIGHT-FADED-30','30','As shown','#111111',0 from public.products where slug='drive-jeans-01-bootcut-light-faded'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-JEA-01-BOOTCUT-LIGHT-FADED-32')::uuid,id,'DRV-JEA-01-BOOTCUT-LIGHT-FADED-32','32','As shown','#111111',0 from public.products where slug='drive-jeans-01-bootcut-light-faded'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-JEA-01-BOOTCUT-LIGHT-FADED-34')::uuid,id,'DRV-JEA-01-BOOTCUT-LIGHT-FADED-34','34','As shown','#111111',0 from public.products where slug='drive-jeans-01-bootcut-light-faded'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-JEA-01-BOOTCUT-LIGHT-FADED-36')::uuid,id,'DRV-JEA-01-BOOTCUT-LIGHT-FADED-36','36','As shown','#111111',0 from public.products where slug='drive-jeans-01-bootcut-light-faded'
on conflict (sku) do nothing;
insert into public.products (id,department_id,category_id,brand,name,slug,description,base_price,compare_at_price,sku,is_featured,is_active,rating_avg,rating_count)
select md5('shop13-drive-drive-jeans-02-bootcut-dark-indigo')::uuid,d.id,c.id,'Manjit Collections','Bootcut Dark Indigo Jeans','drive-jeans-02-bootcut-dark-indigo','Bootcut Dark Indigo Jeans from Manjit Collections. Front and back views shown.',1499,2199,'DRV-JEA-02-BOOTCUT-DARK-INDIGO',false,true,0,0
from public.departments d join public.categories c on c.department_id=d.id and c.slug='jeans' where d.slug='men'
on conflict (slug) do update set name=excluded.name,base_price=excluded.base_price,compare_at_price=excluded.compare_at_price,is_active=true;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1K-Nk38r_FMSElperwUSVwYtltEHljbV0')::uuid,id,'https://drive.google.com/thumbnail?id=1K-Nk38r_FMSElperwUSVwYtltEHljbV0&sz=w1200','Bootcut Dark Indigo Jeans front view',0,true from public.products where slug='drive-jeans-02-bootcut-dark-indigo'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1_exJm0wCvV5Vbg9DaURtdSt7UG2DJ-T4')::uuid,id,'https://drive.google.com/thumbnail?id=1_exJm0wCvV5Vbg9DaURtdSt7UG2DJ-T4&sz=w1200','Bootcut Dark Indigo Jeans back view',1,false from public.products where slug='drive-jeans-02-bootcut-dark-indigo'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1SoZXYM7daRNWscr7e0zF10eg1Y0IivPv')::uuid,id,'https://drive.google.com/thumbnail?id=1SoZXYM7daRNWscr7e0zF10eg1Y0IivPv&sz=w1200','Bootcut Dark Indigo Jeans accessories view',2,false from public.products where slug='drive-jeans-02-bootcut-dark-indigo'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-14D156B0tWjHflYy8NzvpriZClCnOn0DR')::uuid,id,'https://drive.google.com/thumbnail?id=14D156B0tWjHflYy8NzvpriZClCnOn0DR&sz=w1200','Bootcut Dark Indigo Jeans fabric view',3,false from public.products where slug='drive-jeans-02-bootcut-dark-indigo'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1dXypTEXnJ-EE4wM8KbA73r6cHDxpS8KD')::uuid,id,'https://drive.google.com/thumbnail?id=1dXypTEXnJ-EE4wM8KbA73r6cHDxpS8KD&sz=w1200','Bootcut Dark Indigo Jeans inner view',4,false from public.products where slug='drive-jeans-02-bootcut-dark-indigo'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1hsnNIfxhhTPwJ9cm6aEMtofelRptWIeL')::uuid,id,'https://drive.google.com/thumbnail?id=1hsnNIfxhhTPwJ9cm6aEMtofelRptWIeL&sz=w1200','Bootcut Dark Indigo Jeans bottom view',5,false from public.products where slug='drive-jeans-02-bootcut-dark-indigo'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1FsgSpDOs0r4rwszWKY78IiBIlgt2It0-')::uuid,id,'https://drive.google.com/thumbnail?id=1FsgSpDOs0r4rwszWKY78IiBIlgt2It0-&sz=w1200','Bootcut Dark Indigo Jeans waistband view',6,false from public.products where slug='drive-jeans-02-bootcut-dark-indigo'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-JEA-02-BOOTCUT-DARK-INDIGO-30')::uuid,id,'DRV-JEA-02-BOOTCUT-DARK-INDIGO-30','30','As shown','#111111',0 from public.products where slug='drive-jeans-02-bootcut-dark-indigo'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-JEA-02-BOOTCUT-DARK-INDIGO-32')::uuid,id,'DRV-JEA-02-BOOTCUT-DARK-INDIGO-32','32','As shown','#111111',0 from public.products where slug='drive-jeans-02-bootcut-dark-indigo'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-JEA-02-BOOTCUT-DARK-INDIGO-34')::uuid,id,'DRV-JEA-02-BOOTCUT-DARK-INDIGO-34','34','As shown','#111111',0 from public.products where slug='drive-jeans-02-bootcut-dark-indigo'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-JEA-02-BOOTCUT-DARK-INDIGO-36')::uuid,id,'DRV-JEA-02-BOOTCUT-DARK-INDIGO-36','36','As shown','#111111',0 from public.products where slug='drive-jeans-02-bootcut-dark-indigo'
on conflict (sku) do nothing;
insert into public.products (id,department_id,category_id,brand,name,slug,description,base_price,compare_at_price,sku,is_featured,is_active,rating_avg,rating_count)
select md5('shop13-drive-drive-jeans-03-bootcut-mid-blue')::uuid,d.id,c.id,'Manjit Collections','Bootcut Mid Blue Jeans','drive-jeans-03-bootcut-mid-blue','Bootcut Mid Blue Jeans from Manjit Collections. Front and back views shown.',1499,2199,'DRV-JEA-03-BOOTCUT-MID-BLUE',false,true,0,0
from public.departments d join public.categories c on c.department_id=d.id and c.slug='jeans' where d.slug='men'
on conflict (slug) do update set name=excluded.name,base_price=excluded.base_price,compare_at_price=excluded.compare_at_price,is_active=true;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1pH7nhyYzR18MocFRGsWodudmw8Ge6BXY')::uuid,id,'https://drive.google.com/thumbnail?id=1pH7nhyYzR18MocFRGsWodudmw8Ge6BXY&sz=w1200','Bootcut Mid Blue Jeans front view',0,true from public.products where slug='drive-jeans-03-bootcut-mid-blue'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-10iKBZlmIHW1ncuJgy2yJnENbVkzaeOf0')::uuid,id,'https://drive.google.com/thumbnail?id=10iKBZlmIHW1ncuJgy2yJnENbVkzaeOf0&sz=w1200','Bootcut Mid Blue Jeans back view',1,false from public.products where slug='drive-jeans-03-bootcut-mid-blue'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1l-qYAkM_AkkweUJEpRFjFiyO4JZpZaDl')::uuid,id,'https://drive.google.com/thumbnail?id=1l-qYAkM_AkkweUJEpRFjFiyO4JZpZaDl&sz=w1200','Bootcut Mid Blue Jeans accessories view',2,false from public.products where slug='drive-jeans-03-bootcut-mid-blue'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1PpYUXUju3t7sNGjuVdB-lLCk9-XJNnmt')::uuid,id,'https://drive.google.com/thumbnail?id=1PpYUXUju3t7sNGjuVdB-lLCk9-XJNnmt&sz=w1200','Bootcut Mid Blue Jeans fabric view',3,false from public.products where slug='drive-jeans-03-bootcut-mid-blue'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1obKjyZcwkDjJdYU3mKWMCP_6FAR0bkqV')::uuid,id,'https://drive.google.com/thumbnail?id=1obKjyZcwkDjJdYU3mKWMCP_6FAR0bkqV&sz=w1200','Bootcut Mid Blue Jeans inner view',4,false from public.products where slug='drive-jeans-03-bootcut-mid-blue'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1m4TduaOVpqp9AsYvXfmqHw-_28F-Tejq')::uuid,id,'https://drive.google.com/thumbnail?id=1m4TduaOVpqp9AsYvXfmqHw-_28F-Tejq&sz=w1200','Bootcut Mid Blue Jeans bottom view',5,false from public.products where slug='drive-jeans-03-bootcut-mid-blue'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
