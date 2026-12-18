-- Revoltosos · 037 · Cajas de Navidad: Mini, Mediana y Grande (2026-12-17)
-- Pégalo completo en Supabase › SQL Editor › New query › Run. Se puede correr más de una vez.
--
-- · Tres productos nuevos en la ventana «Combos de Navidad», con su página /caja-navidad-mini/,
--   /caja-navidad-mediana/ y /caja-navidad-grande/ (la que las reúne es /cajas-navidad/).
-- · Precios confirmados por el usuario el 17 dic: $31.900, $52.900 y $88.900.
-- · Sin envío incluido.
-- · −25 % de lanzamiento: el precio tachado es el que tendrán desde el 26 de diciembre
--   ($42.500, $70.500 y $118.500), igual que en el anuncio. La página lo dice junto al tachado
--   y deja de mostrarlo sola el 26. ESE DÍA HAY QUE SUBIR LOS PRECIOS DE VERDAD (al final, el SQL).
-- · La regla del tachado (tachado_25) sigue igual para «Combos»; para «Combos de Navidad»
--   respeta el precio tachado que se escriba aquí. Para los demás productos, sin tachado, como hoy.
-- · Qué trae cada caja (variante_componentes): al despachar, el inventario baja en cada snack.
-- · Foto de la tienda: las tres cajas con su foto aprobada.
-- · No toca ningún otro producto ni precio.

-- 0. Regla del tachado: los Combos de Navidad guardan su propio precio tachado --------------------
create or replace function public.tachado_25()
returns trigger
language plpgsql
set search_path = public
as $$
declare cat text;
begin
  select p.categoria into cat from public.productos p where p.id = new.producto_id;
  if cat = 'Combos' and new.precio is not null and new.precio > 0 then
    new.precio_antes := (ceil(new.precio / 0.75 / 100.0) * 100)::integer;
  elsif cat = 'Combos de Navidad' and new.precio_antes > new.precio then
    null;  -- se deja el precio tachado escrito a mano (precio desde el 26 de diciembre)
  else
    new.precio_antes := null;
  end if;
  return new;
end;
$$;

-- 1. Productos ------------------------------------------------------------------------------------
insert into public.productos (id, nombre, categoria, descripcion, imagen, ruta, visible, orden) values
  ('caja-navidad-mini',    'Caja Navidad Mini',    'Combos de Navidad', 'Para razas pequeñas, en caja con decoración navideña.', '/assets/img/productos/caja-navidad-mini-600.jpg', '/caja-navidad-mini/',    true, 16),
  ('caja-navidad-mediana', 'Caja Navidad Mediana', 'Combos de Navidad', 'Para razas medianas, en caja con decoración navideña.', '/assets/img/productos/caja-navidad-mediana-600.jpg', '/caja-navidad-mediana/', true, 17),
  ('caja-navidad-grande',  'Caja Navidad Grande',  'Combos de Navidad', 'Para razas grandes, en caja con decoración navideña.',  '/assets/img/productos/caja-navidad-grande-600.jpg', '/caja-navidad-grande/',  true, 18)
on conflict (id) do update set
  nombre = excluded.nombre, categoria = excluded.categoria, descripcion = excluded.descripcion,
  imagen = coalesce(excluded.imagen, public.productos.imagen),
  ruta = excluded.ruta, visible = excluded.visible, orden = excluded.orden;

-- 2. Un tamaño por caja, con su precio ------------------------------------------------------------
insert into public.variantes (id, producto_id, nombre, detalle, precio, precio_antes, visible, orden, envio_gratis) values
  ('caja-navidad-mini',    'caja-navidad-mini',    'Razas pequeñas', null, 31900,  42500, true, 1, false),
  ('caja-navidad-mediana', 'caja-navidad-mediana', 'Razas medianas', null, 52900,  70500, true, 1, false),
  ('caja-navidad-grande',  'caja-navidad-grande',  'Razas grandes',  null, 88900, 118500, true, 1, false)
on conflict (id) do update set
  producto_id = excluded.producto_id, nombre = excluded.nombre, detalle = excluded.detalle,
  precio = excluded.precio, precio_antes = excluded.precio_antes, visible = excluded.visible, orden = excluded.orden,
  envio_gratis = false;

-- 3. Qué trae cada caja ---------------------------------------------------------------------------
delete from public.variante_componentes
where combo_id in ('caja-navidad-mini', 'caja-navidad-mediana', 'caja-navidad-grande');
insert into public.variante_componentes (combo_id, componente_id, cantidad) values
  ('caja-navidad-mini',    'codornices-bolsa-50g',   1),
  ('caja-navidad-mini',    'patas-pollo',            1),  -- 5 patas de pollo
  ('caja-navidad-mini',    'oreja-cerdo',            1),
  ('caja-navidad-mediana', 'codornices-bolsa-50g',   1),
  ('caja-navidad-mediana', 'codorniz-entera',        1),  -- «2 unidades»: 2 codornices enteras
  ('caja-navidad-mediana', 'patas-pollo-10',         1),
  ('caja-navidad-mediana', 'paleta-cerdo',           1),
  ('caja-navidad-grande',  'codornices-frasco-100g', 1),
  ('caja-navidad-grande',  'patas-pollo-10',         1),
  ('caja-navidad-grande',  'oreja-cerdo',            1),
  ('caja-navidad-grande',  'humero-res',             1),
  ('caja-navidad-grande',  'femur-res',              1);

-- 4. Revisión -------------------------------------------------------------------------------------
select p.categoria, p.nombre, v.nombre as tamano, v.precio, v.precio_antes, v.envio_gratis,
       (select string_agg(c.componente_id || ' ×' || c.cantidad, ', ' order by c.componente_id)
        from public.variante_componentes c where c.combo_id = v.id) as trae
from public.variantes v join public.productos p on p.id = v.producto_id
where p.id like 'caja-navidad-%'
order by v.precio;

-- 5. NO CORRER HOY. El 26 de diciembre: precio normal, sin tachado ------------------------------
-- update public.variantes v set precio = x.precio, precio_antes = null
-- from (values ('caja-navidad-mini', 42500), ('caja-navidad-mediana', 70500), ('caja-navidad-grande', 118500))
--   as x(id, precio)
-- where v.id = x.id;
