-- Run in the SQL Editor. All test edits are rolled back.
begin;
insert into public.menu_categories (id, name_en, name_id, position, published) values
  ('testhidden','Hidden','Hidden',999,false),
  ('testvisible','Visible','Visible',999,true);
insert into public.menu_items (category_id,name,price_idr,published) values
  ('testhidden','Hidden group',10000,true),
  ('testvisible','Draft',10000,false),
  ('testvisible','Live',10000,true);
update public.menu_items set price_idr = 12345 where category_id = 'testvisible' and name = 'Live';

set local role anon;
do $$
declare
  snapshot jsonb := public.kaia_catalog();
  role_name text;
  rel text;
begin
  foreach role_name in array array['anon','authenticated'] loop
    foreach rel in array array['public.cafe_profile','public.menu_items','public.menu_categories'] loop
      if has_table_privilege(role_name, rel, 'INSERT, UPDATE, DELETE, TRUNCATE') then
        raise exception 'Unexpected write privileges on % for %', rel, role_name;
      end if;
    end loop;
  end loop;
  if exists (select from public.menu_items where category_id = 'testhidden' or not published)
     or exists (select from public.menu_categories where not published)
     or snapshot @? '$.categories[*] ? (@.id == "testhidden")'
     or snapshot @? '$.categories[*] ? (@.id == "testvisible").items[*] ? (@.name == "Draft")' then
    raise exception 'Unpublished data visible';
  end if;
  if not snapshot @? '$.categories[*] ? (@.id == "testvisible").items[*] ? (@.name == "Live" && @.price_idr == 12345)' then
    raise exception 'Published price change missing';
  end if;
end;
$$;
select 'OK' as catalog_access;
rollback;
