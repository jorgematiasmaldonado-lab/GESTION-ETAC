# ESTADO · Gestión de Personal · ETAC

> Archivo que leen Jarvis y Claude Code para saber cómo va el proyecto.
> Lo actualiza Claude Code al final de cada sesión de trabajo (ver `CLAUDE.md`).
> Primera versión armada por Claude Code a partir del código y los commits. El porcentaje es una estimación: corregilo si no coincide.

**Autor:** Maldonado Jorge Matias
**Última actualización:** 11/12/2026

## Descripción
Sistema de gestión de personal de ETAC: guardias, francos, horas extras, licencias, talleres y más. Funciona sin internet y sincroniza con una base en línea en Supabase.

## Avance
**80 %** · **Fase 6 — Roles por guardia y solicitudes de borrado.**

## Último trabajo hecho
- Educación física: se agregó el turno tarde, que es opcional.
- En el turno tarde se cargan solo los que fueron. Los demás no cuentan como ausentes.
- El porcentaje de asistencia sigue saliendo del turno mañana, que es obligatorio.
- Los turnos tarde suman en el total, en la valoración y en los informes.
- El mensaje de WhatsApp detecta el turno por la hora de inicio.
- Versión de la app subida a v5.7.

## Pendientes
- [ ] Ejecutar en Supabase el archivo 3_roles_por_guardia.sql.
- [ ] Dar de alta a los administrativos de cada guardia.
- [ ] Actualizar el manual de uso con la nube, los roles y los módulos nuevos.
- [ ] Agregar un README con la descripción del sistema.
- [ ] Probar la sincronización entre varias computadoras.
- [ ] Revisar que no queden datos personales en el repositorio público.

## Problemas conocidos
- El archivo LEEME.txt muestra un teléfono y un email de contacto en un repositorio público.

## Próximos pasos
- Ejecutar el SQL de roles en Supabase.
- Probar con un administrativo real de una guardia.
- Actualizar el manual de uso.
