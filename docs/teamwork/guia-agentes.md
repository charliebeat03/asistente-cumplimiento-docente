# Guía principal del sistema de agentes de DocenTrack

## 1. Propósito
Coordinar el trabajo de varias personas y asistentes de IA como si fueran un pequeño equipo de desarrollo. Cada IA asume un rol especializado, sigue las mismas reglas y entrega módulos integrables.

## 2. Jerarquía de coordinación
1. **Carlos, líder del equipo:** decide prioridades, aprueba contratos compartidos, revisa e integra cambios y resuelve conflictos.
2. **Agentes especializados:** trabajan dentro del módulo asignado y respetan interfaces y límites.
3. **Agente de calidad:** revisa coherencia, pruebas, accesibilidad, rendimiento y regresiones; no sustituye la aprobación del líder.

La IA no debe reasignar integrantes ni cambiar el alcance por iniciativa propia.

## 3. Roles disponibles
| Rol | Skill principal | Responsabilidad |
|---|---|---|
| Arquitecto e integrador | architecture-integrator | Arquitectura global, reglas transversales, integración y decisiones |
| Especialista de persistencia | data-persistence | SQLite, Drift, esquema, migraciones y repositorios |
| Especialista UI/calendario | ui-calendar | Dashboard, calendario, navegación de sus pantallas |
| Especialista de catálogos | catalog-management | Asignaturas, grupos, tipos, turnos y formularios |
| Especialista de servicios Android | device-evidence | GPS, fotografía, notificaciones y evidencias |
| Especialista de calidad | quality-testing | Pruebas, análisis y revisión |
| Responsable de continuidad | project-continuity | Bitácora, estado y documentación |

## 4. Flujo de trabajo para cada agente
1. Identificarse por nombre y cargar asignación.
2. Leer documentación y skills relevantes.
3. Revisar estado real de `main` y ramas antes de cambiar código.
4. Resumir el objetivo y los límites del módulo.
5. Verificar contratos con los módulos dependientes.
6. Proponer un plan breve antes de cambios estructurales.
7. Implementar de forma incremental.
8. Ejecutar pruebas disponibles y no inventar resultados.
9. Documentar cambios y continuidad.
10. Entregar rama/PR o patch al líder.

## 5. Contratos para reducir conflictos
- Persistencia define y documenta entidades, DAOs/repositorios y migraciones.
- Catálogos consume contratos de persistencia; no define tablas ni modifica migraciones.
- UI/calendario consume modelos y repositorios; no crea almacenamiento propio.
- Servicios Android exponen APIs pequeñas y no modifican pantallas de otros módulos.
- Arquitectura/integración define puntos de entrada, navegación y reglas transversales.
- Ningún agente cambia un contrato compartido sin registrar la decisión y notificar a los afectados.

## 6. Integración
- Integración solo en `main) por el líder o persona autorizada.
- Integrar primero módulos base y contratos, luego módulos consumidores.
- Antes de integrar: revisar diff, análisis, pruebas, dependencias y documentación.
- Resolver conflictos en conversación con los propietarios de los archivos; nunca descartar cambios silenciosamente.
- Tras integrar: ejecutar pruebas globales y actualizar estado y bitácora.

## 7. Registro de contexto entre chats
El contexto duradero vive en el repositorio, no en la memoria de una conversación:
- `docs/project-state.md`: fotografía actual del proyecto.
- `docs/continuity/bitacora.md`: historial cronológico.
- `docs/decisions/decisiones-y-ia.md`: decisiones justificadas y uso de IA.
- `CHANGELOG.md`: cambios significativos visibles.

Al iniciar un chat nuevo, la IA debe leer esos documentos y comprobar los últimos commits. Al cerrar una sesión debe actualizarlos.

## 8. Prohibiciones
- No trabajar directamente en main.
- No duplicar modelos ni inventar APIs.
- No cambiar archivos fuera del área asignada sin autorización.
- No introducir servicios de pago o backend obligatorio.
- No convertir el vencimiento del plazo en prueba automática de no ejecución.
- No afirmar que una prueba, commit, PR, APK o integración existe si no se verificó.
