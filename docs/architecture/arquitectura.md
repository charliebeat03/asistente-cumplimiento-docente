# Arquitectura y tecnologías

## Enfoque
Arquitectura modular por capas con estrategia **offline-first**. La interfaz no accede directamente a SQLite ni implementa reglas de negocio complejas.

## Tecnologías
| Tecnología | Uso | Estado |
|---|---|---|
| Flutter | Interfaz Android | Aprobado |
| Dart | Lenguaje | Aprobado |
| SQLite | Persistencia local relacional | Aprobado |
| Drift | Acceso tipado/reactivo a SQLite y migraciones | Propuesta seleccionada, versión pendiente |
| Notificaciones locales | Recordatorios sin servidor | Selección funcional |
| Geolocator | GPS | Paquete candidato, validar |
| Camera / Image Picker | Foto opcional | Paquete candidato, validar |
| GitHub Actions | Análisis, pruebas y APK | Propuesta |

Las versiones exactas se fijarán al iniciar el desarrollo y se registrarán en la configuración del proyecto.

## Capas
1. **Presentación:** pantallas, widgets, navegación y estado.
2. **Dominio:** reglas de plazos, estados, validaciones y cálculos.
3. **Datos:** modelos, repositorios y fuentes de datos.
4. **Persistencia:** SQLite y tablas Drift.
5. **Servicios del dispositivo:** notificaciones, ubicación, cámara y archivos.

## Módulos previstos
- dashboard: resumen y accesos.
- schedule: calendario.
- catalogs: asignaturas, grupos, tipos de actividad y turnos configurables.
- activities: alta, edición y administración de afectaciones.
- evidence: confirmación, GPS y fotografía.
- history: trazabilidad.
- statistics: indicadores.
- core/database: almacenamiento local.
- core/notifications: programación y recuperación.
- core/location: coordenadas.

## Estructura prevista
~~~text
lib/
  app/
  core/
    database/
    notifications/
    location/
    utilities/
  data/
    models/
    repositories/
    datasources/
  features/
    dashboard/
    schedule/
    activities/
    evidence/
    history/
    statistics/
  main.dart
assets/
test/
docs/
~~~

## Modo offline y persistencia
SQLite almacenará catálogos, afectaciones, evidencias y eventos de historial. El flujo esencial no dependerá de servicios remotos. Importación/exportación permitirá transferir planificaciones sin Internet.

## Cálculo temporal
La fecha límite es inicio planificado + tres horas. No se dependerá de un contador en memoria: al abrir o reanudar la app se recalculará desde las marcas temporales persistidas. Se probarán reinicios, cambios de hora y zona horaria.

## Notificaciones
Serán locales. Se reconstruirán o reprogramarán a partir de actividades almacenadas tras reinicios o inicialización. Se comprobarán restricciones de Android y permisos aplicables.

## Ubicación y fotografía
La ubicación se solicita al confirmar, no al crear la afectación. Se guardarán latitud, longitud, precisión y hora de captura cuando estén disponibles. La foto es opcional y se almacena localmente; SQLite guarda su ruta y metadatos. Se definirá el comportamiento ante permisos denegados o GPS no disponible.

## Privacidad
Solicitar permisos en contexto, explicar su finalidad, evitar transmisión remota de datos personales y guardar evidencias en almacenamiento privado cuando sea posible.

## Compatibilidad
Android 8.0 (API 26) es un objetivo mínimo preliminar, no una promesa de compatibilidad final. Se confirmará revisando las dependencias y probando dispositivos reales/emuladores.

## Calidad y CI
GitHub Actions podrá ejecutar:
- dart format --output=none --set-exit-if-changed .
- flutter analyze
- flutter test
- flutter build apk

La compilación automatizada no sustituye la instalación y prueba en Android real o virtual.
