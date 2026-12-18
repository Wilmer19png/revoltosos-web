-- Revoltosos · 040 · Foto nueva de la Caja Navidad Grande, junto al árbol (2026-12-18)
-- Solo cambia la dirección de la foto (lista, inicio y carrito). No toca precios, textos ni inventario.
-- Correr después de publicar la foto. Se puede correr más de una vez.
update public.productos
set imagen = '/assets/img/productos/caja-navidad-grande-arbol-600.jpg'
where id = 'caja-navidad-grande';

-- Revisión
select id, imagen from public.productos where id like 'caja-navidad-%' order by orden;
