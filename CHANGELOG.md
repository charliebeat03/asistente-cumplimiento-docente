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

## 2026-12-16 | Iteración 6: catálogos (Nelson)
- Añadido el módulo `lib/features/catalogs` con asignaturas, grupos, tipos de actividad y turnos.
- Añadidos modelos de presentación, validadores, formularios y estados vacío/error.
- Añadido puerto `CatalogsStore` y fuente temporal de fixtures; persistencia real pendiente de Iván.
- Añadidas pruebas unitarias y de widgets del módulo.
- Interfaz cerrada: estado de carga, error con reintento, confirmación al desactivar y menús accesibles.
- Ampliada la cobertura a 31 casos: creación de grupo/tipo, edición, desactivación/reactivación, turnos y emisiones de los flujos.
- Sin ejecución local de formato, análisis ni pruebas (entorno sin Flutter); validado en CI.
- Rama `feat/nelson-catalogs` publicada y PR #6 abierto para revisión de Carlos.

## 2026-12-16 | Iteración 7: catálogos validados por CI (Nelson)
- PR #6 abierto: https://github.com/charliebeat03/asistente-cumplimiento-docente/pull/6
- Corregido el formato: `dart format` aplica el estilo *short* porque `pubspec.yaml` declara `sdk: ">=3.3.0 <4.0.0"` (versión de lenguaje 3.3, anterior a 3.7).
- Eliminado el campo privado `_sequence` de `InMemoryCatalogsStore`; su warning `unused_field` hacía fallar `flutter analyze`.
- Añadidas guardas `mounted` antes de usar `BuildContext` después de `await` en `CatalogsPage`.
- La prueba de creación de turno ya no depende del tooltip en inglés del selector de hora: usa el icono `Icons.keyboard_outlined`.
- Verificado en el runner con Flutter 3.50.3: `dart format` sin cambios pendientes, `flutter analyze` correcto, 39 pruebas del repositorio en verde (31 del módulo de catálogos) y APK release compilado y publicado como artefacto.
