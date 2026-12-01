# ESTADO · Gestión de Personal · ETAC

> Archivo que leen Jarvis y Claude Code para saber cómo va el proyecto.
> Lo actualiza Claude Code al final de cada sesión de trabajo (ver `CLAUDE.md`).
> Primera versión armada por Claude Code a partir del código y los commits. El porcentaje es una estimación: corregilo si no coincide.

**Autor:** Maldonado Jorge Matias
**Última actualización:** 01/12/2026

## Descripción
Sistema de gestión de personal de ETAC: guardias, francos, horas extras, licencias, talleres y más. Funciona sin internet y sincroniza con una base en línea en Supabase.

## Avance
**75 %** · **Fase 5 — Versión 5: francos con vencimiento, licencias y contadores de carrera.**

## Último trabajo hecho
- Publica un resumen por persona para Jarvis: horas, francos, licencia anual y, aparte, carpetas médicas y ART, sin diagnósticos.
- Seguridad: pdf.js pasó de la versión 3.11.174, con una falla grave conocida, a la 6.5.438, y abre los PDF sin permitir que ejecuten código.
- Estado de gravidez con maternidad y lactancia automáticas.
- Módulo de Educación física.
- Buscar y quitar registros duplicados en todos los módulos.
- Francos por tipo con vencimiento, talleres, artículos y licencia médica o ART.
- Base en línea con Supabase, usuarios, permisos y sincronización sin conexión.

## Pendientes
- [ ] Agregar un README con la descripción del sistema.
- [ ] Probar la sincronización entre varias computadoras.
- [ ] Revisar que no queden datos personales en el repositorio público.

## Problemas conocidos
- El archivo LEEME.txt muestra un teléfono y un email de contacto en un repositorio público.

## Próximos pasos
- Probar la versión 5 con datos reales de una guardia.
- Escribir el README.
