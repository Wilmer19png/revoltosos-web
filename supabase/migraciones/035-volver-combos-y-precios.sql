-- Revoltosos · 035 · Vuelven los combos y los precios de antes del 20 de noviembre (2026-12-13)
-- Correr DESPUÉS de 034. Pégalo completo en Supabase › SQL Editor › New query › Run.
-- Se puede correr más de una vez sin romper nada.
--
-- Deshace la parte de combos y precios de la 027 (y la 030/031 en lo que toca precios):
-- · Vuelven los 13 combos de antes (con su precio y, los que lo traían, su envío gratis incluido).
-- · Los 10 combos de noviembre se ocultan (no se borran, para no dañar pedidos que ya los tienen).
-- · Snacks sueltos y Cajita vuelven al precio que tenían antes de la 027.
-- · Codorniz entera vuelve a venderse solo por 2 («Codorniz entera × 2», $16.900).
-- · SIN pedido mínimo.
--
-- Se queda igual: ruleta del regalo, bono de Wompi, envío gratis desde $120.000, regalo desde
-- $150.000, envío de $15.000 a ciudades principales, ventanas del catálogo y el tachado del 25 %
-- solo en combos (el trigger de la 030 lo recalcula solo).

-- 1. Sin pedido mínimo -------------------------------------------------------------------------
update public.ajustes set pedido_minimo = 0 where id = 1;

-- 2. Precios de los snacks sueltos (los de antes de la 027) ------------------------------------
update public.variantes v set precio = x.precio
from (values
  ('codornices-frasco-100g', 34900),
  ('codornices-bolsa-50g',   18900),
  ('codorniz-entera',        16900),  -- 2 unidades
  ('mix-visceras',           13900),
  ('humero-cerdo',            7900),
  ('femur-cerdo',            13900),
  ('paleta-cerdo',           10900),
  ('oreja-cerdo',             8900),
  ('oido-cerdo',              8900),
  ('femur-res',              20900),
  ('humero-res',             17900),
  ('paleta-res',             16900),
  ('patas-pollo',             6900),  -- 5 unidades
  ('patas-pollo-10',         11900),
  ('patas-pollo-30',         28900),
  ('cajita-perros',          72900)
) as x(id, precio)
where v.id = x.id;

-- 3. Codorniz entera: otra vez solo por 2 -------------------------------------------------------
update public.variantes set visible = false where id = 'codorniz-entera-1';
update public.variantes set detalle = null where id = 'codorniz-entera';
update public.productos set nombre = 'Codorniz entera × 2' where id = 'codorniz-entera';

-- 4. Salen los 10 combos de noviembre -----------------------------------------------------------
update public.productos set visible = false
where id in (
  'combo-cerdito-crujiente', 'combo-masticador-grande', 'combo-despensa-crujiente', 'combo-favoritos-revoltosos',
  'combo-cerdo-patitas', 'combo-doble-paleta', 'combo-res-crujiente', 'combo-patitas-compartir',
  'combo-despensa-familiar', 'combo-duo-masticador');
update public.variantes set visible = false
where producto_id in (
  'combo-cerdito-crujiente', 'combo-masticador-grande', 'combo-despensa-crujiente', 'combo-favoritos-revoltosos',
  'combo-cerdo-patitas', 'combo-doble-paleta', 'combo-res-crujiente', 'combo-patitas-compartir',
  'combo-despensa-familiar', 'combo-duo-masticador');

-- 5. Vuelven los 13 combos de antes -------------------------------------------------------------
update public.productos set visible = true
where id in (
  'combo-cerdo', 'combo-codornicitas-patas', 'combo-granja-revoltosa', 'combo-res-codornicitas',
  'combo-mordedor-revoltoso', 'combo-michi-revoltoso', 'combo-cerdito-revoltoso', 'combo-huesos-snacks',
  'combo-pollo-loco', 'combo-revoltoso-variado', 'combo-masticador-xl', 'combo-codorniz-lover',
  'combo-huesos-revoltosos');
update public.variantes set visible = true
where id in (
  'combo-cerdo', 'combo-codornicitas-patas', 'combo-granja-revoltosa', 'combo-res-codornicitas',
  'combo-mordedor-revoltoso', 'combo-michi-revoltoso', 'combo-cerdito-revoltoso', 'combo-huesos-snacks',
  'combo-pollo-loco', 'combo-revoltoso-variado', 'combo-masticador-xl', 'combo-codorniz-lover',
  'combo-huesos-revoltosos');

-- Orden: los combos primero (del más barato al más caro), la Cajita al final de ellos.
-- Los snacks sueltos se quedan donde están (orden 21 en adelante).
update public.productos p set orden = n.orden
from (
  select p.id, row_number() over (order by min(v.precio), p.id) as orden
  from public.productos p join public.variantes v on v.producto_id = p.id and v.visible and v.precio > 0
  where p.categoria = 'Combos' and p.visible and p.id <> 'cajita-perros'
  group by p.id
) n
where p.id = n.id;
update public.productos set orden = 15 where id = 'cajita-perros';

-- Recalcular el tachado de todo (el trigger de la 030 lo pone solo en combos).
update public.variantes set precio = precio where precio is not null;

-- 6. Revisión -----------------------------------------------------------------------------------
select (select pedido_minimo from public.ajustes where id = 1) as pedido_minimo,
       (select envio_gratis_desde from public.ajustes where id = 1) as envio_gratis_desde,
       (select regalo_desde from public.ajustes where id = 1) as regalo_desde;
select p.categoria, p.orden, p.nombre, v.nombre as tamano, v.precio, v.precio_antes, v.envio_gratis
from public.variantes v join public.productos p on p.id = v.producto_id
where p.visible and v.visible and v.precio > 0
order by p.orden, v.orden;
