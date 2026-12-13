# Plan de iteraciones

| Iteración | Alcance | Resultado |
|---|---|---|
| 1 | Requisitos, arquitectura y documentación | Línea base técnica y académica |
| 2 | Diseño visual y navegación | Prototipo de pantallas |
| 3 | SQLite/Drift y persistencia | Base local y migraciones |
| 4 | Catálogos y afectaciones | CRUD y validaciones |
| 5 | Calendario y seguimiento | Vistas temporales y estados |
| 6 | Notificaciones y plazo | Recordatorios y control de tres horas |
| 7 | GPS, cámara y evidencias | Confirmación y foto opcional |
| 8 | Historial y estadísticas | Trazabilidad y métricas |
| 9 | Importación/exportación | Intercambio offline |
| 10 | Pruebas, optimización y APK | Versión instalable y documentación final |

## Cierre de iteración
Se documentará el alcance implementado, archivos modificados, integración, pruebas y resultados, decisiones nuevas, problemas, pendientes y limitaciones. No se declarará terminada una función sin evidencia de verificación.

## Hito inicial ejecutable
Navegación, panel principal, calendario y almacenamiento local básico.

## Restricciones
Priorizar herramientas gratuitas, no exigir Internet permanente ni servicios de pago, considerar Android modestos y probar la APK en dispositivo real o emulador.


## Coordinación paralela
El trabajo paralelo se realizará mediante las áreas de propiedad definidas en `docs/teamwork/asignaciones.md`, con contratos de datos acordados antes de que los módulos consumidores los utilicen. Cada agente seguirá `AGENTS.md`, usará su skill especializada, trabajará en rama propia y entregará PR o patch al líder. El estado y las sesiones se registran en `docs/project-state.md` y `docs/continuity/bitacora.md`.
