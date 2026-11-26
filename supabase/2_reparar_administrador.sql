-- =====================================================================
--  REPARAR ACCESO DEL ADMINISTRADOR
--  Usar si al ingresar aparece "todavía no tiene acceso al sistema".
--  Antes: tenés que haber creado la cuenta desde la app (Crear mi cuenta).
--  Supabase > SQL Editor > New query > pegar todo > Run
-- =====================================================================
do $$
declare b uuid; u uuid; correo text := 'jorgematiasmaldonado@gmail.com';
begin
  select id into b from public.bases order by creada limit 1;
  if b is null then
    insert into public.bases (nombre) values ('Base ETAC Punilla') returning id into b;
  end if;
  select id into u from auth.users where lower(email) = lower(correo);
  if u is null then
    raise exception 'No existe la cuenta %. Primero creala desde la app con "Crear mi cuenta".', correo;
  end if;
  insert into public.invitaciones (email, nombre, base_id, rol, usada)
  values (correo, 'Jorge Maldonado', b, 'admin', true)
  on conflict (email) do update set base_id = b, rol = 'admin', usada = true;
  insert into public.perfiles (user_id, email, nombre, base_id, rol)
  values (u, correo, 'Jorge Maldonado', b, 'admin')
  on conflict (user_id) do update set base_id = b, rol = 'admin', activo = true;
end $$;

-- Resultado: tiene que mostrar una fila con rol = admin
select p.email, p.rol, p.activo, b.nombre as base
from public.perfiles p join public.bases b on b.id = p.base_id;
