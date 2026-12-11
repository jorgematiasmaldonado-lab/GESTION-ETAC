-- =====================================================================
--  ROLES POR GUARDIA (versión 5.6)
--  Agrega el rol "Administrativo de guardia" y deja al "Jefe de guardia"
--  solo para consultar. Ejecutar UNA vez en Supabase:
--  SQL Editor > New query > pegar todo > Run.
--
--  admin       = Administrador: ve, carga, modifica y borra todo
--  lectura     = Solo lectura (Jefe y Subjefe de base): ve toda la base
--  admguardia  = Administrativo de guardia: ve y carga SOLO su guardia,
--                no puede borrar (pide autorización con una solicitud)
--  guardia     = Jefe de guardia: ve SOLO su guardia, no modifica nada
-- =====================================================================

-- 1. Permitir el rol nuevo
alter table public.perfiles     drop constraint if exists perfiles_rol_check;
alter table public.perfiles     add  constraint perfiles_rol_check     check (rol in ('admin','lectura','admguardia','guardia'));
alter table public.invitaciones drop constraint if exists invitaciones_rol_check;
alter table public.invitaciones add  constraint invitaciones_rol_check check (rol in ('admin','lectura','admguardia','guardia'));

-- 2. Ver: administración y solo lectura ven toda la base; los roles de guardia, su guardia y los datos generales
drop policy if exists registros_ver on public.registros;
create policy registros_ver on public.registros for select using (
  base_id = mi_base() and (
    mi_rol() in ('admin','lectura')
    or (mi_rol() in ('admguardia','guardia') and (guardia is null or guardia = mi_guardia()))
  ));

-- 3. Cargar: administración, o el administrativo en su guardia (sin borrar y sin resolver solicitudes)
drop policy if exists registros_cargar on public.registros;
create policy registros_cargar on public.registros for insert with check (
  base_id = mi_base() and (
    mi_rol() = 'admin'
    or (mi_rol() = 'admguardia' and guardia = mi_guardia() and not borrado
        and (coleccion <> 'solicitudes' or data->>'estado' = 'pendiente'))
  ));

-- 4. Modificar: lo mismo. El administrativo no puede marcar nada como borrado
--    ni cambiar una solicitud ya resuelta. El jefe de guardia no modifica nada.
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

-- Resultado: tiene que mostrar las 3 reglas
select policyname from pg_policies where tablename = 'registros' order by 1;
