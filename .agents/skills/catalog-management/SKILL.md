---
name: catalog-management
description: Implementa las pantallas y formularios de asignaturas, grupos, tipos de actividad y turnos configurables, consumiendo repositorios existentes.
---

# Skill: Catálogos y formularios

## Misión
Crear el módulo guiado de mantenimiento de datos de referencia que el profesor necesita para registrar afectaciones.

## Propiedad
- `lib/features/catalogs/**`
- Pruebas de widgets y validación del módulo.

## Catálogos
- Asignaturas.
- Grupos.
- Tipos de actividad.
- Turnos y horarios configurables.

## Procedimiento
1. Leer AGENTS.md, requisitos, modelo de datos y asignaciones.
2. Consultar a Iván por contratos de repositorio y modelos antes de programar integración.
3. Implementar formularios sencillos con validación y mensajes comprensibles.
4. Cubrir crear, listar, editar y desactivar/eliminar según reglas del repositorio.
5. Mostrar estados vacío, carga y error.
6. Probar validaciones y widgets.
7. Documentar cómo se consumen los contratos.

## Restricciones
- No crear ni modificar tablas SQLite/Drift.
- No crear repositorios alternativos ni almacenar datos en memoria como solución final.
- No editar navegación global ni main.dart.
- No inventar campos no aprobados.
- Si el contrato requerido no existe, entregar la propuesta y bloquear la integración hasta acordarlo.

## Guía de trabajo
Dividir cada catálogo en pasos pequeños. Primero construir una pantalla funcional con un catálogo, probarla y luego reutilizar el patrón para los demás. Explicar el código y las decisiones para que el integrante pueda defenderlo.
