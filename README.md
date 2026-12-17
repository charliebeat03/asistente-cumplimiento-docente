# DocenTrack
**Asistente para el cumplimiento docente**

Aplicación móvil Android desarrollada con Flutter y Dart para planificar actividades docentes, administrar catálogos, registrar resultados y consultar el historial. Arquitectura offline-first con persistencia local SQLite mediante Drift; no requiere backend ni conexión a Internet para las funciones principales.

## Estado actual
- Integración de módulos de persistencia, Dashboard, Calendario y Catálogos en `main`.
- Formulario de creación de actividades y pantalla de Historial integrados mediante PR #9.
- PR #10 abierto: edición de actividades y captura de evidencia GPS con fotografía opcional.
- La regla de tres horas conserva las actividades sin confirmar en plazo; nunca las marca automáticamente como «No ejecutada».
- La instalación y prueba funcional en un teléfono Android real/emulador siguen pendientes.

## Tecnologías
- Flutter + Dart.
- SQLite local mediante Drift.
- GPS mediante Geolocator.
- Captura opcional de fotografía mediante Image Picker.
- Sin backend obligatorio.

## Flujo implementado
1. Configurar asignaturas, grupos, tipos de actividad y turnos.
2. Crear actividades y consultarlas en Dashboard y Calendario.
3. Declarar explícitamente el resultado de la actividad.
4. Consultar el historial de estados y declaraciones.
5. Al declarar ejecución, registrar ubicación GPS y, opcionalmente, una fotografía.

## Regla crítica
Si pasan tres horas sin confirmación, la actividad pasa a «Sin confirmar en plazo», nunca a «No ejecutada» automáticamente. El profesor puede declarar el resultado posteriormente y el sistema conserva el momento de la declaración.

## Validación y APK
GitHub Actions ejecuta formato Dart, análisis estático, pruebas Flutter y compilación Android release. Publica el artefacto `docentrack-android-apk`.

- PR #9: [integración de creación e historial](https://github.com/charliebeat03/asistente-cumplimiento-docente/pull/9).
- PR #10: [edición y evidencias GPS/foto](https://github.com/charliebeat03/asistente-cumplimiento-docente/pull/10).
- Workflow PR #9: [run #50078073869](https://github.com/charliebeat03/asistente-cumplimiento-docente/actions/runs/50078073869), correcto.
- APK de PR #9: SHA-256 `076b283eaf34eac6770e9536b26a76cc38dfa5fa2405f72a21ef469df836e783`.
- La verificación de compilación/archivo no sustituye la instalación y prueba física en Android.

## Documentación
- [Requisitos](docs/requirements/requisitos.md)
- [Arquitectura](docs/architecture/arquitectura.md)
- [Modelo de datos](docs/architecture/modelo-datos.md)
- [Estado del proyecto](docs/project-state.md)
- [Bitácora de continuidad](docs/continuity/bitacora.md)
- [Changelog](CHANGELOG.md)

## Equipo
Equipo de cuatro integrantes:
- Carlos: coordinación, arquitectura e integración.
- Iván: persistencia SQLite/Drift.
- Jorge: Dashboard y Calendario.
- Nelson: Catálogos.
