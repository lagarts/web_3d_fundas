-- Agrega las 12 sopapas (accesorio, ubicación centro) a la tienda 'valentin-store'. Idempotente.
insert into public.products(store_id, category_id, name, code, price, stock, look, image_key, slot, compat_model_ids)
select s.id, c.id, v.name, v.code, 1500, 10, 'photo', v.k, 'center', (select array_agg(id order by sort) from public.phone_models m where m.store_id = s.id)
from public.stores s
join public.categories c on c.store_id = s.id and c.name = 'Accesorios'
cross join (values
  ('Sopapa Roja','SO-001','sopapa-roja'),
  ('Sopapa Violeta','SO-002','sopapa-violeta'),
  ('Sopapa Verde agua','SO-003','sopapa-verde-agua'),
  ('Sopapa Naranja','SO-004','sopapa-naranja'),
  ('Sopapa Gris','SO-005','sopapa-gris'),
  ('Sopapa Rosa','SO-006','sopapa-rosa'),
  ('Sopapa Fucsia','SO-007','sopapa-fucsia'),
  ('Sopapa Amarilla','SO-008','sopapa-amarilla'),
  ('Sopapa Azul','SO-009','sopapa-azul'),
  ('Sopapa Verde','SO-010','sopapa-verde'),
  ('Sopapa Negra','SO-011','sopapa-negra'),
  ('Sopapa Celeste','SO-012','sopapa-celeste')
) as v(name, code, k)
where s.slug = 'valentin-store'
  and not exists (select 1 from public.products p where p.store_id = s.id and p.code = v.code);
