select md5('shop13-drive-img-1KJIcxSv9IGe5zYin8fHwPRpd7ytdXGwe')::uuid,id,'https://drive.google.com/thumbnail?id=1KJIcxSv9IGe5zYin8fHwPRpd7ytdXGwe&sz=w1200','Tan Navy Jacket collar view',4,false from public.products where slug='drive-jackets-02-tan-navy'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1-zsqEq1vxxiBh8i8pa6_a_s1Et21tvUM')::uuid,id,'https://drive.google.com/thumbnail?id=1-zsqEq1vxxiBh8i8pa6_a_s1Et21tvUM&sz=w1200','Tan Navy Jacket cuff view',5,false from public.products where slug='drive-jackets-02-tan-navy'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1Bde7y_xqciCLGY2e38xUsdEPVYSxkfj0')::uuid,id,'https://drive.google.com/thumbnail?id=1Bde7y_xqciCLGY2e38xUsdEPVYSxkfj0&sz=w1200','Tan Navy Jacket fabric view',6,false from public.products where slug='drive-jackets-02-tan-navy'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1iD7iNJHtBL7O8BSB38Nuwlo4TqOR9Fwh')::uuid,id,'https://drive.google.com/thumbnail?id=1iD7iNJHtBL7O8BSB38Nuwlo4TqOR9Fwh&sz=w1200','Tan Navy Jacket inner view',7,false from public.products where slug='drive-jackets-02-tan-navy'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-JAC-02-TAN-NAVY-S')::uuid,id,'DRV-JAC-02-TAN-NAVY-S','S','As shown','#111111',0 from public.products where slug='drive-jackets-02-tan-navy'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-JAC-02-TAN-NAVY-M')::uuid,id,'DRV-JAC-02-TAN-NAVY-M','M','As shown','#111111',0 from public.products where slug='drive-jackets-02-tan-navy'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-JAC-02-TAN-NAVY-L')::uuid,id,'DRV-JAC-02-TAN-NAVY-L','L','As shown','#111111',0 from public.products where slug='drive-jackets-02-tan-navy'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-JAC-02-TAN-NAVY-XL')::uuid,id,'DRV-JAC-02-TAN-NAVY-XL','XL','As shown','#111111',0 from public.products where slug='drive-jackets-02-tan-navy'
on conflict (sku) do nothing;
insert into public.products (id,department_id,category_id,brand,name,slug,description,base_price,compare_at_price,sku,is_featured,is_active,rating_avg,rating_count)
select md5('shop13-drive-drive-jackets-03-grey-black')::uuid,d.id,c.id,'Manjit Collections','Grey Black Jacket','drive-jackets-03-grey-black','Grey Black Jacket from Manjit Collections. Front and back views shown.',2499,3499,'DRV-JAC-03-GREY-BLACK',false,true,0,0
from public.departments d join public.categories c on c.department_id=d.id and c.slug='jackets' where d.slug='men'
on conflict (slug) do update set name=excluded.name,base_price=excluded.base_price,compare_at_price=excluded.compare_at_price,is_active=true;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1X63uMlqFlZPZ983kVxFQOzKIUJ0QsJOT')::uuid,id,'https://drive.google.com/thumbnail?id=1X63uMlqFlZPZ983kVxFQOzKIUJ0QsJOT&sz=w1200','Grey Black Jacket front view',0,true from public.products where slug='drive-jackets-03-grey-black'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1sTt8vnHjRJLfzMKBr92IGB2bZeZvZsee')::uuid,id,'https://drive.google.com/thumbnail?id=1sTt8vnHjRJLfzMKBr92IGB2bZeZvZsee&sz=w1200','Grey Black Jacket photoshoot view',1,false from public.products where slug='drive-jackets-03-grey-black'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1bGqEUzKZS9r4dLF6PRYNZzyyFNUy4LhN')::uuid,id,'https://drive.google.com/thumbnail?id=1bGqEUzKZS9r4dLF6PRYNZzyyFNUy4LhN&sz=w1200','Grey Black Jacket back view',2,false from public.products where slug='drive-jackets-03-grey-black'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1UYwsS541Rf3YdAUNpQmCpPvW8f8m-ve6')::uuid,id,'https://drive.google.com/thumbnail?id=1UYwsS541Rf3YdAUNpQmCpPvW8f8m-ve6&sz=w1200','Grey Black Jacket accessories view',3,false from public.products where slug='drive-jackets-03-grey-black'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1K1zhARnIBIPqmRfADXx1ilfoBdt_vI1G')::uuid,id,'https://drive.google.com/thumbnail?id=1K1zhARnIBIPqmRfADXx1ilfoBdt_vI1G&sz=w1200','Grey Black Jacket collar view',4,false from public.products where slug='drive-jackets-03-grey-black'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1Cp7j2IPZ7otCGyXft21uZpreOjZHAzr3')::uuid,id,'https://drive.google.com/thumbnail?id=1Cp7j2IPZ7otCGyXft21uZpreOjZHAzr3&sz=w1200','Grey Black Jacket cuff view',5,false from public.products where slug='drive-jackets-03-grey-black'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1dpgcps3XHjmlcZcYr3L5-GDq-juzQbjd')::uuid,id,'https://drive.google.com/thumbnail?id=1dpgcps3XHjmlcZcYr3L5-GDq-juzQbjd&sz=w1200','Grey Black Jacket fabric view',6,false from public.products where slug='drive-jackets-03-grey-black'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1-4y__--8GCM2b9M99ctWKOnxb9O3EYVR')::uuid,id,'https://drive.google.com/thumbnail?id=1-4y__--8GCM2b9M99ctWKOnxb9O3EYVR&sz=w1200','Grey Black Jacket inner view',7,false from public.products where slug='drive-jackets-03-grey-black'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-JAC-03-GREY-BLACK-S')::uuid,id,'DRV-JAC-03-GREY-BLACK-S','S','As shown','#111111',0 from public.products where slug='drive-jackets-03-grey-black'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-JAC-03-GREY-BLACK-M')::uuid,id,'DRV-JAC-03-GREY-BLACK-M','M','As shown','#111111',0 from public.products where slug='drive-jackets-03-grey-black'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-JAC-03-GREY-BLACK-L')::uuid,id,'DRV-JAC-03-GREY-BLACK-L','L','As shown','#111111',0 from public.products where slug='drive-jackets-03-grey-black'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-JAC-03-GREY-BLACK-XL')::uuid,id,'DRV-JAC-03-GREY-BLACK-XL','XL','As shown','#111111',0 from public.products where slug='drive-jackets-03-grey-black'
on conflict (sku) do nothing;
insert into public.products (id,department_id,category_id,brand,name,slug,description,base_price,compare_at_price,sku,is_featured,is_active,rating_avg,rating_count)
select md5('shop13-drive-drive-jackets-04-black-olive')::uuid,d.id,c.id,'Manjit Collections','Black Olive Jacket','drive-jackets-04-black-olive','Black Olive Jacket from Manjit Collections. Front and back views shown.',2499,3499,'DRV-JAC-04-BLACK-OLIVE',false,true,0,0
from public.departments d join public.categories c on c.department_id=d.id and c.slug='jackets' where d.slug='men'
on conflict (slug) do update set name=excluded.name,base_price=excluded.base_price,compare_at_price=excluded.compare_at_price,is_active=true;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-10mYH7oMe0aNUqLyVTsKjBzAPVTintriO')::uuid,id,'https://drive.google.com/thumbnail?id=10mYH7oMe0aNUqLyVTsKjBzAPVTintriO&sz=w1200','Black Olive Jacket front view',0,true from public.products where slug='drive-jackets-04-black-olive'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1VKIFxBRC0fmGuK8ccChbqBolQaKPY99v')::uuid,id,'https://drive.google.com/thumbnail?id=1VKIFxBRC0fmGuK8ccChbqBolQaKPY99v&sz=w1200','Black Olive Jacket photoshoot view',1,false from public.products where slug='drive-jackets-04-black-olive'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1qhPWzrwqG-VrT---a2n3766DqOz6PRNv')::uuid,id,'https://drive.google.com/thumbnail?id=1qhPWzrwqG-VrT---a2n3766DqOz6PRNv&sz=w1200','Black Olive Jacket back view',2,false from public.products where slug='drive-jackets-04-black-olive'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1E98gyG4o3p9gAnQVniCtti0QTOHCjQWk')::uuid,id,'https://drive.google.com/thumbnail?id=1E98gyG4o3p9gAnQVniCtti0QTOHCjQWk&sz=w1200','Black Olive Jacket accessories view',3,false from public.products where slug='drive-jackets-04-black-olive'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1UDuDxlLVRu8CV6EJFjkzrXrjavPOlunk')::uuid,id,'https://drive.google.com/thumbnail?id=1UDuDxlLVRu8CV6EJFjkzrXrjavPOlunk&sz=w1200','Black Olive Jacket collar view',4,false from public.products where slug='drive-jackets-04-black-olive'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1TlmZ_uXMXzEkGEn6gkg4p6wgQCGs_UXb')::uuid,id,'https://drive.google.com/thumbnail?id=1TlmZ_uXMXzEkGEn6gkg4p6wgQCGs_UXb&sz=w1200','Black Olive Jacket cuff view',5,false from public.products where slug='drive-jackets-04-black-olive'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1PKxrkwtlltnVUpnm-tkfttkP90BktwCp')::uuid,id,'https://drive.google.com/thumbnail?id=1PKxrkwtlltnVUpnm-tkfttkP90BktwCp&sz=w1200','Black Olive Jacket fabric view',6,false from public.products where slug='drive-jackets-04-black-olive'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1uUT73pRVZ6nzmCeP8yYOhLfBZDfM-se2')::uuid,id,'https://drive.google.com/thumbnail?id=1uUT73pRVZ6nzmCeP8yYOhLfBZDfM-se2&sz=w1200','Black Olive Jacket inner view',7,false from public.products where slug='drive-jackets-04-black-olive'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-JAC-04-BLACK-OLIVE-S')::uuid,id,'DRV-JAC-04-BLACK-OLIVE-S','S','As shown','#111111',0 from public.products where slug='drive-jackets-04-black-olive'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-JAC-04-BLACK-OLIVE-M')::uuid,id,'DRV-JAC-04-BLACK-OLIVE-M','M','As shown','#111111',0 from public.products where slug='drive-jackets-04-black-olive'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-JAC-04-BLACK-OLIVE-L')::uuid,id,'DRV-JAC-04-BLACK-OLIVE-L','L','As shown','#111111',0 from public.products where slug='drive-jackets-04-black-olive'
on conflict (sku) do nothing;
