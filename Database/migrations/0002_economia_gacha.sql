-- Mobile Eclypse Lunar - Migracion 0002: economia, gacha y tienda
-- El servidor (service_role) tira el gacha, cambia saldos y registra compras.
-- El jugador solo LEE sus datos. Todo cambio de saldo deja una fila en wallet_ledger.

-- 1) Catalogo de personajes segun el diseno: 6 elementos, roles y 4 tipos de arma
alter table public.characters drop constraint characters_element_check;
alter table public.characters add constraint characters_element_check
  check (element in ('water', 'ice', 'fire', 'wind', 'earth', 'nature'));
alter table public.characters add column role text not null
  check (role in ('dps', 'sub_dps', 'mage', 'archer', 'support', 'healer'));
alter table public.characters add constraint characters_weapon_type_check
  check (weapon_type in ('sword', 'spear', 'bow', 'catalyst'));

-- 2) Monedero y registro de movimientos
create table public.wallets (
  user_id uuid primary key references auth.users (id) on delete cascade,
  coins bigint not null default 0 check (coins >= 0),
  eclypsegems bigint not null default 0 check (eclypsegems >= 0),
  paid_gems bigint not null default 0 check (paid_gems >= 0),
  updated_at timestamptz not null default now()
);

create table public.wallet_ledger (
  id bigint generated always as identity primary key,
  user_id uuid not null references auth.users (id) on delete cascade,
  currency text not null check (currency in ('coins', 'eclypsegems', 'paid_gems')),
  delta bigint not null check (delta <> 0),
  reason text not null check (char_length(reason) between 2 and 60),
  ref text,
  created_at timestamptz not null default now()
);
create index wallet_ledger_user_idx on public.wallet_ledger (user_id, created_at desc);

-- 3) Banners (gacha)
create table public.banners (
  id text primary key check (id ~ '^[a-z0-9_]{2,60}$'),
  name text not null,
  kind text not null check (kind in ('character_event', 'weapon_event', 'permanent', 'beginner')),
  pity_group text not null check (pity_group in ('character_event', 'weapon_event', 'permanent', 'beginner')),
  starts_at timestamptz,
  ends_at timestamptz,
  hard_pity_5 smallint not null check (hard_pity_5 between 1 and 300),
  guaranteed_pick_at smallint check (guaranteed_pick_at between 1 and 500),
  cost_single integer not null default 45 check (cost_single > 0),
  cost_ten integer not null default 450 check (cost_ten > 0),
  is_active boolean not null default true,
  check (ends_at is null or starts_at is null or ends_at > starts_at),
  check (kind in ('permanent', 'beginner') or (starts_at is not null and ends_at is not null and ends_at - starts_at <= interval '51 days'))
);

create table public.banner_items (
  banner_id text not null references public.banners (id) on delete cascade,
  item_kind text not null check (item_kind in ('character', 'weapon')),
  item_ref text not null,
  rarity smallint not null check (rarity in (2, 4, 5)),
  is_featured boolean not null default false,
  primary key (banner_id, item_kind, item_ref)
);

create table public.pity_counters (
  user_id uuid not null references auth.users (id) on delete cascade,
  pity_group text not null check (pity_group in ('character_event', 'weapon_event', 'permanent', 'beginner')),
  pulls_since_5 smallint not null default 0 check (pulls_since_5 >= 0),
  pulls_since_4 smallint not null default 0 check (pulls_since_4 >= 0),
  featured_guaranteed boolean not null default false,
  total_pulls bigint not null default 0 check (total_pulls >= 0),
  updated_at timestamptz not null default now(),
  primary key (user_id, pity_group)
);

create table public.pull_history (
  id bigint generated always as identity primary key,
  user_id uuid not null references auth.users (id) on delete cascade,
  banner_id text not null references public.banners (id),
  pulled_at timestamptz not null default now(),
  item_kind text not null check (item_kind in ('character', 'weapon')),
  item_ref text not null,
  rarity smallint not null check (rarity in (2, 4, 5)),
  pity_count smallint not null check (pity_count >= 0)
);
create index pull_history_user_idx on public.pull_history (user_id, pulled_at desc);
create index pull_history_banner_idx on public.pull_history (banner_id);

-- 4) Tienda y compras
create table public.products (
  id text primary key check (id ~ '^[a-z0-9_]{2,40}$'),
  name text not null,
  kind text not null check (kind in ('gem_pack', 'monthly_pass')),
  price_usd_cents integer not null check (price_usd_cents > 0),
  paid_gems integer not null default 0 check (paid_gems >= 0),
  daily_eclypsegems integer not null default 0 check (daily_eclypsegems >= 0),
  duration_days integer check (duration_days > 0),
  is_active boolean not null default true
);

insert into public.products (id, name, kind, price_usd_cents, paid_gems, daily_eclypsegems, duration_days) values
  ('celestial_blessing', 'Bendicion Celestial', 'monthly_pass', 499, 120, 80, 30),
  ('gems_450', '450 gemas', 'gem_pack', 600, 450, 0, null),
  ('gems_900', '900 gemas', 'gem_pack', 1300, 900, 0, null),
  ('gems_1800', '1800 gemas', 'gem_pack', 2500, 1800, 0, null),
  ('gems_4000', '4000 gemas', 'gem_pack', 3800, 4000, 0, null);

create table public.purchases (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users (id) on delete cascade,
  product_id text not null references public.products (id),
  provider text not null check (char_length(provider) between 2 and 30),
  provider_ref text not null,
  status text not null default 'pending' check (status in ('pending', 'paid', 'refunded', 'failed')),
  amount_usd_cents integer not null check (amount_usd_cents > 0),
  created_at timestamptz not null default now(),
  unique (provider, provider_ref)
);
create index purchases_user_idx on public.purchases (user_id);
create index purchases_product_idx on public.purchases (product_id);

-- 5) updated_at y alta de monedero para jugadores nuevos
create trigger wallets_updated_at before update on public.wallets for each row execute function public.set_updated_at();
create trigger pity_counters_updated_at before update on public.pity_counters for each row execute function public.set_updated_at();

create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  insert into public.profiles (id) values (new.id);
  insert into public.player_settings (user_id) values (new.id);
  insert into public.player_progress (user_id) values (new.id);
  insert into public.player_stats (user_id) values (new.id);
  insert into public.wallets (user_id) values (new.id);
  return new;
end;
$$;

insert into public.wallets (user_id) select id from auth.users on conflict do nothing;

-- 6) RLS
alter table public.wallets enable row level security;
alter table public.wallet_ledger enable row level security;
alter table public.banners enable row level security;
alter table public.banner_items enable row level security;
alter table public.pity_counters enable row level security;
alter table public.pull_history enable row level security;
alter table public.products enable row level security;
alter table public.purchases enable row level security;

create policy wallets_select_own on public.wallets for select to authenticated using (user_id = (select auth.uid()));
create policy wallet_ledger_select_own on public.wallet_ledger for select to authenticated using (user_id = (select auth.uid()));
create policy pity_select_own on public.pity_counters for select to authenticated using (user_id = (select auth.uid()));
create policy pull_history_select_own on public.pull_history for select to authenticated using (user_id = (select auth.uid()));
create policy purchases_select_own on public.purchases for select to authenticated using (user_id = (select auth.uid()));
create policy banners_read on public.banners for select to authenticated using (is_active);
create policy banner_items_read on public.banner_items for select to authenticated
  using (exists (select 1 from public.banners b where b.id = banner_id and b.is_active));
create policy products_read on public.products for select to authenticated using (is_active);

revoke all on public.wallets, public.wallet_ledger, public.banners, public.banner_items,
  public.pity_counters, public.pull_history, public.products, public.purchases from anon, authenticated;
grant select on public.wallets, public.wallet_ledger, public.banners, public.banner_items,
  public.pity_counters, public.pull_history, public.products, public.purchases to authenticated;
