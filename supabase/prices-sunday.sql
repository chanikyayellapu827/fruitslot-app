-- FruitClub prices for Sunday 29 Nov 2026 (from Saturday's Giri and PPR bills).
-- Run AFTER go-live.sql. Paste all into Supabase > SQL Editor > Run. Safe to run more than once.
-- App price per kg = cost per kg (8% wastage) + 10% profit.

-- New fruits this week
insert into public.products (id, name, name_te, unit, step, sort) values
  ('custard-apple', 'Custard apple', 'సీతాఫలం',   'kg', 0.5, 140),
  ('apple-ber',     'Apple ber',     'ఆపిల్ బేర్', 'kg', 0.5, 150),
  ('persimmon',     'Persimmon',     null,         'kg', 0.5, 160),
  ('redglobe',      'Red grapes',    null,         'kg', 0.5, 55)
on conflict (id) do nothing;

insert into public.shop_products (shop_id, product_id, price, in_stock)
select s.id, v.product_id, v.price, true
  from public.shops s
 cross join (values
   ('apple',         184),   -- Rs 3,800 box, 25 kg
   ('pomegranate',   164),   -- Giri Rs 2,400 (18 kg) and PPR Rs 2,700 (20 kg)
   ('kamala',         78),   -- Rs 1,200, 19 kg
   ('regipandu',      73),   -- Rs 60/kg
   ('custard-apple',  77),   -- Rs 1,250, 20 kg
   ('apple-ber',      77),   -- Rs 1,250, 20 kg
   ('black-grapes',   80),   -- Rs 500, 8 kg
   ('muskmelon',      60),
   ('watermelon',     28),
   ('pineapple',      62),
   ('persimmon',      53),
   ('redglobe',      342),
   ('plum',          177)
 ) as v(product_id, price)
on conflict (shop_id, product_id) do update
  set price = excluded.price, in_stock = true, updated_at = now();
