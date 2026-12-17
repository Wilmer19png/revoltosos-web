-- Revoltosos · 036 · Masticador XL y Huesos & Snacks ya no dicen «Envío gratis incluido» (2026-12-17)
-- Pégalo completo en Supabase › SQL Editor › New query › Run. Se puede correr más de una vez.
-- No cambia precios ni cobros: el carrito ya cobraba el envío de estos dos combos.

update public.variantes set detalle = null
where id in ('combo-masticador-xl', 'combo-huesos-snacks') and detalle = 'Envío gratis incluido';

select id, detalle, envio_gratis, precio from public.variantes
where id in ('combo-masticador-xl', 'combo-huesos-snacks');
