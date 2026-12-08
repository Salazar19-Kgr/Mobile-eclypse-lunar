-- Mobile Eclypse Lunar - Migracion 0001: base de datos del jugador
-- Regla: el cliente (Unity) solo LEE su progreso. Toda escritura critica
-- (progreso, inventario, personajes, misiones, estadisticas) la hace el
-- servidor con service_role (Worker de Cloudflare). Nunca desde Unity.

create or replace function public.set_updated_at()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

-- Perfiles
create table public.profiles (
  id uuid primary key references auth.users (id) on delete cascade,
  display_name text not null default 'Viajero' check (char_length(display_name) between 2 and 24),
  avatar_key text not null default 'default' check (char_length(avatar_key) <= 64),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- Configuracion del jugador
create table public.player_settings (
  user_id uuid primary key references auth.users (id) on delete cascade,
  language text not null default 'es' check (language in ('es', 'en')),
  graphics_quality text not null default 'medium' check (graphics_quality in ('low', 'medium', 'high')),
  target_fps smallint not null default 30 check (target_fps in (30, 60)),
  camera_sensitivity_h smallint not null default 5 check (camera_sensitivity_h between 1 and 10),
  camera_sensitivity_v smallint not null default 5 check (camera_sensitivity_v between 1 and 10),
  music_volume smallint not null default 70 check (music_volume between 0 and 100),
  sfx_volume smallint not null default 70 check (sfx_volume between 0 and 100),
  touch_layout jsonb not null default '{}'::jsonb check (octet_length(touch_layout::text) <= 8192),
  updated_at timestamptz not null default now()
);

-- Progreso (solo escribe el servidor)
create table public.player_progress (
  user_id uuid primary key references auth.users (id) on delete cascade,
  adventure_rank smallint not null default 1 check (adventure_rank between 1 and 100),
  adventure_xp bigint not null default 0 check (adventure_xp >= 0),
  world_level smallint not null default 0 check (world_level between 0 and 10),
  current_region text not null default 'lunaria',
  last_position jsonb,
  play_time_seconds bigint not null default 0 check (play_time_seconds >= 0),
  updated_at timestamptz not null default now()
);

-- Estadisticas (solo escribe el servidor)
create table public.player_stats (
  user_id uuid primary key references auth.users (id) on delete cascade,
  enemies_defeated bigint not null default 0 check (enemies_defeated >= 0),
  bosses_defeated bigint not null default 0 check (bosses_defeated >= 0),
  deaths bigint not null default 0 check (deaths >= 0),
  chests_opened bigint not null default 0 check (chests_opened >= 0),
  updated_at timestamptz not null default now()
);

-- Catalogos (los llena el equipo del juego, lectura para jugadores)
create table public.characters (
  id text primary key check (id ~ '^[a-z0-9_]{2,40}$'),
  name text not null,
  element text not null check (element in ('fire', 'water', 'wind', 'earth', 'ice', 'storm', 'nature', 'lunar')),
  rarity smallint not null check (rarity in (4, 5)),
  weapon_type text not null,
  is_active boolean not null default true
);

create table public.items (
  id text primary key check (id ~ '^[a-z0-9_]{2,60}$'),
  name text not null,
  category text not null check (category in ('weapon', 'artifact', 'material', 'consumable', 'quest')),
  rarity smallint not null default 1 check (rarity between 1 and 5),
  stackable boolean not null default true,
  max_stack integer not null default 99999 check (max_stack >= 1),
  is_active boolean not null default true
);

create table public.quests (
  id text primary key check (id ~ '^[a-z0-9_]{2,60}$'),
  title text not null,
  kind text not null check (kind in ('main', 'side', 'world', 'event')),
  region text not null default 'lunaria',
  is_active boolean not null default true
);

-- Pertenencias del jugador (solo escribe el servidor)
create table public.player_characters (
  user_id uuid not null references auth.users (id) on delete cascade,
  character_id text not null references public.characters (id),
  level smallint not null default 1 check (level between 1 and 90),
  ascension smallint not null default 0 check (ascension between 0 and 6),
  friendship smallint not null default 1 check (friendship between 1 and 10),
  constellation smallint not null default 0 check (constellation between 0 and 6),
  unlocked_at timestamptz not null default now(),
  primary key (user_id, character_id)
);

create table public.inventory (
  user_id uuid not null references auth.users (id) on delete cascade,
  item_id text not null references public.items (id),
  quantity bigint not null default 0 check (quantity >= 0),
  primary key (user_id, item_id)
);

create table public.player_quests (
  user_id uuid not null references auth.users (id) on delete cascade,
  quest_id text not null references public.quests (id),
  status text not null default 'active' check (status in ('available', 'active', 'completed')),
  step smallint not null default 0 check (step >= 0),
  updated_at timestamptz not null default now(),
  primary key (user_id, quest_id)
);

create index player_characters_character_id_idx on public.player_characters (character_id);
create index inventory_item_id_idx on public.inventory (item_id);
create index player_quests_quest_id_idx on public.player_quests (quest_id);

-- updated_at automatico
create trigger profiles_updated_at before update on public.profiles for each row execute function public.set_updated_at();
create trigger player_settings_updated_at before update on public.player_settings for each row execute function public.set_updated_at();
create trigger player_progress_updated_at before update on public.player_progress for each row execute function public.set_updated_at();
create trigger player_stats_updated_at before update on public.player_stats for each row execute function public.set_updated_at();
create trigger player_quests_updated_at before update on public.player_quests for each row execute function public.set_updated_at();

-- Al registrarse un jugador se crean sus filas base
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
  return new;
end;
$$;

create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();

revoke execute on function public.handle_new_user() from public, anon, authenticated;
revoke execute on function public.set_updated_at() from public, anon, authenticated;

-- RLS
alter table public.profiles enable row level security;
alter table public.player_settings enable row level security;
alter table public.player_progress enable row level security;
alter table public.player_stats enable row level security;
alter table public.characters enable row level security;
alter table public.items enable row level security;
alter table public.quests enable row level security;
alter table public.player_characters enable row level security;
alter table public.inventory enable row level security;
alter table public.player_quests enable row level security;

create policy profiles_select_own on public.profiles for select to authenticated using (id = (select auth.uid()));
create policy profiles_update_own on public.profiles for update to authenticated using (id = (select auth.uid())) with check (id = (select auth.uid()));

create policy settings_select_own on public.player_settings for select to authenticated using (user_id = (select auth.uid()));
create policy settings_update_own on public.player_settings for update to authenticated using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()));

create policy progress_select_own on public.player_progress for select to authenticated using (user_id = (select auth.uid()));
create policy stats_select_own on public.player_stats for select to authenticated using (user_id = (select auth.uid()));
create policy player_characters_select_own on public.player_characters for select to authenticated using (user_id = (select auth.uid()));
create policy inventory_select_own on public.inventory for select to authenticated using (user_id = (select auth.uid()));
create policy player_quests_select_own on public.player_quests for select to authenticated using (user_id = (select auth.uid()));

create policy characters_read on public.characters for select to authenticated using (is_active);
create policy items_read on public.items for select to authenticated using (is_active);
create policy quests_read on public.quests for select to authenticated using (is_active);

-- Permisos explicitos: el jugador solo lee, y edita solo perfil y ajustes
revoke all on public.profiles, public.player_settings, public.player_progress, public.player_stats,
  public.characters, public.items, public.quests, public.player_characters, public.inventory,
  public.player_quests from anon, authenticated;

grant select on public.profiles, public.player_settings, public.player_progress, public.player_stats,
  public.characters, public.items, public.quests, public.player_characters, public.inventory,
  public.player_quests to authenticated;

grant update (display_name, avatar_key) on public.profiles to authenticated;
grant update (language, graphics_quality, target_fps, camera_sensitivity_h, camera_sensitivity_v,
  music_volume, sfx_volume, touch_layout) on public.player_settings to authenticated;
