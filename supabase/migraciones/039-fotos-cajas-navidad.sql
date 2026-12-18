-- Revoltosos · 039 · Fotos nuevas de las cajas de Navidad, sin textos (2026-12-18)
-- Solo cambia la dirección de la foto (lista, inicio y carrito). No toca precios, textos ni inventario.
-- Correr después de publicar las fotos. Se puede correr más de una vez.
update public.productos
set imagen = '/assets/img/productos/' || id || '-llena-600.jpg'
where id in ('caja-navidad-mini', 'caja-navidad-mediana', 'caja-navidad-grande');

-- Revisión
select id, imagen from public.productos where id like 'caja-navidad-%' order by orden;
