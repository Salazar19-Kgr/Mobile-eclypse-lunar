-- Mobile Eclypse Lunar - Migracion 0003: eclypsegemas y gemas son monedas distintas
-- eclypsegems: se ganan jugando (farmeo y recompensas). paid_gems (gemas): se compran.
-- No se convierten entre si. Una tirada se paga con cualquiera de las dos.

comment on column public.wallets.eclypsegems is 'Moneda que se gana jugando (farmeo y recompensas). No se compra.';
comment on column public.wallets.paid_gems is 'Gemas: moneda que se compra. No se convierte en eclypsegemas.';

alter table public.pull_history add column paid_with text not null
  check (paid_with in ('eclypsegems', 'paid_gems'));
