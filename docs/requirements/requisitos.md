# Requisitos del sistema

## Propósito y alcance
DocenTrack apoya al profesor en la planificación, seguimiento y confirmación de afectaciones docentes. Su funcionamiento esencial será local y no dependerá de Internet.

## Actores
- **Profesor:** registra actividades, confirma ejecuciones, aporta evidencias y consulta resultados.
- **Otro profesor:** intercambia planificaciones mediante importación/exportación offline. La sincronización automática queda para una mejora futura.

## Requisitos funcionales
| ID | Descripción |
|---|---|
| RF01 | Registrar, modificar y eliminar afectaciones. |
| RF02 | Gestionar asignaturas, grupos, turnos y tipos de actividad. |
| RF03 | Consultar calendario y listados. |
| RF04 | Identificar actividades próximas, en curso y pendientes de confirmar. |
| RF05 | Emitir notificaciones locales configurables. |
| RF06 | Confirmar ejecución dentro de las tres horas posteriores al inicio. |
| RF07 | Registrar ubicación GPS asociada a la confirmación. |
| RF08 | Adjuntar fotografía opcional. |
| RF09 | Consultar historial de estados y confirmaciones. |
| RF10 | Mostrar estadísticas de cumplimiento. |
| RF11 | Exportar e importar planificaciones. |
| RF12 | Conservar datos al cerrar o reiniciar el dispositivo. |

## Reglas de negocio
1. El plazo se calcula desde la fecha y hora de inicio planificadas.
2. Turnos y horarios configurables, no rígidos en el código.
3. Confirmación dentro del plazo: **Ejecutada en plazo**.
4. Confirmación posterior: **Ejecutada fuera de plazo**.
5. Vencimiento sin confirmación: **Sin confirmar en plazo**. No significa que no se haya realizado.
6. El profesor podrá declarar posteriormente si se ejecutó o no; se conservará la hora real del registro.
7. Todo cambio relevante se registra en historial.
8. La fotografía es opcional. La ubicación se considera evidencia requerida en el alcance inicial; se debe gestionar con permiso explícito y definir el comportamiento si GPS no está disponible.
9. Una cancelación conservará motivo y fecha.

## Estados propuestos
- Programada
- Próxima
- En curso
- Sin confirmar en plazo
- Ejecutada en plazo
- Ejecutada fuera de plazo
- No ejecutada
- Cancelada

Próxima y En curso podrán derivarse de fecha/hora actual. Los estados de confirmación se persistirán o reconstruirán consistentemente.

## Requisitos no funcionales
- RNF01 Operación offline.
- RNF02 Persistencia local fiable.
- RNF03 Interfaz clara y formularios breves.
- RNF04 Permisos de ubicación/cámara solicitados en contexto.
- RNF05 Validación de campos y relaciones.
- RNF06 Rendimiento adecuado en dispositivos modestos.
- RNF07 Separación de interfaz, negocio y persistencia.
- RNF08 Compatibilidad Android probada y documentada.
- RNF09 Trazabilidad de fechas y estados.
- RNF10 Recuperación y reprogramación de notificaciones tras reinicios.

## Casos de uso
CU01 Crear afectación; CU02 editar/cancelar; CU03 consultar calendario; CU04 recibir recordatorio; CU05 confirmar con ubicación; CU06 adjuntar foto opcional; CU07 consultar historial; CU08 consultar estadísticas; CU09 exportar; CU10 importar.

## Criterios de aceptación iniciales
- Los datos sobreviven al cierre y reapertura.
- El plazo se calcula desde el inicio configurado.
- El vencimiento sin confirmación no marca automáticamente No ejecutada.
- Una confirmación tardía conserva su hora y clasificación.
- La ubicación queda asociada y la foto no es obligatoria.
- Las funciones principales operan sin conexión.
