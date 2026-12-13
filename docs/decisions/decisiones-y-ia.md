# Decisiones técnicas y colaboración con IA

## Decisiones aprobadas
| ID | Decisión | Justificación |
|---|---|---|
| DEC-001 | Nombre: DocenTrack | Nombre aprobado |
| DEC-002 | Repositorio: asistente-cumplimiento-docente | Identificador GitHub |
| DEC-003 | Flutter + Dart | Desarrollo Android mantenible |
| DEC-004 | Offline-first | Funciones esenciales sin Internet |
| DEC-005 | SQLite | Persistencia relacional local |
| DEC-006 | Drift | Acceso tipado y migraciones |
| DEC-007 | Notificaciones locales | Recordatorios sin servidor |
| DEC-008 | GPS y fotografía opcional | Evidencias de confirmación |
| DEC-009 | Equipo de cuatro | Organización acordada |
| DEC-010 | Turnos configurables | Adaptación a horarios reales |
| DEC-011 | Sin confirmar no significa no ejecutada | Evitar inferencias incorrectas |

## Regla de negocio crítica
El plazo máximo es de tres horas desde el inicio planificado. Si vence sin confirmación, se registra SIN_CONFIRMAR_EN_PLAZO. Solo el profesor podrá declarar posteriormente si se realizó o no, conservándose la fecha real de registro.

## Uso de IA
Se utilizará como apoyo en análisis de requisitos, comparación tecnológica, arquitectura, modelo de datos, documentación, implementación, depuración y diseño de pruebas.

## Validación humana obligatoria
El equipo debe verificar requisitos, revisar código sugerido, ejecutar análisis y pruebas, probar en Android, validar permisos y modo offline, corregir errores y comprender los componentes antes de defenderlos. Un texto o código generado por IA no demuestra por sí solo que funcione.

## Registro de cada sesión
Cada iteración añadirá fecha, objetivo, tareas, archivos, decisiones, pruebas y resultados, problemas, pendientes, contribución de IA y validación realizada por integrantes.

## Estado
Esta es una línea base de planificación. Los paquetes y versiones exactas, mínimo Android, diseño final y esquema físico se confirmarán durante implementación y pruebas.
