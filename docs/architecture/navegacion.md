# Navegación de DocenTrack

## Estado
La navegación raíz está implementada en lib/app. Las páginas de cada módulo son placeholders temporales hasta integrar los PR de Jorge, Nelson y los módulos de Carlos.

## Destinos actuales
- Inicio: futuro dashboard de resumen.
- Calendario: feature de Jorge.
- Catálogos: feature de Nelson.
- Historial: módulo coordinado inicialmente por Carlos.

## Contrato de integración
AppShell recibe una lista ordenada de widgets mediante pages. El orden debe coincidir con AppDestination.values:
1. home
2. schedule
3. catalogs
4. history

Cada feature debe entregar su widget raíz sin crear una segunda MaterialApp ni otra navegación inferior. La composición final se realiza desde DocenTrackApp en lib/app/app.dart.

## Comportamiento
- NavigationBar Material 3 para navegación principal.
- IndexedStack conserva el estado de las páginas al cambiar de sección.
- El destino inicial es Inicio; puede configurarse para pruebas.
- Las páginas se inyectan para evitar que app importe implementaciones internas de features.
- Los placeholders indican explícitamente que el módulo todavía no está integrado.

## Responsabilidad
Carlos mantiene AppDestination, AppShell y la composición de DocenTrackApp. Los responsables de cada feature implementan únicamente su pantalla raíz y coordinan con Carlos el punto de integración.
