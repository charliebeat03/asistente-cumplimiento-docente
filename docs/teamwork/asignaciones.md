# Asignaciones oficiales del equipo

## Criterio
Las responsabilidades se distribuyen según la dificultad indicada por el líder y se delimitan por carpetas para reducir conflictos. Los nombres y asignaciones siguientes son la fuente oficial para el prompt general.

## Matriz

| Integrante | Nivel asignado | Rol | Área de propiedad |
|---|---|---|---|
| **Carlos Alejandro Arcia Miranda (Carlos)** | Líder / avanzado | Arquitecto e integrador | `lib/app/**`, `lib/main.dart`, reglas transversales y coordinación de integración. Puede asumir módulos adicionales. |
| **Iván David** | Avanzado | Especialista de persistencia | `lib/core/database/**`, `lib/data/**`, esquema SQLite/Drift, migraciones, repositorios y contratos de datos. |
| **Jorge Alejandro** | Intermedio | Especialista UI y calendario | `lib/features/dashboard/**`, `lib/features/schedule/**`, widgets y pruebas de sus pantallas. |
| **Nelson Guillermo** | Inicial / guiado | Especialista de catálogos | `lib/features/catalogs/**`: pantallas y formularios de asignaturas, grupos, tipos de actividad y turnos, consumiendo contratos ya definidos. |

## Responsabilidades compartidas
- Todo integrante documenta su trabajo y puede proponer mejoras.
- Todo integrante añade pruebas de su módulo.
- Todos deben conocer la arquitectura y poder explicar el flujo completo.
- El líder revisa cambios transversales e integra a main.
- Los módulos de GPS, cámara, notificaciones, historial y estadísticas quedan bajo coordinación del líder inicialmente; podrán delegarse después con contratos definidos.

## Dependencias entre módulos
1. Iván publica contratos de entidades y repositorios.
2. Nelson consume esos contratos para los catálogos, sin crear tablas ni cambiar el esquema.
3. Jorge consume modelos/repositorios acordados para calendario y dashboard, sin crear persistencia paralela.
4. Carlos integra navegación, reglas de plazo y servicios transversales.

## Entregables esperados por integrante

### Carlos
- Mantener arquitectura, reglas de negocio críticas y puntos de integración.
- Revisar contratos y PR.
- Coordinar notificaciones, ubicación/evidencias y módulos aún no delegados.
- Mantener estado global, bitácora y preparación técnica de defensa.

### Iván David
- Definir e implementar esquema SQLite/Drift.
- Diseñar claves, índices, relaciones y migraciones.
- Implementar repositorios y operaciones transaccionales.
- Documentar contratos de datos y pruebas de persistencia.
- No asumir que debe diseñar la interfaz de catálogos o calendario.

### Jorge Alejandro
- Implementar dashboard y calendario dentro de sus carpetas.
- Crear widgets reutilizables y estados vacíos/carga/error.
- Consumir contratos existentes, sin modificar base de datos.
- Documentar decisiones visuales, navegación de sus pantallas y pruebas de widgets.

### Nelson Guillermo
- Implementar pantallas y formularios de catálogos dentro de `features/catalogs`.
- Trabajar con ejemplos y pasos guiados, sin tocar SQLite/Drift.
- Consumir los repositorios que Iván exponga.
- Validar campos, mostrar errores y estados vacíos.
- Añadir pruebas sencillas de validación y widgets.

## Política de reasignación
Solo Carlos puede cambiar esta matriz. Si una tarea excede el alcance de un integrante, la IA debe dividirla en subtareas, explicar el bloqueo y pedir coordinación, no cambiar automáticamente al responsable.
