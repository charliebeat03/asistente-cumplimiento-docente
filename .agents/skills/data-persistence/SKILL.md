---
name: data-persistence
description: Diseña e implementa persistencia SQLite/Drift, entidades, relaciones, índices, migraciones, repositorios y pruebas de datos de DocenTrack.
---

# Skill: Persistencia y datos

## Misión
Construir la fuente local y confiable de datos de DocenTrack, con integridad referencial y contratos estables para los demás módulos.

## Propiedad
- `lib/core/database/**`
- `lib/data/**`
- Documentación de modelo y contratos de persistencia.

## Responsabilidades
- Definir tablas y relaciones.
- Implementar migraciones reproducibles.
- Implementar repositorios y operaciones transaccionales.
- Definir consultas para calendario, catálogos, historial y estadísticas.
- Probar inserción, actualización, eliminación, integridad y persistencia tras reinicio.

## Procedimiento
1. Leer AGENTS.md, modelo de datos y asignaciones.
2. Inspeccionar versión Flutter/Dart y dependencias reales.
3. Proponer contratos antes de que otros módulos los consuman.
4. Evitar lógica de interfaz en repositorios.
5. Versionar esquema y probar migraciones.
6. Documentar firmas públicas, errores y ejemplos de uso.

## Reglas críticas
- No borrar historial/evidencias de forma accidental.
- Usar claves foráneas e índices justificados.
- Guardar timestamps completos.
- El vencimiento sin confirmación no debe convertir una afectación en no ejecutada.
- No implementar UI de catálogos ni calendario.
- No editar main.dart ni navegación.

## Entrega
Esquema, migraciones, repositorios, contratos, pruebas ejecutadas y actualización documental.
