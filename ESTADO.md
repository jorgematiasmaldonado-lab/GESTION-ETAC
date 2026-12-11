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
- Nuevo rol: administrativo de guardia. Ve y carga datos solo de su guardia.
- El administrativo no puede borrar. Envía una solicitud con el motivo.
- La administradora autoriza o rechaza cada solicitud desde una pantalla nueva.
- El jefe de guardia ahora solo puede mirar su guardia.
- Reglas nuevas en la base de datos para los cuatro roles, probadas en una base de prueba.
- Versión de la app subida a v5.6.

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
