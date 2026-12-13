# Organización del equipo

## Equipo
El proyecto tendrá cuatro integrantes. Los nombres se incorporarán cuando el equipo los confirme.

## Distribución inicial
| Integrante | Nivel | Responsabilidad | Entregables |
|---|---|---|---|
| Carlos Alejandro Arcia Miranda | Líder / avanzado | Arquitectura, reglas transversales, navegación raíz, servicios e integración | Contratos, integración, revisión y documentación global |
| Iván David | Avanzado | Persistencia SQLite/Drift, modelo de datos, migraciones y repositorios | Esquema, repositorios, contratos y pruebas de datos |
| Jorge Alejandro | Intermedio | Interfaz, dashboard y calendario | Pantallas, widgets, navegación del módulo y pruebas UI |
| Nelson Guillermo | Inicial / guiado | Catálogos y formularios | Pantallas de asignaturas, grupos, tipos de actividad y turnos, consumiendo repositorios existentes |

Es una distribución inicial. Todos deben comprender el flujo completo, el modelo de datos y la arquitectura para la defensa individual.

## Colaboración
- Ramas por funcionalidad.
- Commits pequeños y descriptivos.
- Revisiones antes de integrar en main.
- Registrar decisiones y cambios de requisitos.
- Mantener documentación sincronizada con la implementación.
- No declarar una función terminada sin pruebas.

## Evidencias
Historial de commits, pull requests, revisiones, tareas, decisiones, resultados de pruebas y registro de uso de IA con validación humana.

## Preparación para la defensa
Cada integrante debe explicar problema, requisitos, flujo de confirmación, regla de tres horas, diferencia entre confirmación tardía y no ejecución, arquitectura, SQLite/Drift, modo offline, permisos Android, pruebas y limitaciones.

## Uso responsable de IA
La IA apoya análisis, propuestas, borradores de código, documentación y pruebas. El equipo revisa, comprende, ejecuta y valida sus resultados. Nadie debe presentar un componente que no pueda explicar.


## Sistema de agentes especializados
La colaboración con IA se rige por `AGENTS.md` y la [guía principal](guia-agentes.md). Las [asignaciones oficiales](asignaciones.md) delimitan la propiedad de carpetas y responsabilidades: Iván David (persistencia avanzada), Jorge Alejandro (UI/calendario intermedio), Nelson Guillermo (catálogos guiados) y Carlos (liderazgo e integración). El [prompt general](PROMPT_GENERAL.md) permite que cada integrante se identifique por nombre y cargue automáticamente su rol y skills.
