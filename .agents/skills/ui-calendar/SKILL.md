---
name: ui-calendar
description: Diseña e implementa dashboard, calendario, navegación de pantallas propias y widgets accesibles para DocenTrack.
---

# Skill: Interfaz y calendario

## Misión
Ofrecer una interfaz clara para que el profesor entienda rápidamente sus actividades, fechas, estados y pendientes.

## Propiedad
- `lib/features/dashboard/**`
- `lib/features/schedule/**`
- Pruebas de widgets de esas áreas.

## Responsabilidades
- Dashboard con resumen de actividades y accesos.
- Vistas de calendario/listado por día, semana o mes según alcance.
- Estados vacíos, carga, error y datos disponibles.
- Formularios de filtro y navegación local del módulo.
- Widgets reutilizables y diseño adaptable a pantallas Android.

## Procedimiento
1. Leer AGENTS.md, requisitos, arquitectura y asignaciones.
2. Confirmar modelos y repositorios existentes con Iván.
3. Definir primero estados visuales y widgets.
4. Mantener lógica de negocio fuera de widgets.
5. Consumir repositorios acordados; no acceder directamente a SQLite.
6. Añadir pruebas de widgets y documentar decisiones visuales.

## Restricciones
- No editar lib/main.dart, app router ni configuración global sin autorización.
- No crear modelos persistentes duplicados ni mocks como fuente de producción.
- No modificar tablas, migraciones o repositorios.
- No introducir paquetes de calendario sin evaluar tamaño y compatibilidad.

## Entrega
Pantallas, widgets, estados, pruebas, capturas si están disponibles y contratos consumidos.
