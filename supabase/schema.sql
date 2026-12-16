-- TrasladoSeguro · esquema de base de datos (Supabase / PostgreSQL)
-- Ejecutar completo en: Supabase Dashboard → SQL Editor → New query → Run
-- Sin autenticación: los roles son valores quemados en la app, por eso las
-- políticas RLS permiten acceso al rol anon.

-- 1. Posiciones del vehículo (una cada 15 s)
create table if not exists public.positions (
  id          bigint generated always as identity primary key,
  driver_id   text             not null,
  lat         double precision not null,
  lng         double precision not null,
  simulated   boolean          not null default false,
  recorded_at timestamptz      not null default now()
);
create index if not exists positions_driver_idx on public.positions (driver_id, id desc);

-- 2. Frenazos detectados (con la posición donde ocurrieron)
create table if not exists public.brakes (
  id              bigint generated always as identity primary key,
  driver_id       text             not null,
  lat             double precision,
  lng             double precision,
  magnitude       double precision not null,
  simulated       boolean          not null default false,
  alert_triggered boolean          not null default false,
  detected_at     timestamptz      not null default now()
);
create index if not exists brakes_driver_idx on public.brakes (driver_id, detected_at desc);

-- 3. Alertas de conducción brusca (2 frenazos en menos de 1 minuto)
create table if not exists public.alerts (
  id           bigint generated always as identity primary key,
  driver_id    text             not null,
  brake_id     bigint references public.brakes (id) on delete set null,
  message      text             not null,
  lat          double precision,
  lng          double precision,
  acknowledged boolean          not null default false,
  created_at   timestamptz      not null default now()
);
create index if not exists alerts_driver_idx on public.alerts (driver_id, created_at desc);

-- 4. Chat conductor ↔ supervisor (+ mensajes del sistema)
create table if not exists public.messages (
  id         bigint generated always as identity primary key,
  sender     text        not null check (sender in ('conductor', 'supervisor', 'sistema')),
  content    text        not null check (char_length(content) between 1 and 1000),
  created_at timestamptz not null default now()
);
create index if not exists messages_created_idx on public.messages (created_at);

-- Privilegios: el proyecto no expone tablas nuevas automáticamente
grant usage on schema public to anon, authenticated;
grant select, insert, update, delete on public.positions, public.brakes, public.alerts, public.messages
  to anon, authenticated;
grant usage, select on all sequences in schema public to anon, authenticated;

-- RLS: acceso abierto para anon (app sin auth)
alter table public.positions enable row level security;
alter table public.brakes    enable row level security;
alter table public.alerts    enable row level security;
alter table public.messages  enable row level security;

drop policy if exists "app_access" on public.positions;
drop policy if exists "app_access" on public.brakes;
drop policy if exists "app_access" on public.alerts;
drop policy if exists "app_access" on public.messages;

create policy "app_access" on public.positions for all to anon, authenticated using (true) with check (true);
create policy "app_access" on public.brakes    for all to anon, authenticated using (true) with check (true);
create policy "app_access" on public.alerts    for all to anon, authenticated using (true) with check (true);
create policy "app_access" on public.messages  for all to anon, authenticated using (true) with check (true);

-- Realtime: publicar los cambios de las 4 tablas
do $$
declare t text;
begin
  foreach t in array array['positions', 'brakes', 'alerts', 'messages'] loop
    if not exists (
      select 1 from pg_publication_tables
      where pubname = 'supabase_realtime' and schemaname = 'public' and tablename = t
    ) then
      execute format('alter publication supabase_realtime add table public.%I', t);
    end if;
  end loop;
end $$;

-- 5. Sesión del conductor: distingue "salió con Salir" de "perdió la señal"
create table if not exists public.driver_sessions (
  driver_id  text primary key,
  active     boolean     not null default false,
  updated_at timestamptz not null default now()
);
grant select, insert, update, delete on public.driver_sessions to anon, authenticated;
alter table public.driver_sessions enable row level security;
drop policy if exists "app_access" on public.driver_sessions;
create policy "app_access" on public.driver_sessions for all to anon, authenticated using (true) with check (true);
do $$
begin
  if not exists (
    select 1 from pg_publication_tables
    where pubname = 'supabase_realtime' and schemaname = 'public' and tablename = 'driver_sessions'
  ) then
    alter publication supabase_realtime add table public.driver_sessions;
  end if;
end $$;
