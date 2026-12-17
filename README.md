# DocenTrack
**Asistente para el cumplimiento docente**

Aplicación móvil Android desarrollada con Flutter y Dart para planificar actividades docentes, administrar catálogos, registrar resultados y consultar el historial. Arquitectura offline-first con persistencia local SQLite mediante Drift; no requiere backend ni conexión a Internet para las funciones principales.

## Estado actual
- PR #10 integrado en `main`: edición de actividades, evidencia GPS/fotográfica, estadísticas, transferencia de copias locales, recordatorios e identidad visual.
- Formulario de creación y pantalla de Historial integrados previamente mediante PR #9.
- Navegación Material 3 con cinco módulos: Inicio, Calendario, Catálogos, Estadísticas e Historial.
- La regla de tres horas conserva las actividades sin confirmar en plazo; nunca las marca automáticamente como «No ejecutada».
- Android mínimo configurado: 8.0 (API 26).
- **Pendiente de validación física:** instalar y probar permisos, GPS, cámara, notificaciones, persistencia y restauración en un teléfono/emulador Android.

## Tecnologías
- Flutter + Dart.
- SQLite local mediante Drift.
- GPS mediante Geolocator.
- Captura opcional de fotografía mediante Image Picker.
- Recordatorios locales mediante Flutter Local Notifications.
- Exportación e importación de copias JSON sin Internet.
- Sin backend obligatorio.

## Flujo implementado
1. Configurar asignaturas, grupos, tipos de actividad y turnos.
2. Crear, editar y consultar actividades en Inicio y Calendario.
3. Declarar explícitamente el resultado de la actividad.
4. Confirmar ejecución con ubicación GPS y fotografía opcional.
5. Consultar el historial de estados y declaraciones.
6. Revisar estadísticas mensuales.
7. Exportar e importar copias locales de los datos.

## Regla crítica
Si pasan tres horas sin confirmación, la actividad pasa a «Sin confirmar en plazo», nunca a «No ejecutada» automáticamente. El profesor puede declarar el resultado posteriormente y el sistema conserva el momento de la declaración.

## Validación y APK
- PR #10: [integración final de funcionalidades e identidad](https://github.com/charliebeat03/asistente-cumplimiento-docente/pull/10), integrado mediante squash en `main`.
- CI PR #10: [run #50091681309](https://github.com/charliebeat03/asistente-cumplimiento-docente/actions/runs/50091681309), correcto: formato, análisis, pruebas, generación Android, identidad y APK release.
- APK release: 60,586,228 bytes. SHA-256: `64ce2f557d3c537e1b15c15319579558fe13f3a2c2e7fea2a5caf535c6c06fd5`.
- CI de `main` tras la integración: [run #50094078214](https://github.com/charliebeat03/asistente-cumplimiento-docente/actions/runs/50094078214), pendiente de completar en el momento de esta actualización.
- La compilación e integridad del APK han sido verificadas; esto no sustituye la instalación y prueba funcional en Android real/emulador.

## Documentación
- [Requisitos](docs/requirements/requisitos.md)
- [Arquitectura](docs/architecture/arquitectura.md)
- [Modelo de datos](docs/architecture/modelo-datos.md)
- [Identidad visual](docs/design/identidad-visual.md)
- [Estado del proyecto](docs/project-state.md)
- [Bitácora de continuidad](docs/continuity/bitacora.md)
- [Changelog](CHANGELOG.md)

## Equipo
Equipo de cuatro integrantes:
- Carlos: coordinación, arquitectura e integración.
- Iván: persistencia SQLite/Drift.
- Jorge: Dashboard y Calendario.
- Nelson: Catálogos.
