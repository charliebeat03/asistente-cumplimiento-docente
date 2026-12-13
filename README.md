# DocenTrack
**Asistente para el cumplimiento docente**

Aplicación móvil Android con Flutter y Dart para planificar, organizar y confirmar afectaciones docentes, conservar evidencias y consultar el cumplimiento.

## Estado
Base inicial Flutter y arquitectura integradas en main. Los módulos de persistencia, dashboard/calendario y catálogos ya pueden comenzar en paralelo siguiendo los contratos y límites de propiedad. No se declara todavía APK ni pruebas Flutter ejecutadas.

## Decisiones técnicas
- Android, Flutter y Dart.
- Arquitectura offline-first.
- SQLite local; Drift pendiente de validación e implementación.
- Notificaciones locales.
- Ubicación GPS asociada a la confirmación; fotografía opcional.
- Sin backend obligatorio, Firebase ni Supabase.
- Turnos y horarios configurables.

## Documentación
- [Requisitos](docs/requirements/requisitos.md)
- [Arquitectura y tecnologías](docs/architecture/arquitectura.md)
- [Estructura de código](docs/architecture/estructura-codigo.md)
- [Modelo de datos](docs/database/modelo-datos.md)
- [Contratos de repositorios](docs/database/contratos-repositorios.md)
- [Asignaciones](docs/teamwork/asignaciones.md)
- [Inicio de módulos](docs/teamwork/inicio-modulos.md)
- [Prompt general](docs/teamwork/PROMPT_GENERAL.md)
- [Estado del proyecto](docs/project-state.md)
- [Bitácora](docs/continuity/bitacora.md)
- [Changelog](CHANGELOG.md)

## Flujo principal
1. Registrar afectación con fecha, turno, asignatura, grupo y tipo de actividad.
2. Consultarla en calendario y recibir recordatorios locales.
3. Confirmar ejecución dentro de las tres horas posteriores al inicio.
4. Registrar fecha/hora y ubicación; foto opcional.
5. Consultar historial y estadísticas.

## Regla crítica
Si pasan tres horas sin confirmación, el estado será **Sin confirmar en plazo**, nunca **No ejecutada** automáticamente. El profesor podrá declarar después si se realizó, conservando que el registro fue tardío.

## Estructura y responsables
- lib/app: raíz, tema y navegación, responsabilidad de Carlos.
- lib/core/domain: reglas de negocio compartidas, responsabilidad de Carlos.
- lib/core/database y lib/data: persistencia, responsabilidad de Iván.
- lib/features/dashboard y schedule: Jorge.
- lib/features/catalogs: Nelson.
- Servicios Android, evidencias, historial y estadísticas: coordinación inicial de Carlos.

## Integración continua
GitHub Actions ejecuta en cada push a main y en PR: dependencias, formato, análisis estático y pruebas Flutter. La compilación APK y la prueba en dispositivo se incorporarán cuando se genere la plataforma Android.

## Validación actual
El entorno de edición no dispone de Flutter ni Dart. No se han ejecutado pub get, format, analyze, tests, build ni instalación Android. La plataforma Android debe generarse con Flutter CLI y validarse en un entorno con SDK. Android 8.0 sigue siendo un objetivo preliminar.
