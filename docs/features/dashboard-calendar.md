# Dashboard y calendario

## Alcance de este módulo

Este módulo contiene las primeras pantallas de resumen docente y consulta mensual del calendario:

- `DashboardPage`: saludo, fecha actual, tarjetas de resumen y lista de próximas actividades.
- `SchedulePage`: navegación entre meses, selección de fecha y vista de actividades del día.
- Pruebas de widgets para los estados principales y la interacción del calendario.

## Estado de implementación

Las pantallas están creadas dentro de `lib/features/dashboard` y `lib/features/schedule`. El calendario calcula la distribución de días con la API estándar de Dart y no necesita un paquete externo.

Los datos mostrados son demostrativos. No representan registros guardados ni estadísticas reales. Se reemplazarán por consultas a los contratos aprobados de Iván cuando estén disponibles.

## Contratos y límites

- Las pantallas no importan Drift ni acceden a SQLite.
- No se han creado entidades de persistencia ni repositorios alternativos.
- El módulo no modifica la navegación global, `main.dart`, tema compartido ni configuración Android.
- La composición de estas páginas en la navegación de la aplicación debe realizarla Carlos, propietario de `lib/app/**`.

## Próximos pasos

1. Revisar y aprobar las entidades y consultas de actividades que publique Iván.
2. Sustituir los datos demostrativos por datos del repositorio, manteniendo widgets desacoplados.
3. Acordar con Carlos la integración de ambas páginas en los destinos globales.
4. Ejecutar formato, análisis, pruebas Flutter y validación visual en Android mediante CI/dispositivo.
5. Ampliar la agenda con filtros por día/semana/mes cuando se cierre el alcance funcional.

## Control de calidad

La primera ejecución de CI detectó diferencias de formato en los archivos Dart del calendario y sus pruebas. Se corrigió el formato en la rama; queda pendiente que una nueva ejecución confirme formato, análisis estático, pruebas y compilación Android.
