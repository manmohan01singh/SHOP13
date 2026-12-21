on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1lPGG6i83pohXMLuWfzijaiETWMikjZUM')::uuid,id,'https://drive.google.com/thumbnail?id=1lPGG6i83pohXMLuWfzijaiETWMikjZUM&sz=w1200','Half Grey Armhole Jacket collar view',4,false from public.products where slug='drive-jackets-12-half-grey-armhole'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1A6DooqBHY2wqLN_6iRnJWWb5NF0GXdhI')::uuid,id,'https://drive.google.com/thumbnail?id=1A6DooqBHY2wqLN_6iRnJWWb5NF0GXdhI&sz=w1200','Half Grey Armhole Jacket fabric view',5,false from public.products where slug='drive-jackets-12-half-grey-armhole'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-12ry7bJWhWx0G_Ra2Mk4PpTQhY6SmlZZt')::uuid,id,'https://drive.google.com/thumbnail?id=12ry7bJWhWx0G_Ra2Mk4PpTQhY6SmlZZt&sz=w1200','Half Grey Armhole Jacket inner view',6,false from public.products where slug='drive-jackets-12-half-grey-armhole'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-JAC-12-HALF-GREY-ARMHOLE-S')::uuid,id,'DRV-JAC-12-HALF-GREY-ARMHOLE-S','S','As shown','#111111',0 from public.products where slug='drive-jackets-12-half-grey-armhole'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-JAC-12-HALF-GREY-ARMHOLE-M')::uuid,id,'DRV-JAC-12-HALF-GREY-ARMHOLE-M','M','As shown','#111111',0 from public.products where slug='drive-jackets-12-half-grey-armhole'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-JAC-12-HALF-GREY-ARMHOLE-L')::uuid,id,'DRV-JAC-12-HALF-GREY-ARMHOLE-L','L','As shown','#111111',0 from public.products where slug='drive-jackets-12-half-grey-armhole'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-JAC-12-HALF-GREY-ARMHOLE-XL')::uuid,id,'DRV-JAC-12-HALF-GREY-ARMHOLE-XL','XL','As shown','#111111',0 from public.products where slug='drive-jackets-12-half-grey-armhole'
on conflict (sku) do nothing;
insert into public.products (id,department_id,category_id,brand,name,slug,description,base_price,compare_at_price,sku,is_featured,is_active,rating_avg,rating_count)
select md5('shop13-drive-drive-jackets-13-half-sage-green-armhole')::uuid,d.id,c.id,'Manjit Collections','Half Sage Green Armhole Jacket','drive-jackets-13-half-sage-green-armhole','Half Sage Green Armhole Jacket from Manjit Collections. Front and back views shown.',2499,3499,'DRV-JAC-13-HALF-SAGE-GREEN-ARMHOLE',false,true,0,0
from public.departments d join public.categories c on c.department_id=d.id and c.slug='jackets' where d.slug='men'
on conflict (slug) do update set name=excluded.name,base_price=excluded.base_price,compare_at_price=excluded.compare_at_price,is_active=true;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1XNI2eWC4-vY8YPMO0Gpv5gfi1sBQNDWZ')::uuid,id,'https://drive.google.com/thumbnail?id=1XNI2eWC4-vY8YPMO0Gpv5gfi1sBQNDWZ&sz=w1200','Half Sage Green Armhole Jacket front view',0,true from public.products where slug='drive-jackets-13-half-sage-green-armhole'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1ExoJy1ZUVcNHEb4iYvX91aGNLrcmdno0')::uuid,id,'https://drive.google.com/thumbnail?id=1ExoJy1ZUVcNHEb4iYvX91aGNLrcmdno0&sz=w1200','Half Sage Green Armhole Jacket front view',1,false from public.products where slug='drive-jackets-13-half-sage-green-armhole'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1uxkcbs4HqW0BXa_ricAQZflG1gteDmpm')::uuid,id,'https://drive.google.com/thumbnail?id=1uxkcbs4HqW0BXa_ricAQZflG1gteDmpm&sz=w1200','Half Sage Green Armhole Jacket back view',2,false from public.products where slug='drive-jackets-13-half-sage-green-armhole'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1q_bB4UwyCebbuTVMHMkr2onyivu448AF')::uuid,id,'https://drive.google.com/thumbnail?id=1q_bB4UwyCebbuTVMHMkr2onyivu448AF&sz=w1200','Half Sage Green Armhole Jacket accessories view',3,false from public.products where slug='drive-jackets-13-half-sage-green-armhole'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1VeqVkQBiyJL2bMAr5PBc6mDUee6isorL')::uuid,id,'https://drive.google.com/thumbnail?id=1VeqVkQBiyJL2bMAr5PBc6mDUee6isorL&sz=w1200','Half Sage Green Armhole Jacket collar view',4,false from public.products where slug='drive-jackets-13-half-sage-green-armhole'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1LJP6LgzDrZ9KuiwhZNY7BAm4ytQCmSv1')::uuid,id,'https://drive.google.com/thumbnail?id=1LJP6LgzDrZ9KuiwhZNY7BAm4ytQCmSv1&sz=w1200','Half Sage Green Armhole Jacket fabric view',5,false from public.products where slug='drive-jackets-13-half-sage-green-armhole'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1GeLFTxiHqisSYlKeuHcC9dcWqkP3U1aZ')::uuid,id,'https://drive.google.com/thumbnail?id=1GeLFTxiHqisSYlKeuHcC9dcWqkP3U1aZ&sz=w1200','Half Sage Green Armhole Jacket inner view',6,false from public.products where slug='drive-jackets-13-half-sage-green-armhole'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-JAC-13-HALF-SAGE-GREEN-ARMHOLE-S')::uuid,id,'DRV-JAC-13-HALF-SAGE-GREEN-ARMHOLE-S','S','As shown','#111111',0 from public.products where slug='drive-jackets-13-half-sage-green-armhole'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-JAC-13-HALF-SAGE-GREEN-ARMHOLE-M')::uuid,id,'DRV-JAC-13-HALF-SAGE-GREEN-ARMHOLE-M','M','As shown','#111111',0 from public.products where slug='drive-jackets-13-half-sage-green-armhole'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-JAC-13-HALF-SAGE-GREEN-ARMHOLE-L')::uuid,id,'DRV-JAC-13-HALF-SAGE-GREEN-ARMHOLE-L','L','As shown','#111111',0 from public.products where slug='drive-jackets-13-half-sage-green-armhole'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-JAC-13-HALF-SAGE-GREEN-ARMHOLE-XL')::uuid,id,'DRV-JAC-13-HALF-SAGE-GREEN-ARMHOLE-XL','XL','As shown','#111111',0 from public.products where slug='drive-jackets-13-half-sage-green-armhole'
on conflict (sku) do nothing;
insert into public.products (id,department_id,category_id,brand,name,slug,description,base_price,compare_at_price,sku,is_featured,is_active,rating_avg,rating_count)
select md5('shop13-drive-drive-jackets-14-half-royal-navy-armhole')::uuid,d.id,c.id,'Manjit Collections','Half Royal Navy Armhole Jacket','drive-jackets-14-half-royal-navy-armhole','Half Royal Navy Armhole Jacket from Manjit Collections. Front and back views shown.',2499,3499,'DRV-JAC-14-HALF-ROYAL-NAVY-ARMHOLE',false,true,0,0
from public.departments d join public.categories c on c.department_id=d.id and c.slug='jackets' where d.slug='men'
on conflict (slug) do update set name=excluded.name,base_price=excluded.base_price,compare_at_price=excluded.compare_at_price,is_active=true;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1rvWTrDwEL-7ZSXHnXdYW3zIzTgRJovtO')::uuid,id,'https://drive.google.com/thumbnail?id=1rvWTrDwEL-7ZSXHnXdYW3zIzTgRJovtO&sz=w1200','Half Royal Navy Armhole Jacket front view',0,true from public.products where slug='drive-jackets-14-half-royal-navy-armhole'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1BvH2Fh1nqEETy9Po9rH632lGusjfJWLd')::uuid,id,'https://drive.google.com/thumbnail?id=1BvH2Fh1nqEETy9Po9rH632lGusjfJWLd&sz=w1200','Half Royal Navy Armhole Jacket front view',1,false from public.products where slug='drive-jackets-14-half-royal-navy-armhole'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1i1UHpH8pQ811uG3zzmCemwsjTiOL7nIX')::uuid,id,'https://drive.google.com/thumbnail?id=1i1UHpH8pQ811uG3zzmCemwsjTiOL7nIX&sz=w1200','Half Royal Navy Armhole Jacket back view',2,false from public.products where slug='drive-jackets-14-half-royal-navy-armhole'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1du_Qu1BbuxMehqtIlZLYxmY0mbaHDgYk')::uuid,id,'https://drive.google.com/thumbnail?id=1du_Qu1BbuxMehqtIlZLYxmY0mbaHDgYk&sz=w1200','Half Royal Navy Armhole Jacket accessories view',3,false from public.products where slug='drive-jackets-14-half-royal-navy-armhole'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1zlt4nU-buugTNRlCvRMRz7L2bXBGBy3V')::uuid,id,'https://drive.google.com/thumbnail?id=1zlt4nU-buugTNRlCvRMRz7L2bXBGBy3V&sz=w1200','Half Royal Navy Armhole Jacket collar view',4,false from public.products where slug='drive-jackets-14-half-royal-navy-armhole'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1dHq0F-ZktQbROv_n2FF1aiwjymkVr7XK')::uuid,id,'https://drive.google.com/thumbnail?id=1dHq0F-ZktQbROv_n2FF1aiwjymkVr7XK&sz=w1200','Half Royal Navy Armhole Jacket fabric view',5,false from public.products where slug='drive-jackets-14-half-royal-navy-armhole'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_images (id,product_id,storage_path,alt_text,sort_order,is_primary)
select md5('shop13-drive-img-1LSAIqIiHyLahF2b2mAbI_Ot5q9palz3A')::uuid,id,'https://drive.google.com/thumbnail?id=1LSAIqIiHyLahF2b2mAbI_Ot5q9palz3A&sz=w1200','Half Royal Navy Armhole Jacket inner view',6,false from public.products where slug='drive-jackets-14-half-royal-navy-armhole'
on conflict (product_id,storage_path) do update set sort_order=excluded.sort_order,is_primary=excluded.is_primary;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-JAC-14-HALF-ROYAL-NAVY-ARMHOLE-S')::uuid,id,'DRV-JAC-14-HALF-ROYAL-NAVY-ARMHOLE-S','S','As shown','#111111',0 from public.products where slug='drive-jackets-14-half-royal-navy-armhole'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-JAC-14-HALF-ROYAL-NAVY-ARMHOLE-M')::uuid,id,'DRV-JAC-14-HALF-ROYAL-NAVY-ARMHOLE-M','M','As shown','#111111',0 from public.products where slug='drive-jackets-14-half-royal-navy-armhole'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
select md5('shop13-drive-var-DRV-JAC-14-HALF-ROYAL-NAVY-ARMHOLE-L')::uuid,id,'DRV-JAC-14-HALF-ROYAL-NAVY-ARMHOLE-L','L','As shown','#111111',0 from public.products where slug='drive-jackets-14-half-royal-navy-armhole'
on conflict (sku) do nothing;
insert into public.product_variants (id,product_id,sku,size,colour_name,colour_hex,price_delta)
