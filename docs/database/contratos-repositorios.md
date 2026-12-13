# Contratos compartidos de datos para DocenTrack

**Estado: propuesta para revisión de Iván David y aprobación de Carlos.** Iván valida y concreta la implementación SQLite/Drift. Las firmas son conceptuales, no código compilable obligatorio.

## Reglas comunes
- Persistencia local como única fuente de verdad.
- Las pantallas no acceden directamente a SQLite ni a tablas Drift.
- Repositorios asíncronos exponen tipos de dominio, no filas de base de datos.
- IDs estables, timestamps completos y claves foráneas.
- Cambios de afectación e historial deben ser transaccionales.
- No eliminar evidencias ni historial accidentalmente.
- Ningún flujo esencial requiere Internet.

## Entidades mínimas
- **Subject:** id, name obligatorio, code opcional, isActive.
- **StudentGroup:** id, name obligatorio, description opcional, isActive.
- **ActivityType:** id, name obligatorio, description opcional, isActive.
- **TeachingShift:** id, name, startTime, endTime, weekdays, isActive.
- **TeachingActivity:** id, plannedStart, plannedEnd opcional, subjectId, groupId, activityTypeId, shiftId opcional, description opcional, status, createdAt, updatedAt.
- **ActivityEvidence:** id, activityId, confirmedAt, latitude, longitude, accuracyMeters, locationCapturedAt, photoPath opcional, notes opcional, clasificación de confirmación.
- **ActivityStatusEvent:** id, activityId, previousStatus, newStatus, occurredAt, reason opcional, source user/system.

## Repositorios propuestos
Firmas conceptuales para orientar la implementación:

```dart
abstract interface class SubjectRepository {
  Stream<List<Subject>> watchAll({bool includeInactive = false});
  Future<Subject?> getById(String id);
  Future<void> save(Subject subject);
  Future<void> setActive(String id, bool isActive);
}

abstract interface class GroupRepository {
  Stream<List<StudentGroup>> watchAll({bool includeInactive = false});
  Future<StudentGroup?> getById(String id);
  Future<void> save(StudentGroup group);
  Future<void> setActive(String id, bool isActive);
}

abstract interface class ActivityTypeRepository {
  Stream<List<ActivityType>> watchAll({bool includeInactive = false});
  Future<void> save(ActivityType type);
  Future<void> setActive(String id, bool isActive);
}

abstract interface class TeachingShiftRepository {
  Stream<List<TeachingShift>> watchAll({bool includeInactive = false});
  Future<void> save(TeachingShift shift);
  Future<void> setActive(String id, bool isActive);
}

abstract interface class TeachingActivityRepository {
  Stream<List<TeachingActivity>> watchRange(DateTime from, DateTime to);
  Future<TeachingActivity?> getById(String id);
  Future<String> create(TeachingActivity activity);
  Future<void> update(TeachingActivity activity);
  Future<void> cancel(String id, {String? reason});
  Future<void> recordConfirmation(
      TeachingActivity activity, ActivityEvidence evidence);
}
```

## Dependencias por integrante
- **Iván:** valida contratos, define modelos Dart definitivos, esquema Drift, migraciones, repositorios, transacciones y pruebas.
- **Nelson:** implementa formularios de catálogos usando entidades y contratos acordados. No crea tablas ni repositorios alternativos.
- **Jorge:** implementa dashboard/calendario con fixtures inicialmente. Luego conecta consultas confirmadas por Iván.
- **Carlos:** integra servicios transversales, reglas, navegación y composición de dependencias.

## Criterios de aceptación
- Alta, edición y desactivación de catálogos.
- Integridad referencial en afectaciones.
- Consulta de actividades por rango.
- Confirmación e historial guardados atómicamente.
- Persistencia tras reinicio y migraciones probadas.
- Vencimiento sin confirmación no genera estado No ejecutada.

Iván debe responder con contratos aceptados, ajustes, tipos definitivos, estrategia de IDs, política temporal y consultas pendientes. Carlos aprueba el contrato compartido antes de conectar dependencias reales.
