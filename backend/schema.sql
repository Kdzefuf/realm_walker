-- Схема Supabase (PostgreSQL) для Realm Walker. Соответствует разделу 11 ТЗ.
-- Статус: спроектирована, на живой базе не запускалась.

create table public.profiles (
  id           uuid primary key references auth.users (id) on delete cascade,
  display_name text,
  height_cm    numeric(5,1) check (height_cm between 100 and 230),
  daily_goal   int not null default 8000 check (daily_goal between 1000 and 100000),
  locale       text not null default 'ru',
  created_at   timestamptz not null default now()
);

create table public.worlds (
  id         text primary key,
  title      jsonb not null,                       -- {"ru": "...", "en": "..."}
  category   text not null check (category in ('public_domain', 'original', 'licensed')),
  status     text not null default 'draft' check (status in ('draft', 'published')),
  created_at timestamptz not null default now()
);

create table public.routes (
  id           text primary key,
  world_id     text not null references public.worlds (id),
  title        jsonb not null,
  length_km    numeric not null check (length_km > 0),
  world_scale  numeric not null default 1 check (world_scale > 0),
  pack_url     text,                               -- контент-пакет на CDN
  pack_version int not null default 1,
  status       text not null default 'draft' check (status in ('draft', 'published')),
  created_at   timestamptz not null default now()
);

-- Учёт шагов по маршруту: банк + сегмент (как в приложении).
create table public.user_routes (
  user_id       uuid not null references public.profiles (id) on delete cascade,
  route_id      text not null references public.routes (id),
  banked_steps  bigint not null default 0 check (banked_steps >= 0),
  segment_start timestamptz,
  completed_at  timestamptz,
  primary key (user_id, route_id)
);

-- Суточные агрегаты шагов. Сырые записи не храним (минимизация данных).
create table public.daily_steps (
  user_id    uuid not null references public.profiles (id) on delete cascade,
  day        date not null,
  source     text not null,
  steps      int not null check (steps between 0 and 200000),
  suspicious boolean not null default false,
  updated_at timestamptz not null default now(),
  primary key (user_id, day, source)
);

create table public.entitlements (
  user_id    uuid not null references public.profiles (id) on delete cascade,
  product_id text not null,
  platform   text not null check (platform in ('ios', 'android')),
  expires_at timestamptz,
  primary key (user_id, product_id)
);

-- Row Level Security: пользователь видит только свои данные.
alter table public.profiles     enable row level security;
alter table public.user_routes  enable row level security;
alter table public.daily_steps  enable row level security;
alter table public.entitlements enable row level security;
alter table public.worlds       enable row level security;
alter table public.routes       enable row level security;

create policy "own profile" on public.profiles
  for all using (auth.uid() = id) with check (auth.uid() = id);
create policy "own routes" on public.user_routes
  for all using (auth.uid() = user_id) with check (auth.uid() = user_id);
create policy "own steps" on public.daily_steps
  for all using (auth.uid() = user_id) with check (auth.uid() = user_id);
create policy "own entitlements read" on public.entitlements
  for select using (auth.uid() = user_id);   -- пишет только сервер (webhook RevenueCat)
create policy "published worlds" on public.worlds
  for select using (status = 'published');
create policy "published routes" on public.routes
  for select using (status = 'published');

-- Идемпотентная синхронизация суточных шагов (раздел 8.2 ТЗ).
-- p_rows: [{"day": "2026-11-21", "source": "health_connect", "steps": 8123}, ...]
create or replace function public.sync_daily_steps(p_rows jsonb)
returns void
language plpgsql
security invoker
as $$
begin
  insert into public.daily_steps (user_id, day, source, steps)
  select auth.uid(),
         (r ->> 'day')::date,
         r ->> 'source',
         least((r ->> 'steps')::int, 200000)
  from jsonb_array_elements(p_rows) as r
  on conflict (user_id, day, source)
  do update set steps = excluded.steps, updated_at = now();
end;
$$;
