-- Only public-facing information belongs here. Prices are whole rupiah.
create table public.cafe_profile (
  id boolean primary key default true check (id),
  address text not null check (length(trim(address)) between 5 and 250),
  opens_at time not null,
  closes_at time not null,
  whatsapp text not null check (whatsapp ~ '^\+[0-9 -]+$' and length(regexp_replace(whatsapp, '[^0-9]', '', 'g')) between 8 and 15),
  instagram text not null check (instagram ~ '^[a-zA-Z0-9_.]{1,30}$'),
  maps_url text not null check (maps_url ~ '^https://maps[.]app[.]goo[.]gl/[a-zA-Z0-9]+$'),
  grab_url text not null check (grab_url ~ '^https://app[.]grab[.]com/s/[a-zA-Z0-9]+$'),
  show_menu_photos boolean not null default true
);

create table public.menu_categories (
  id text primary key check (id ~ '^[a-z][a-z0-9_-]*$'),
  name_en text not null,
  name_id text not null,
  position integer not null,
  published boolean not null default false
);

create table public.menu_items (
  id bigint generated always as identity primary key,
  category_id text not null references public.menu_categories(id) on update cascade,
  name text not null check (length(trim(name)) between 1 and 120),
  price_idr integer not null check (price_idr > 0),
  large_price_idr integer check (large_price_idr >= price_idr),
  description_en text,
  description_id text,
  position integer not null default 100,
  available boolean not null default true,
  published boolean not null default false,
  unique (category_id, name)
);

alter table public.cafe_profile enable row level security;
alter table public.menu_categories enable row level security;
alter table public.menu_items enable row level security;

revoke all on public.cafe_profile, public.menu_categories, public.menu_items from public, anon, authenticated;
grant select on public.cafe_profile, public.menu_categories, public.menu_items to anon, authenticated;

create policy "Read cafe details" on public.cafe_profile
  for select to anon, authenticated using (true);
create policy "Read published categories" on public.menu_categories
  for select to anon, authenticated using (published);
create policy "Read published items in published categories" on public.menu_items
  for select to anon, authenticated using (
    published and category_id in (select id from public.menu_categories where published)
  );

-- One snapshot per page load. Explicit field lists keep future columns out of the response.
create function public.kaia_catalog() returns jsonb
language sql stable security invoker set search_path = ''
as $$
  select jsonb_build_object(
    'cafe', (select to_jsonb(c) from (
      select address, to_char(opens_at,'HH24:MI') as opens_at, to_char(closes_at,'HH24:MI') as closes_at,
             whatsapp, instagram, maps_url, grab_url, show_menu_photos
      from public.cafe_profile
    ) c),
    'categories', coalesce((
      select jsonb_agg(to_jsonb(g) - 'position' order by g.position, g.id)
      from (
        select c.id, c.position, c.name_en, c.name_id,
          jsonb_agg(jsonb_build_object(
            'name', i.name, 'price_idr', i.price_idr, 'large_price_idr', i.large_price_idr,
            'description_en', i.description_en, 'description_id', i.description_id,
            'available', i.available
          ) order by i.position, i.id) as items
        from public.menu_categories c
        join public.menu_items i on i.category_id = c.id
        where c.published and i.published
        group by c.id
      ) g
    ), '[]'::jsonb)
  );
$$;
revoke all on function public.kaia_catalog() from public, anon, authenticated;
grant execute on function public.kaia_catalog() to anon, authenticated;

insert into public.cafe_profile (address, opens_at, closes_at, whatsapp, instagram, maps_url, grab_url)
values (E'Citraland Gama City\nR6 No. 77, Medan', '07:00', '22:00', '+62 812-6514-7219',
        'kaiacoffee.mdn', 'https://maps.app.goo.gl/T3ybXa2qWhctjuzF6', 'https://app.grab.com/s/vDmmNOkV');

insert into public.menu_categories (id, name_en, name_id, position, published) values
('coffee','Coffee','Kopi',10,true),
('avocado','Avocado','Alpukat',20,true),
('refreshment','Tea & refreshment','Teh & minuman segar',30,true),
('dairy','Dairy','Minuman susu',40,true),
('relax','Relax tea','Teh relaksasi',50,true),
('extras','Extras','Tambahan',60,true),
('sets','Sets','Paket',70,true),
('snacks','Snacks','Camilan',80,true),
('toast','Toast','Roti panggang',90,true),
('beer','Beer','Bir',100,true);

-- Transcribed from assets/menu-1.webp and assets/menu-2.webp. R/L are separate prices.
insert into public.menu_items (category_id, position, name, price_idr, large_price_idr, published) values
('coffee',1,'Espresso',15000,null,true),
('coffee',2,'Espresso Sanger',19000,null,true),
('coffee',3,'Americano',17000,21000,true),
('coffee',4,'LongBlack',17000,21000,true),
('coffee',5,'Shaken Honey LongBlack',23000,27000,true),
('coffee',6,'Kosu KAIA',20000,25000,true),
('coffee',7,'Cafe Latte',24000,29000,true),
('coffee',8,'Cappuccino',24000,29000,true),
('coffee',9,'Asian Dolce Latte',24000,29000,true),
('coffee',10,'Latte Aren',25000,30000,true),
('coffee',11,'Mocha',27000,33000,true),
('coffee',12,'Dirty Matcha',27000,33000,true),
('coffee',13,'Caramel Macchiato',28000,35000,true),
('coffee',14,'Caramel Latte',27000,33000,true),
('coffee',15,'Hazelnut Latte',27000,33000,true),
('coffee',16,'Pandan Latte',27000,33000,true),
('avocado',1,'Avocado Ori',24000,null,true),
('avocado',2,'Avocado Aren',29000,null,true),
('avocado',3,'Avocado Milo',29000,null,true),
('avocado',4,'Avocado Coffee',29000,null,true),
('avocado',5,'Float (+)',5000,null,true),
('refreshment',1,'Regular Tea',8000,null,true),
('refreshment',2,'Lemon Water',10000,null,true),
('refreshment',3,'Lemon Tea',16000,null,true),
('refreshment',4,'Honey Lemon',22000,null,true),
('refreshment',5,'Honey Lemon Tea',22000,null,true),
('refreshment',6,'Lychee Tea',18000,22000,true),
('refreshment',7,'Mango Tea',18000,22000,true),
('refreshment',8,'Peach Tea',18000,22000,true),
('refreshment',9,'Pandan Tea',18000,22000,true),
('refreshment',10,'Summer Mango',25000,30000,true),
('refreshment',11,'Summer Lychee',25000,30000,true),
('refreshment',12,'Summer Peach',25000,30000,true),
('refreshment',13,'Blue Sky',25000,30000,true),
('refreshment',14,'Sparkling Lemon',18000,22000,true),
('refreshment',15,'Passion Fruit',15000,18000,true),
('dairy',1,'Matcha Latte',26000,32000,true),
('dairy',2,'Matcha Caramel',28000,34000,true),
('dairy',3,'Chocolicious',26000,32000,true),
('dairy',4,'Hazelicious',28000,34000,true),
('dairy',5,'EarlGrey MilkTea',20000,24000,true),
('dairy',6,'KAIA MilkTea',23000,27000,true),
('dairy',7,'Milo Latte',22000,26000,true),
('dairy',8,'Milo',20000,null,true),
('relax',1,'Chamomile',18000,null,true),
('relax',2,'Earl Grey',18000,null,true),
('extras',1,'Mineral Water',8000,null,true),
('extras',2,'Air Putih',4000,null,true),
('extras',3,'Extra Shoot',6000,null,true),
('extras',4,'Aren',5000,null,true),
('extras',5,'SKM',5000,null,true),
('snacks',1,'French Fries',15000,null,true),
('snacks',2,'Risol (3 pcs)',28000,null,true),
('snacks',3,'Pisang Goreng',20000,null,true),
('snacks',4,'Pisang Goreng ChocoCheese',25000,null,true),
('snacks',5,'Pudding Telur',16000,null,true),
('snacks',6,'Chicken Nuggets',25000,null,true),
('toast',1,'Choco Toast',15000,null,true),
('toast',2,'Cheese Toast',15000,null,true),
('toast',3,'ChocoCheese Toast',20000,null,true),
('toast',4,'Kaya Toast',15000,null,true),
('toast',5,'Peanut Butter Toast',20000,null,true),
('beer',1,'Heineken',50000,null,true);

insert into public.menu_items (category_id, position, name, price_idr, description_en, description_id, published) values
('sets',1,'Toast Set',36000,
 'Any toast, two eggs (Pudding Telur) and a choice of Regular Tea, Milo, Americano, LongBlack, Espresso Sanger or Kosu KAIA.',
 'Roti panggang pilihan, Pudding Telur (2 butir) dan pilihan Regular Tea, Milo, Americano, LongBlack, Espresso Sanger atau Kosu KAIA.',true),
('sets',2,'Pudding Set',25000,
 'Two eggs (Pudding Telur) and a choice of Milo, Americano, LongBlack, Espresso Sanger or Kosu Glory.',
 'Pudding Telur (2 butir) dan pilihan Milo, Americano, LongBlack, Espresso Sanger atau Kosu Glory.',true);
