-- FruitClub go-live (Saturday 28 Nov 2026).
-- Paste ALL of this into Supabase > SQL Editor > New query > Run. Safe to run more than once.

-- 1. Real shop locations (from Google Maps) and delivery area
update public.shops set name = '1 Town Rythu Bazar (beside police station)', lat = 16.715314, lng = 81.097146,
       radius_km = 4, open_time = '07:00', close_time = '21:00', is_open = true where id = '1town';
update public.shops set name = '2 Town Rythu Bazar (Pathebad)', lat = 16.709986, lng = 81.108408,
       radius_km = 4, open_time = '07:00', close_time = '21:00', is_open = true where id = '2town';

-- 2. Order rules: minimum order Rs 300, delivery Rs 30, free delivery above Rs 600
insert into public.settings (key, value) values
  ('min_order', '300'), ('delivery_fee', '30'), ('free_delivery_above', '600'), ('upi_id', '"Q800513737@ybl"')
on conflict (key) do update set value = excluded.value;

-- 3. App prices per kg = cost per kg (8% wastage) + 10% profit, from this week's bills.
--    Change any price later from the owner screen (Orders > Prices and stock).
insert into public.shop_products (shop_id, product_id, price, in_stock)
select s.id, v.product_id, v.price, v.in_stock
  from public.shops s
 cross join (values
   ('apple',        169, true),   -- Rs 3,530 box, 25 kg
   ('pomegranate',  176, true),   -- Rs 2,930 tray, 20 kg
   ('kamala',        75, true),   -- Rs 1,180 tray, 19 kg
   ('regipandu',     73, true),   -- Rs 60/kg
   ('black-grapes',  74, true),   -- Rs 680, 11 kg
   ('kiwi',         369, true),
   ('plum',         184, true),
   ('white-dragon', 164, true),
   ('pineapple',     61, true),
   ('muskmelon',     62, true),
   ('watermelon',    29, true),
   ('mosambi',       50, false),  -- not in stock this week
   ('red-dragon',   130, false),  -- not in stock this week
   ('avacado',       70, false)   -- sold per piece: set a piece price first, then turn it on
 ) as v(product_id, price, in_stock)
on conflict (shop_id, product_id) do update
  set price = excluded.price, in_stock = excluded.in_stock, updated_at = now();

-- 4. AFTER you have signed in once on the app with your Google account,
--    put your Gmail below and run ONLY these lines to make yourself the owner of both shops:
-- insert into public.staff (user_id, shop_id, role)
-- select u.id, s.id, 'owner' from auth.users u cross join public.shops s
--  where u.email = 'YOUR-GMAIL@gmail.com'
-- on conflict do nothing;
