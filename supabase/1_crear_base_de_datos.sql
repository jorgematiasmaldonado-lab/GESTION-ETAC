-- =====================================================================
--  Sistema de Gestión de Personal – ETAC
--  Base de datos en línea (Supabase) · Script de instalación
--  Autor: Maldonado Jorge Matias – JMM Gestiones & Tecnología
--
--  CÓMO USARLO: en Supabase abrí "SQL Editor" → "New query", pegá TODO
--  este archivo y tocá "Run". Se ejecuta una sola vez.
--  Antes de ejecutarlo, revisá la sección 9 (nombre de la base y el
--  correo del primer administrador).
-- =====================================================================

-- ---------- 1. Bases (cada base ETAC es independiente) ----------
create table if not exists public.bases (
  id      uuid primary key default gen_random_uuid(),
  nombre  text not null,
  creada  timestamptz not null default now()
);

-- ---------- 2. Perfiles: quién es cada usuario y qué puede hacer ----------
--  rol: admin       = ve, carga, modifica y borra todo
--       admguardia  = administrativo de guardia: ve y carga su guardia, no borra
--       lectura  = solo ve (por ejemplo, jefatura)
--       guardia  = ve y carga solo lo de su guardia, sin borrar
create table if not exists public.perfiles (
  user_id  uuid primary key references auth.users (id) on delete cascade,
  email    text not null,
  nombre   text,
  base_id  uuid not null references public.bases (id) on delete cascade,
  rol      text not null check (rol in ('admin','lectura','admguardia','guardia')),
  guardia  text check (guardia in ('A','B','C')),
  activo   boolean not null default true,
  creado   timestamptz not null default now()
);

-- ---------- 3. Invitaciones: el admin autoriza un correo antes de que la persona cree su cuenta ----------
create table if not exists public.invitaciones (
  email    text primary key,
  nombre   text,
  base_id  uuid not null references public.bases (id) on delete cascade,
  rol      text not null check (rol in ('admin','lectura','admguardia','guardia')),
  guardia  text check (guardia in ('A','B','C')),
  usada    boolean not null default false,
  creada   timestamptz not null default now()
);

-- ---------- 4. Registros: todos los datos del sistema ----------
--  Cada dato (una persona, un formulario de horas, una casilla de asistencia…)
--  es una fila. "borrado" permite que los borrados también se sincronicen.
create table if not exists public.registros (
  base_id     uuid not null references public.bases (id) on delete cascade,
  id          text not null,
  coleccion   text not null,
  guardia     text,
  persona_id  text,
  data        jsonb not null default '{}'::jsonb,
  borrado     boolean not null default false,
  updated_at  timestamptz not null default clock_timestamp(),
  updated_by  uuid default auth.uid(),
  primary key (base_id, id)
);
create index if not exists registros_cambios on public.registros (base_id, updated_at);

-- ---------- 5. Historial de cambios (quién cambió qué y cuándo) ----------
create table if not exists public.historial (
  id           bigserial primary key,
  base_id      uuid,
  registro_id  text,
  coleccion    text,
  accion       text,
  data         jsonb,
  usuario      uuid,
  email        text,
  fecha        timestamptz not null default now()
);
create index if not exists historial_base on public.historial (base_id, fecha desc);

-- ---------- 6. Funciones de ayuda (leen el perfil del usuario conectado) ----------
create or replace function public.mi_base() returns uuid
  language sql stable security definer set search_path = public as
  $$ select base_id from perfiles where user_id = auth.uid() and activo $$;
create or replace function public.mi_rol() returns text
  language sql stable security definer set search_path = public as
  $$ select rol from perfiles where user_id = auth.uid() and activo $$;
create or replace function public.mi_guardia() returns text
  language sql stable security definer set search_path = public as
  $$ select guardia from perfiles where user_id = auth.uid() and activo $$;

-- Fecha del servidor y usuario en cada cambio (no se puede falsear desde el celular)
create or replace function public.tocar_registro() returns trigger
  language plpgsql as $$
begin
  new.updated_at := clock_timestamp();
  new.updated_by := auth.uid();
  return new;
end $$;
drop trigger if exists registros_tocar on public.registros;
create trigger registros_tocar before insert or update on public.registros
  for each row execute function public.tocar_registro();

-- Guarda cada cambio en el historial
create or replace function public.auditar_registro() returns trigger
  language plpgsql security definer set search_path = public as $$
begin
  insert into historial (base_id, registro_id, coleccion, accion, data, usuario, email)
  values (new.base_id, new.id, new.coleccion,
          case when tg_op = 'INSERT' then 'alta' when new.borrado then 'baja' else 'cambio' end,
          new.data, auth.uid(), (select email from perfiles where user_id = auth.uid()));
  return new;
end $$;
drop trigger if exists registros_auditar on public.registros;
create trigger registros_auditar after insert or update on public.registros
  for each row execute function public.auditar_registro();

-- Cuando alguien crea su cuenta, si su correo estaba invitado, se le da acceso
create or replace function public.vincular_invitacion() returns trigger
  language plpgsql security definer set search_path = public as $$
declare inv invitaciones;
begin
  select * into inv from invitaciones where lower(email) = lower(new.email);
  if found then
    insert into perfiles (user_id, email, nombre, base_id, rol, guardia)
    values (new.id, new.email, inv.nombre, inv.base_id, inv.rol, inv.guardia)
    on conflict (user_id) do nothing;
    update invitaciones set usada = true where email = inv.email;
  end if;
  return new;
end $$;
drop trigger if exists al_crear_usuario on auth.users;
create trigger al_crear_usuario after insert on auth.users
  for each row execute function public.vincular_invitacion();

-- Si la persona ya tenía cuenta cuando la invitaron, la app la vincula al ingresar
create or replace function public.reclamar_invitacion() returns public.perfiles
  language plpgsql security definer set search_path = public as $$
declare inv invitaciones; p perfiles;
begin
  select * into p from perfiles where user_id = auth.uid();
  if found then return p; end if;
  select * into inv from invitaciones where lower(email) = lower(auth.jwt() ->> 'email');
  if not found then return null; end if;
  insert into perfiles (user_id, email, nombre, base_id, rol, guardia)
  values (auth.uid(), inv.email, inv.nombre, inv.base_id, inv.rol, inv.guardia)
  returning * into p;
  update invitaciones set usada = true where email = inv.email;
  return p;
end $$;
revoke all on function public.reclamar_invitacion() from public, anon;
grant execute on function public.reclamar_invitacion() to authenticated;

-- ---------- 7. Seguridad: cada usuario solo accede a lo que le corresponde ----------
alter table public.bases        enable row level security;
alter table public.perfiles     enable row level security;
alter table public.invitaciones enable row level security;
alter table public.registros    enable row level security;
alter table public.historial    enable row level security;

drop policy if exists bases_ver on public.bases;
create policy bases_ver on public.bases for select using (id = mi_base());

drop policy if exists perfiles_ver on public.perfiles;
create policy perfiles_ver on public.perfiles for select
  using (user_id = auth.uid() or (mi_rol() = 'admin' and base_id = mi_base()));
drop policy if exists perfiles_admin on public.perfiles;
create policy perfiles_admin on public.perfiles for update
  using (mi_rol() = 'admin' and base_id = mi_base())
  with check (base_id = mi_base());
drop policy if exists perfiles_borrar on public.perfiles;
create policy perfiles_borrar on public.perfiles for delete
  using (mi_rol() = 'admin' and base_id = mi_base() and user_id <> auth.uid());

drop policy if exists invitaciones_admin on public.invitaciones;
create policy invitaciones_admin on public.invitaciones for all
  using (mi_rol() = 'admin' and base_id = mi_base())
  with check (mi_rol() = 'admin' and base_id = mi_base());

-- Ver: admin y lectura ven toda su base; los roles de guardia ven su guardia y los datos generales
drop policy if exists registros_ver on public.registros;
create policy registros_ver on public.registros for select using (
  base_id = mi_base() and (
    mi_rol() in ('admin','lectura')
    or (mi_rol() in ('admguardia','guardia') and (guardia is null or guardia = mi_guardia()))
  ));
-- Cargar y modificar: admin todo; el administrativo de guardia solo su guardia, sin borrar
drop policy if exists registros_cargar on public.registros;
create policy registros_cargar on public.registros for insert with check (
  base_id = mi_base() and (
    mi_rol() = 'admin'
    or (mi_rol() = 'admguardia' and guardia = mi_guardia() and not borrado
        and (coleccion <> 'solicitudes' or data->>'estado' = 'pendiente'))
  ));
drop policy if exists registros_modificar on public.registros;
create policy registros_modificar on public.registros for update
  using (base_id = mi_base() and (
    mi_rol() = 'admin'
    or (mi_rol() = 'admguardia' and guardia = mi_guardia() and not borrado
        and (coleccion <> 'solicitudes' or data->>'estado' = 'pendiente'))))
  with check (base_id = mi_base() and (
    mi_rol() = 'admin'
    or (mi_rol() = 'admguardia' and guardia = mi_guardia() and not borrado
        and (coleccion <> 'solicitudes' or data->>'estado' = 'pendiente'))));
-- Nadie borra filas de verdad: los borrados se marcan (así se pueden recuperar)

drop policy if exists historial_ver on public.historial;
create policy historial_ver on public.historial for select using (mi_rol() = 'admin' and base_id = mi_base());

-- ---------- 8. Cambios en tiempo real entre dispositivos ----------
do $$ begin
  alter publication supabase_realtime add table public.registros;
exception when duplicate_object then null; when undefined_object then null;
end $$;

-- ---------- 9. Primera base y primer administrador ----------
--  Cambiá el nombre de la base o el correo si hace falta.
--  Después, creá tu cuenta desde la app con ESE MISMO correo.
do $$
declare b uuid;
begin
  if not exists (select 1 from bases) then
    insert into bases (nombre) values ('Base ETAC Punilla') returning id into b;
    insert into invitaciones (email, nombre, base_id, rol)
    values ('jorgematiasmaldonado@gmail.com', 'Jorge Maldonado', b, 'admin');
  end if;
end $$;

-- ---------- 10. Permisos de acceso para los usuarios que ingresan ----------
--  (los proyectos nuevos de Supabase no los dan solos; la seguridad fina la dan las reglas RLS de arriba)
grant usage on schema public to authenticated;
grant select                         on public.bases        to authenticated;
grant select, update, delete         on public.perfiles     to authenticated;
grant select, insert, update, delete on public.invitaciones to authenticated;
grant select, insert, update         on public.registros    to authenticated;
grant select                         on public.historial    to authenticated;
grant execute on function public.mi_base(), public.mi_rol(), public.mi_guardia() to authenticated;
