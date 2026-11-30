-- Ya aplicado en Supabase. Panel v2: stock, descuento, accesorios, envíos, modelos iPhone 11 a 18 Pro Max.
alter table public.products
  add column stock int not null default 0 check (stock >= 0),
  add column discount_pct int not null default 0 check (discount_pct between 0 and 90);
alter table public.categories add column accessory boolean not null default false;
alter table public.stores add column shipping jsonb not null default
  '{"options":[{"label":"Retiro en local","price":0},{"label":"Envío a domicilio","price":4500}],"free_from":0,"note":""}'::jsonb;

drop function if exists public.create_store(text, text, text);
create function public.create_store(p_name text, p_slug text, p_logo text default null, p_whatsapp text default null)
returns uuid language plpgsql security definer set search_path = '' as $$
declare sid uuid; c_sil uuid; c_dis uuid; c_mag uuid; mids uuid[];
begin
  if auth.uid() is null then raise exception 'Necesitás iniciar sesión'; end if;
  insert into public.stores(owner_id, slug, name, logo_text, whatsapp)
    values (auth.uid(), p_slug, p_name, coalesce(p_logo, p_name), p_whatsapp) returning id into sid;
  insert into public.categories(store_id, name, try_on, accessory, sort) values (sid, 'Silicona', true, false, 0) returning id into c_sil;
  insert into public.categories(store_id, name, try_on, accessory, sort) values (sid, 'Diseño', true, false, 1) returning id into c_dis;
  insert into public.categories(store_id, name, try_on, accessory, sort) values (sid, 'Magnetic/Transp.', true, false, 2) returning id into c_mag;
  insert into public.categories(store_id, name, try_on, accessory, sort) values (sid, 'Accesorios', false, true, 3);
  insert into public.phone_models(store_id, name, sort)
    select sid, n, o from unnest(array[
      'iPhone 11','iPhone 11 Pro','iPhone 11 Pro Max','iPhone 12','iPhone 12 Pro','iPhone 12 Pro Max',
      'iPhone 13','iPhone 13 Pro','iPhone 13 Pro Max','iPhone 14','iPhone 14 Pro','iPhone 14 Pro Max',
      'iPhone 15','iPhone 15 Pro','iPhone 15 Pro Max','iPhone 16','iPhone 16 Pro','iPhone 16 Pro Max',
      'iPhone 17','iPhone 17 Pro','iPhone 17 Pro Max','iPhone 18 Pro','iPhone 18 Pro Max']) with ordinality as t(n, o);
  select array_agg(id order by sort) into mids from public.phone_models where store_id = sid;
  insert into public.products(store_id, category_id, name, code, price, stock, look, image_key, compat_model_ids) values
    (sid, c_sil, 'Rosa Chicle', 'FC-001', 13500, 10, 'photo', 'rosa', mids),
    (sid, c_sil, 'Cian', 'FC-002', 12900, 10, 'photo', 'cian', mids),
    (sid, c_sil, 'Naranja Flúor', 'FC-003', 12900, 10, 'photo', 'naranja', mids),
    (sid, c_sil, 'Verde Agua', 'FC-004', 12900, 10, 'photo', 'verdeagua', mids),
    (sid, c_sil, 'Verde Inglés', 'FC-005', 12900, 10, 'photo', 'verdeingles', mids),
    (sid, c_dis, 'Animal Print', 'FC-006', 14900, 10, 'photo', 'animal', mids),
    (sid, c_dis, 'Rayas Blanco y Negro', 'FC-007', 14500, 10, 'photo', 'rayas', mids),
    (sid, c_mag, 'Cristal', 'FC-008', 9900, 10, 'transp', null, mids);
  return sid;
end $$;
revoke execute on function public.create_store(text, text, text, text) from public, anon;
grant execute on function public.create_store(text, text, text, text) to authenticated;
