-- Revoltosos · 038 · Cinco combos traen 2 codornices enteras, no 1 (2026-12-18)
-- Solo corrige el texto de la descripción. No toca precios ni inventario: en variante_componentes
-- el «1» es un paquete de 2 codornices y se queda así. Se puede correr más de una vez.
update public.productos
set descripcion = replace(descripcion, '1 codorniz entera', '2 codornices enteras')
where id in ('combo-granja-revoltosa', 'combo-revoltoso-variado', 'combo-michi-revoltoso',
             'combo-pollo-loco', 'combo-codorniz-lover');

-- Revisión: las cinco deben decir «2 codornices enteras» y el componente seguir en 1 paquete.
select p.id, p.descripcion, c.cantidad as paquetes_de_2
from public.productos p
join public.variante_componentes c on c.combo_id = p.id and c.componente_id = 'codorniz-entera'
where p.id in ('combo-granja-revoltosa', 'combo-revoltoso-variado', 'combo-michi-revoltoso',
               'combo-pollo-loco', 'combo-codorniz-lover')
order by p.id;
