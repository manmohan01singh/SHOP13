-- Kids products renamed to match their garment-only photos.
update public.products set name = 'Kids'' Hoodie Set',
  description = 'Hoodie and shorts set with a cosy lined hood.'
  where slug = 'kids-winter-jacket';
update public.products set name = 'Girls'' Pink Dress',
  description = 'Soft pink sleeveless dress with a gathered skirt.'
  where slug = 'kids-checked-shirt';
update public.products set name = 'Girls'' Festive Dress',
  description = 'Festive pink dress with a gathered skirt.'
  where slug = 'kids-girls-party-frock';
