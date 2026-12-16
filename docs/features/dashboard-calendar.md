# Dashboard y calendario

## Alcance del módulo

Este módulo incorpora las pantallas de resumen docente y consulta mensual del calendario:

- `DashboardPage`: saludo, fecha actual, indicadores de resumen y próximas actividades.
- `SchedulePage`: navegación entre meses, selección de fecha y actividades del día.
- Pruebas de widgets para las pantallas y sus interacciones principales.

## Implementación y estado de los datos

Las pantallas están implementadas en `lib/features/dashboard` y `lib/features/schedule`. El calendario calcula los días y el desplazamiento inicial de cada mes con la API estándar de Dart.

Los datos que aparecen en el dashboard y el calendario son fixtures demostrativos. No representan registros guardados ni estadísticas reales. La conexión a datos persistidos se hará cuando Iván publique los modelos y consultas definitivos.

## Límites de responsabilidad

- Las pantallas no importan Drift ni acceden directamente a SQLite.
- No se han creado entidades de persistencia ni repositorios alternativos.
- No se modifican `lib/app/**`, `lib/main.dart`, la configuración Android ni archivos de otros integrantes.
- La conexión con la navegación raíz se coordina con Carlos, responsable de la composición global.
- La regla del plazo de tres horas se mantiene en la capa de dominio; este módulo no reclasifica vencimientos ni convierte automáticamente la falta de confirmación en «No ejecutada».

## Pendientes para completar la integración

1. Recibir de Iván los modelos y contratos definitivos para observar actividades por rango y consultar sus estados.
2. Sustituir los fixtures por datos del repositorio, sin mover lógica de persistencia a los widgets.
3. Coordinar con Carlos el reemplazo de los placeholders de Inicio y Calendario por estas páginas.
4. Instalar y recorrer la aplicación en un dispositivo o emulador Android para validar visualmente las pantallas.
5. Ajustar la vista a partir de esa prueba y de los criterios funcionales finales del equipo.

## Calidad y artefacto Android

La rama `feat/jorge-ui-calendar` superó en GitHub Actions formato Dart, análisis estático, las 8 pruebas Flutter, generación de la plataforma Android, compilación release y carga del artefacto.

Ejecución final verificada: [GitHub Actions #49682151094](https://github.com/charliebeat03/asistente-cumplimiento-docente/actions/runs/49682151094).

Artefacto: `docentrack-android-apk`, 20,679,306 bytes. GitHub indica que expira el 30 de diciembre de 2026. [Descargar desde la ejecución](https://github.com/charliebeat03/asistente-cumplimiento-docente/actions/runs/49682151094).

La compilación en CI confirma que se genera el APK; no sustituye la instalación y prueba funcional en un dispositivo físico o emulador. La PR de este módulo está lista para revisión, pero la conexión a persistencia y la composición final de la navegación siguen siendo tareas de integración del equipo.
