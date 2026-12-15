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
- PR #1 integrado en main.
- Añadido workflow GitHub Actions para formato, análisis y pruebas.
- Creadas ramas iniciales para Iván, Jorge y Nelson.

## 2026-12-13 | Iteración 4: navegación raíz
- Añadido contenedor de navegación Material 3 con cuatro destinos.
- Añadida composición desacoplada de pantallas mediante widgets inyectados.
- Añadidos placeholders para módulos aún no integrados.
- Añadidas pruebas de widgets para navegación.
- CI completado correctamente.
- PR #2 integrado mediante squash en main.

## 2026-12-15 | Iteración 5: build Android en CI
- Ampliado workflow para generar scaffold Android temporalmente, compilar APK release y publicar artefacto.
- CI completado correctamente, con APK publicado como docentrack-android-apk.
- PR #3 integrado mediante squash en main.
- Revisión posterior detectó que la integración eliminó archivos de navegación del PR #2. Se documentó y se preparó su restauración.

## 2026-12-15 | Iteración 6: política de declaración y restauración de navegación
- Ampliada la política de dominio para clasificar declaración explícita de ejecución o no ejecución.
- La falta de confirmación nunca cambia por sí sola el estado a No ejecutada.
- Restaurados los archivos de navegación y sus pruebas que habían desaparecido al integrar PR #3.
- Validación CI pendiente.
