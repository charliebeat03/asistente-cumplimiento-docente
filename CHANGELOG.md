# Registro de cambios

## 2026-12-12 | Iteración 1: documentación base
- Publicada documentación inicial de DocenTrack.
- Registradas decisiones Flutter/Dart, Android, offline-first, SQLite/Drift, notificaciones, GPS y foto opcional.
- Documentados requisitos, estados y regla de tres horas.
- Sin código de aplicación ni APK.

## 2026-12-12 | Iteración 2: sistema multiagente
- Añadido AGENTS.md, guía de coordinación, asignaciones y prompt general.
- Creadas siete skills especializadas.
- Definido flujo de ramas, PR, contratos, pruebas y continuidad.

## 2026-12-12 | Iteración 3: base de arquitectura e inicio paralelo
- Añadida configuración inicial Flutter/Dart y estructura de aplicación.
- Añadidos tema común, estados y política central de confirmación de tres horas.
- Añadidas pruebas unitarias iniciales para la regla temporal.
- Publicada propuesta de contratos de datos para revisión de Iván.
- Documentada estructura modular y guía de inicio independiente para los compañeros.
- PR #1 integrado en main.
- Añadido workflow GitHub Actions para formato, análisis y pruebas.
- Creadas ramas iniciales para Iván, Jorge y Nelson.

## 2026-12-13 | Iteración 4: navegación raíz
- Añadido contenedor de navegación Material 3 con cuatro destinos.
- Añadida composición desacoplada de pantallas mediante widgets inyectados.
- Añadidos placeholders para módulos aún no integrados.
- Añadidas pruebas de widgets para navegación.
- CI PR #2 completado correctamente: formato, análisis y pruebas.
- PR #2 integrado mediante squash en main.

## 2026-12-15 | Iteración 5: build Android en CI
- Ampliado el workflow para generar el scaffold Android temporalmente.
- Añadida compilación release APK.
- Añadida publicación del APK como artefacto de GitHub Actions por 14 días.
- Validación pendiente; no se declara APK generado hasta confirmar el job.


## [Unreleased] - 2026-12-17
### Added
- Persistencia local SQLite mediante Drift, con esquema inicial versionado.
- Repositorios para catálogos, turnos y actividades; historial y evidencias transaccionales.
- Pruebas de integridad referencial y reglas temporales de confirmación.


## 2026-12-17 | Cierre de validación del APK
- GitHub Actions #49940102600 terminó con conclusión `success`.
- Formato Dart, `flutter analyze`, `flutter test`, generación de plataforma Android, compilación release APK y subida del artefacto finalizaron correctamente.
- Artefacto `docentrack-android-apk` descargado: contiene `app-release.apk` de 48,421,762 bytes. El archivo fue reconocido como paquete Android y superó `unzip -t` sin errores.
- SHA-256 del APK: `e7cfcf68ff60492430b7bff74c718910be9ab336a4d14b99dd18eb8b71de3431`.
- No se ha realizado instalación ni prueba funcional en dispositivo/emulador.
- PR #7 continúa como borrador por revisión de contratos e integración de módulos consumidores, no por el build del APK.


## 2026-12-20 | Auditoría estática y correcciones (PR #11)
- `recordConfirmation` rechaza confirmaciones duplicadas o sobre actividades canceladas/definitivas.
- Editar una actividad conserva `plannedEnd`; fallos de notificaciones o de cancelación del recordatorio ya no convierten en fallido un guardado persistido.
- El diálogo de cancelación del calendario gestiona su controlador durante toda la animación; cancelar o declarar «no ejecutada» cancela el recordatorio local.
- `importJson` cuenta solo filas insertadas realmente y elimina fotos restauradas de filas ignoradas.
- 8 pruebas nuevas; CI #162 en verde: formato, análisis, 72 pruebas aprobadas, APK release y artefacto.
- PR #11 abierto sin integrar; pendiente revisión de los dueños de los módulos de interfaz y prueba en dispositivo Android.
