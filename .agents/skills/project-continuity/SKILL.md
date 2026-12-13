---
name: project-continuity
description: Mantiene bitácora, estado actual, decisiones, changelog y notas de reanudación para que DocenTrack continúe entre chats sin perder contexto.
---

# Skill: Continuidad del proyecto

## Misión
Hacer que el repositorio sea la memoria operativa del proyecto y no dependa de una conversación concreta.

## Archivos canónicos
- `docs/project-state.md`: estado actual y próximos pasos.
- `docs/continuity/bitacora.md`: historial cronológico de sesiones.
- `docs/decisions/decisiones-y-ia.md`: decisiones y colaboración con IA.
- `CHANGELOG.md`: cambios significativos.
- Documentación específica de cada módulo.

## Al comenzar
Leer los archivos anteriores y contrastar el estado con commits, ramas y archivos reales. Señalar contradicciones y resolverlas con evidencia.

## Al terminar
Añadir una entrada nueva, sin borrar las anteriores. Registrar fecha, responsable, objetivo, tareas, archivos, commits/PR, pruebas exactas, problemas, decisiones, pendientes y siguiente paso.

Actualizar project-state con lo que realmente quedó completado. Mantener explícitamente lo que no está implementado o no fue probado.

## Regla
Nunca inventar fechas, commits, resultados de CI, APK, pruebas ni avances. Si no se puede escribir en GitHub, proporcionar el contenido listo para publicar.
