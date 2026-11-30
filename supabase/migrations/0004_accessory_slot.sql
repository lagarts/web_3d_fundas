-- 0004: ubicación del accesorio sobre el celular + correas de ejemplo en create_store.
-- Ejecutar en Supabase > SQL Editor (pegar todo y tocar Run).
alter table public.products add column if not exists slot text not null default 'center' check (slot in ('center','bottom'));

create or replace function public.create_store(p_name text, p_slug text, p_logo text default null, p_whatsapp text default null)
returns uuid language plpgsql security definer set search_path = '' as $$
declare sid uuid; c_sil uuid; c_dis uuid; c_mag uuid; c_acc uuid; mids uuid[];
begin
  if auth.uid() is null then raise exception 'Necesitás iniciar sesión'; end if;
  insert into public.stores(owner_id, slug, name, logo_text, whatsapp)
    values (auth.uid(), p_slug, p_name, coalesce(p_logo, p_name), p_whatsapp) returning id into sid;
  insert into public.categories(store_id, name, try_on, accessory, sort) values (sid, 'Silicona', true, false, 0) returning id into c_sil;
  insert into public.categories(store_id, name, try_on, accessory, sort) values (sid, 'Diseño', true, false, 1) returning id into c_dis;
  insert into public.categories(store_id, name, try_on, accessory, sort) values (sid, 'Magnetic/Transp.', true, false, 2) returning id into c_mag;
  insert into public.categories(store_id, name, try_on, accessory, sort) values (sid, 'Accesorios', false, true, 3) returning id into c_acc;
  insert into public.phone_models(store_id, name, sort)
    select sid, n, o from unnest(array[
      'iPhone 11','iPhone 11 Pro','iPhone 11 Pro Max','iPhone 12','iPhone 12 Pro','iPhone 12 Pro Max',
      'iPhone 13','iPhone 13 Pro','iPhone 13 Pro Max','iPhone 14','iPhone 14 Pro','iPhone 14 Pro Max',
      'iPhone 15','iPhone 15 Pro','iPhone 15 Pro Max','iPhone 16','iPhone 16 Pro','iPhone 16 Pro Max',
      'iPhone 17','iPhone 17 Pro','iPhone 17 Pro Max','iPhone 18 Pro','iPhone 18 Pro Max']) with ordinality as t(n, o);
  select array_agg(id order by sort) into mids from public.phone_models where store_id = sid;
  insert into public.products(store_id, category_id, name, code, price, stock, look, image_key, slot, compat_model_ids) values
    (sid, c_sil, 'Rosa Chicle', 'FC-001', 13500, 10, 'photo', 'rosa', 'center', mids),
    (sid, c_sil, 'Cian', 'FC-002', 12900, 10, 'photo', 'cian', 'center', mids),
    (sid, c_sil, 'Naranja Flúor', 'FC-003', 12900, 10, 'photo', 'naranja', 'center', mids),
    (sid, c_sil, 'Verde Agua', 'FC-004', 12900, 10, 'photo', 'verdeagua', 'center', mids),
    (sid, c_sil, 'Verde Inglés', 'FC-005', 12900, 10, 'photo', 'verdeingles', 'center', mids),
    (sid, c_dis, 'Animal Print', 'FC-006', 14900, 10, 'photo', 'animal', 'center', mids),
    (sid, c_dis, 'Rayas Blanco y Negro', 'FC-007', 14500, 10, 'photo', 'rayas', 'center', mids),
    (sid, c_mag, 'Cristal', 'FC-008', 9900, 10, 'transp', null, 'center', mids),
    (sid, c_acc, 'Correa Roja Strass', 'AC-001', 2500, 10, 'photo', 'correa-roja', 'bottom', mids),
    (sid, c_acc, 'Correa Negra Strass', 'AC-002', 2500, 10, 'photo', 'correa-negra', 'bottom', mids),
    (sid, c_acc, 'Correa Dorada Strass', 'AC-003', 2500, 10, 'photo', 'correa-dorada', 'bottom', mids),
    (sid, c_acc, 'Correa Plateada Strass', 'AC-004', 2500, 10, 'photo', 'correa-plata', 'bottom', mids),
    (sid, c_acc, 'Correa Iridiscente Strass', 'AC-005', 2500, 10, 'photo', 'correa-iridiscente', 'bottom', mids);
  return sid;
end $$;
