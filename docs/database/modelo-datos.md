# Modelo de datos de DocenTrack

## Persistencia
SQLite local mediante Drift. La conexión se abre en un isolate de fondo con
`NativeDatabase.createInBackground`. El esquema actual es la versión 1 y se
gestiona en `lib/core/database/schema.dart`; el inicializador y las migraciones
están en `lib/core/database/app_database.dart`.

## Entidades y tablas

| Entidad | Tabla | Campos principales |
|---|---|---|
| Asignatura | `subjects` | id, name, code, is_active, created_at, updated_at |
| Grupo | `student_groups` | id, name, description, is_active, created_at, updated_at |
| Tipo de actividad | `activity_types` | id, name, description, is_active, created_at, updated_at |
| Turno | `teaching_shifts` | id, name, start_minutes, end_minutes, weekdays_mask, is_active |
| Actividad docente | `teaching_activities` | planned_start/end, referencias a catálogos, description, status y timestamps |
| Evidencia | `activity_evidences` | activity_id, confirmed_at, coordenadas, precisión, ubicación, foto opcional y tipo de confirmación |
| Evento de estado | `activity_status_events` | activity_id, estado anterior/nuevo, occurred_at, reason y source |

Los identificadores son cadenas estables (UUID recomendados). Las fechas se
serializan como ISO-8601 en UTC con seis decimales fijos mediante
`DateTimeCodec`, para que el orden y los rangos TEXT de SQLite sean
lexicográficamente consistentes. Los turnos guardan minutos desde medianoche;
los días usan una máscara de bits con la convención DateTime.weekday
(lunes=1 ... domingo=7).

## Relaciones e integridad
- Una asignatura, grupo, tipo de actividad y turno pueden estar asociados a
  muchas actividades.
- Una actividad puede tener múltiples evidencias y eventos de estado.
- Las claves foráneas usan `ON DELETE RESTRICT`; no se borran evidencias ni
  historial al eliminar datos referenciados.
- Los catálogos se desactivan lógicamente (`is_active = 0`), no se eliminan.
- Índices para fecha de actividad, estado, referencias y cronología de eventos.

## Regla temporal inviolable
`fecha_limite = planned_start + 3 horas`.

Una confirmación exactamente en el límite todavía está en plazo, de acuerdo
con `ConfirmationPolicy`. Solo una hora posterior se clasifica como tardía.
Al vencer el plazo sin evidencia, `refreshExpiredUnconfirmed` cambia el estado
a `awaitingOnTimeConfirmation` («Sin confirmar en plazo») y registra el evento
de origen `system`. Nunca asigna automáticamente `notExecuted`.

La evidencia, la transición del estado y su evento de historial se guardan en
una única transacción. Si falla la inserción de evidencia, también se revierte
el cambio de estado y el evento.

## Migraciones
La versión se mantiene mediante `PRAGMA user_version`. Cada nueva versión
debe incorporar una migración incremental y pruebas que comprueben que los
datos existentes sobreviven. No se debe reemplazar el esquema instalado
mediante borrado/recreación.
