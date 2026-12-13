# DocenTrack
**Asistente para el cumplimiento docente**

Aplicación móvil Android con Flutter y Dart para planificar, organizar y confirmar afectaciones docentes, conservar evidencias y consultar el cumplimiento.

## Estado
Fase inicial de requisitos y documentación. La implementación aún no ha comenzado. No se declara APK ni pruebas de ejecución.

## Decisiones técnicas aprobadas
- Android, Flutter y Dart.
- Arquitectura offline-first: funciones esenciales sin Internet.
- SQLite local, con Drift como capa de acceso tipada propuesta.
- Notificaciones locales.
- Ubicación GPS asociada a la confirmación; fotografía opcional.
- Sin backend obligatorio, Firebase ni Supabase.
- Equipo de cuatro integrantes.
- Turnos y horarios configurables.

## Documentación
- [Requisitos](docs/requirements/requisitos.md)
- [Arquitectura y tecnologías](docs/architecture/arquitectura.md)
- [Modelo de datos](docs/database/modelo-datos.md)
- [Organización del equipo](docs/teamwork/organizacion.md)
- [Plan de iteraciones](docs/plan/iteraciones.md)
- [Decisiones técnicas y uso de IA](docs/decisions/decisiones-y-ia.md)
- [Registro de cambios](CHANGELOG.md)

## Flujo principal
1. Registrar afectación con fecha, turno, asignatura, grupo y tipo de actividad.
2. Consultarla en calendario y recibir recordatorios locales.
3. Confirmar ejecución dentro de las tres horas posteriores al inicio.
4. Registrar fecha/hora y ubicación; foto opcional.
5. Consultar historial y estadísticas.

## Regla crítica
Si pasan tres horas sin confirmación, el estado será **Sin confirmar en plazo**, nunca **No ejecutada** automáticamente. El profesor podrá declarar después si se realizó, conservando que el registro fue tardío.

## Estructura prevista
~~~text
lib/
  app/
  core/database/
  core/notifications/
  core/location/
  data/models/
  data/repositories/
  data/datasources/
  features/dashboard/
  features/schedule/
  features/activities/
  features/evidence/
  features/history/
  features/statistics/
  main.dart
assets/icons/
assets/images/
test/
docs/
~~~

## Desarrollo y pruebas
Se prevé fijar versiones de Flutter/Dart y dependencias al comenzar la implementación. GitHub Actions podrá ejecutar formato, análisis, pruebas y compilación APK. La APK deberá probarse en un dispositivo Android real o emulador. Android 8.0 es solo un objetivo mínimo preliminar hasta validar dependencias y dispositivos.


## Trabajo colaborativo con agentes de IA
- [Instrucciones obligatorias para agentes](AGENTS.md)
- [Guía principal de agentes](docs/teamwork/guia-agentes.md)
- [Asignaciones por integrante](docs/teamwork/asignaciones.md)
- [Prompt general para el equipo](docs/teamwork/PROMPT_GENERAL.md)
- [Estado actual y continuidad](docs/project-state.md)
- [Bitácora cronológica](docs/continuity/bitacora.md)

Skills especializadas disponibles en `.agents/skills/`: arquitectura e integración, persistencia, UI/calendario, catálogos, servicios Android/evidencias, calidad/pruebas y continuidad.
