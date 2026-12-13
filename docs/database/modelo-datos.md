# Modelo de datos inicial

## Criterios
SQLite será la base local y Drift la capa de acceso tipada propuesta. El modelo se ajustará durante la implementación.

## Entidades

### Asignatura
id, nombre, código opcional, activa.

### Grupo
id, nombre/código, descripción opcional, activo.

### TipoActividad
id, nombre (clase, consulta, práctica, evaluación u otra), descripción opcional.

### Turno
id, nombre configurable, hora_inicio, hora_fin y días aplicables. Los horarios no se codifican como universales.

### Afectacion
id, fecha_inicio, fecha_fin opcional, asignatura_id, grupo_id, tipo_actividad_id, turno_id opcional, descripción, estado_actual, created_at y updated_at.

### Evidencia
id, afectacion_id, fecha_confirmacion, latitud, longitud, precisión_metros, ubicacion_obtenida_at, foto_path opcional, observaciones y tipo_confirmacion (en plazo/tardía).

### HistorialEstado
id, afectacion_id, estado_anterior, estado_nuevo, fecha_evento, motivo opcional y origen (usuario/proceso automático).

## Relaciones
- Una asignatura, grupo, tipo de actividad y turno pueden relacionarse con muchas afectaciones.
- Una afectación puede tener una o varias evidencias, según el diseño final.
- Una afectación puede tener múltiples eventos de historial.

## Integridad
- Usar claves foráneas.
- No borrar evidencias ni historial en cascada sin decisión explícita.
- Validar fechas y relaciones requeridas.
- Guardar fecha/hora completa.
- La ruta de foto debe apuntar a un archivo gestionado por la app.
- Conservar historial aunque cambie el estado actual.

## Regla temporal
fecha_limite = fecha_inicio + 3 horas.

Si no hay evidencia al vencer, el estado será SIN_CONFIRMAR_EN_PLAZO. No se marca NO_EJECUTADA automáticamente. Una declaración posterior crea evento de historial y conserva la hora real.

## Índices previstos
Afectaciones por fecha_inicio y estado_actual; evidencias por afectacion_id; historial por afectacion_id y fecha_evento.

## Migraciones
Los cambios del esquema tras una versión instalada se realizarán mediante migraciones Drift/SQLite y se probarán para evitar pérdida de datos.
