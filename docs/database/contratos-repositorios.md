# Contratos compartidos de datos para DocenTrack

**Estado: implementación inicial en la rama `feat/ivan-persistence`; pendiente de revisión y aprobación de Carlos.**

## Reglas comunes
- Persistencia local como única fuente de verdad; funciones esenciales offline.
- Las pantallas no acceden directamente a SQLite ni a Drift.
- Los repositorios exponen modelos Dart de dominio, nunca filas SQL.
- IDs estables, timestamps ISO-8601 UTC y claves foráneas.
- Cambios de actividad e historial deben ser transaccionales.
- Evidencias e historial no se borran en cascada.

## Modelos
- `Subject`, `StudentGroup`, `ActivityType`, `TeachingShift` en
  `lib/data/models/catalog_models.dart`.
- `TeachingActivity`, `ActivityEvidence`, `ActivityStatusEvent` en
  `lib/data/models/activity_models.dart`.
- El estado usa el enum compartido `ActivityStatus` de
  `lib/core/domain/activity_status.dart`; no se define un enum paralelo.

## Repositorios implementados
En `lib/data/repositories/catalog_repository.dart`:
- `SubjectRepository` / `LocalSubjectRepository`: `watchAll`, `getById`,
  `save`, `setActive`.
- `GroupRepository` / `LocalGroupRepository`: mismas operaciones.
- `ActivityTypeRepository` / `LocalActivityTypeRepository`:
  `watchAll`, `save`, `setActive`.
- `TeachingShiftRepository` / `LocalTeachingShiftRepository`:
  `watchAll`, `save`, `setActive`.

En `lib/data/repositories/teaching_activity_repository.dart`:
- `watchRange(from, to)`, `getById(id)`, `create(activity)`,
  `update(activity)`, `cancel(id, reason)`,
  `recordConfirmation(activity, evidence)` y
  `refreshExpiredUnconfirmed(now)`, `watchHistory(activityId)` y
  `getEvidence(activityId)`.

## Persistencia y transacciones
- `AppDatabase.open()` abre `docentrack.sqlite` en el directorio privado de
  la aplicación y ejecuta la migración necesaria.
- `AppDatabase.inMemory()` permite pruebas aisladas.
- `recordConfirmation` calcula la clasificación con
  `ConfirmationPolicy`; no confía en la clasificación suministrada por la UI.
- La evidencia, el estado final y el evento de historial se escriben
  atómicamente.
- `refreshExpiredUnconfirmed` registra transiciones automáticas a
  `awaitingOnTimeConfirmation`, nunca a `notExecuted`.

## Adaptación de módulos
Nelson expone el puerto de UI `CatalogsStore` en su módulo. La conversión
entre sus modelos de presentación y estos modelos de dominio debe realizarse
en el punto de composición/adaptación de Carlos, no dentro de las pantallas ni
de los repositorios de persistencia. Jorge consume el repositorio de
actividades para calendario y dashboard. Ninguno debe crear almacenamiento
paralelo.

## Pendiente de integración
- Revisión y aprobación de Carlos.
- Adaptador de composición entre `CatalogsStore` y los cuatro repositorios.
- Conexión de dashboard/calendario al repositorio de actividades.
- Decidir y probar el ciclo de invocación de `refreshExpiredUnconfirmed` al
  iniciar/reanudar la aplicación.
- Ejecutar CI y pruebas en emulador/dispositivo antes de integrar.
