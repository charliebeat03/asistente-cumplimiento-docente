# DocenTrack
**Asistente para el cumplimiento docente**

Aplicación móvil Android desarrollada con Flutter y Dart para planificar actividades docentes, administrar catálogos, registrar resultados y consultar el historial, con funcionamiento offline-first y persistencia local SQLite.

## Estado actual
- Integración principal completada en `main` mediante PR #8.
- Dashboard y calendario conectados a SQLite.
- Catálogos de asignaturas, grupos, tipos de actividad y turnos conectados a SQLite.
- Regla de tres horas y declaración explícita del resultado persistidas con historial.
- APK release generado por GitHub Actions y disponible como artefacto.
- La instalación y prueba funcional en un dispositivo Android todavía está pendiente.

## Tecnologías y decisiones
- Flutter + Dart.
- SQLite local mediante Drift.
- Arquitectura offline-first, sin backend obligatorio.
- Turnos configurables.
- El vencimiento de tres horas sin confirmación deja la actividad «Sin confirmar en plazo»; nunca la marca automáticamente como «No ejecutada».
- La declaración explícita posterior del profesor queda registrada con su fecha/hora y evento de auditoría.
- GPS y fotografía son parte del diseño de evidencias; su captura desde la interfaz está pendiente de completar.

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

## Flujo previsto
1. Configurar asignaturas, grupos, tipos de actividad y turnos.
2. Registrar actividades docentes con fecha y hora.
3. Consultarlas en Dashboard y Calendario.
4. Declarar el resultado y consultar los cambios de estado en Historial.
5. Incorporar evidencia de ubicación y fotografía cuando el flujo de captura esté habilitado.

## Organización del código
- `lib/app`: raíz, tema y navegación.
- `lib/core/domain`: reglas de negocio.
- `lib/core/database` y `lib/data`: SQLite/Drift y repositorios.
- `lib/features/dashboard` y `schedule`: resumen y calendario.
- `lib/features/catalogs`: catálogos.
- `docs/continuity/bitacora.md`: registro de decisiones y próximas tareas.

## Integración continua y APK
GitHub Actions ejecuta formato, análisis estático, pruebas Flutter y compilación Android release. El workflow genera temporalmente la plataforma Android y publica el APK como artefacto `docentrack-android-apk`.

Última compilación integrada:
- Workflow run: [#49972653710](https://github.com/charliebeat03/asistente-cumplimiento-docente/actions/runs/49972653710)
- Estado: correcto.
- Artefacto: `docentrack-android-apk`.
- La prueba real en dispositivo/emulador sigue pendiente.

## Equipo
Equipo de cuatro integrantes:
- Carlos: coordinación, arquitectura e integración.
- Iván: persistencia SQLite/Drift.
- Jorge: Dashboard y calendario.
- Nelson: catálogos.
