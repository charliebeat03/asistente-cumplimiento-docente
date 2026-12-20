# Contratos compartidos de datos para DocenTrack

**Estado: implementado e integrado en `main` mediante PR #7 y conectado a la UI mediante PR #8.**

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
  `watchAll`, `getById`, `save`, `setActive`.
- `TeachingShiftRepository` / `LocalTeachingShiftRepository`:
  `watchAll`, `save`, `setActive`.

En `lib/data/repositories/teaching_activity_repository.dart`:
- `watchRange(from, to)`, `getById(id)`, `create(activity)`,
  `update(activity)`, `cancel(id, reason)`,
  `recordConfirmation(activity, evidence)`,
  `recordReportedOutcome(id, wasExecuted, reportedAt, reason)`,
  `refreshExpiredUnconfirmed(now)`, `watchHistory(activityId)` y
  `getEvidence(activityId)`.

## Persistencia y transacciones
- `AppDatabase.open()` abre `docentrack.sqlite` en el directorio privado de
  la aplicación y ejecuta la migración necesaria.
- `AppDatabase.inMemory()` permite pruebas aisladas.
- `recordConfirmation` calcula la clasificación con
  `ConfirmationPolicy`; no confía en la clasificación suministrada por la UI.
- `recordConfirmation` lanza `StateError` si la actividad no existe, ya tiene
  una evidencia registrada o está cancelada o en estado definitivo
  (`completedOnTime`, `completedLate`, `notExecuted`). No duplica evidencias ni
  sobrescribe resultados definitivos.
- `DataTransferService.importJson` combina sin sobrescribir (`INSERT OR IGNORE`)
  y devuelve solo el número de filas realmente insertadas; si una evidencia con
  foto se ignora por duplicado, se borra la foto restaurada.
- La evidencia, el estado final y el evento de historial se escriben
  atómicamente.
- `refreshExpiredUnconfirmed` registra transiciones automáticas a
  `awaitingOnTimeConfirmation`, nunca a `notExecuted`.

## Adaptación de módulos
Nelson expone el puerto de UI `CatalogsStore` en su módulo. El adaptador
`SqliteCatalogsStore` implementa ese puerto mediante los cuatro repositorios
SQLite; no se crea almacenamiento paralelo. Dashboard y Calendario consumen
`TeachingActivityRepository` desde la composición raíz en `lib/app/app.dart`.

## Estado y pendientes
- PR #8 integró navegación, catálogos, adaptador SQLite y conexión de Dashboard/Calendario.
- `refreshExpiredUnconfirmed` se ejecuta al iniciar y reanudar la aplicación.
- `recordReportedOutcome` guarda resultado y evento de historial en una transacción.
- Pendiente: UI para crear/editar actividades, pantalla de historial completa y captura de evidencia GPS/foto.
- Pendiente prueba funcional en emulador/dispositivo Android.
