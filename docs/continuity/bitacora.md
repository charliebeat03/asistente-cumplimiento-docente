# Bitácora de desarrollo y continuidad

Registro cronológico de sesiones. No reemplazar entradas anteriores.

## 2026-12-12 | Sesión 1 | Línea base documental
- Verificado repositorio vacío y rama main.
- Publicados README, requisitos, arquitectura, modelo de datos, organización, plan y decisiones.
- Registrada regla de tres horas y distinción entre falta de confirmación y no ejecución.
- Pendiente: iniciar código Flutter y probar en Android.

## 2026-12-12 | Sesión 2 | Sistema multiagente
- Añadido AGENTS.md, siete skills, guía, asignaciones, prompt y continuidad.
- Verificado el árbol de main tras los commits.
- Sin código Flutter en esta etapa.

## 2026-12-12 | Sesión 3 | Base de Carlos y habilitación de módulos
- Configuración inicial Flutter/Dart, tema, raíz de aplicación y estructura.
- Estados y política de tres horas con pruebas unitarias escritas.
- Contratos iniciales de persistencia y guía de trabajo para el equipo.
- PR #1 integrado en main. Commit 07d1ad35eb5d9848f5b0218853f4214d9be428ba.
- Workflow CI para formato, análisis y pruebas. Ramas iniciales de los tres compañeros.

## 2026-12-13 | Sesión 4 | Navegación e integración raíz (Carlos)
- Rama: feat/carlos-app-shell.
- Añadidos AppDestination, AppShell con NavigationBar Material 3 e IndexedStack, ModulePlaceholder y composición de cuatro destinos.
- Añadidas pruebas de widgets y docs/architecture/navegacion.md.
- Primera ejecución falló en formato; se corrigió app.dart.
- CI posterior 49069639486 completó correctamente formato, análisis y pruebas.
- PR #2 integrado mediante squash en main: 6672c087995ef9035ee828dd9860196ece6658fe.
- No se afirma APK ni prueba en dispositivo.

## 2026-12-15 | Sesión 5 | Habilitación de build Android en CI (Carlos)
**Rama:** feat/carlos-android-ci-build.

**Objetivo:** conseguir un APK verificable sin depender de Flutter instalado en el equipo local del usuario.

**Cambios preparados:**
- Workflow genera la plataforma Android temporalmente en el runner de GitHub Actions.
- Compila APK release.
- Publica app-release.apk como artefacto docentrack-android-apk durante 14 días.
- La carpeta android/ no queda incorporada al repositorio con este método.

**Validación:** pendiente de CI. No afirmar APK hasta que el job complete y el artefacto esté disponible.

**Próximo paso:** comprobar CI, revisar errores de Gradle/SDK si aparecen y definir incorporación persistente de la plataforma Android.

## 2026-12-16 | Sesión 6 | Catálogos: base de UI y validaciones (Nelson)
**Rama:** feat/nelson-catalogs.

**Objetivo:** iniciar el módulo de catálogos (asignaturas, grupos, tipos de actividad y turnos) sin duplicar persistencia ni tocar archivos de otros.

**Contratos:** Iván aún no publicó repositorios. Se definió el puerto `CatalogsStore` y una fuente temporal `InMemoryCatalogsStore` (fixtures permitidos por `inicio-modulos.md`). La propuesta de contrato quedó en `docs/features/catalogs.md`.

**Cambios:**
- Modelos de presentación `CatalogKind`, `CatalogEntry` y `TeachingShiftEntry`.
- Validadores puros en `catalog_validators.dart` (nombre, código, descripción, horario y días).
- Puerto `CatalogsStore` + fixtures en memoria, marcados como temporales.
- `CatalogsPage` con cuatro pestañas, listar/crear/editar/desactivar y estados vacío/error.
- Formularios reutilizables de catálogo y de turno (horas configurables + días).
- Pruebas unitarias y de widgets escritas.

**Archivos:** `lib/features/catalogs/{catalogs_page.dart,models/catalog_models.dart,validation/catalog_validators.dart,data/catalogs_store.dart,data/in_memory_catalogs_store.dart,widgets/catalog_entry_form.dart,widgets/teaching_shift_form.dart,widgets/catalog_states.dart}`; `test/features/catalogs/*`; `docs/features/catalogs.md`.

**Pruebas:** escritas, **NO ejecutadas**. El entorno no tiene Flutter/Dart; `dart format`, `flutter analyze` y `flutter test` quedan para CI.

**Problemas/riesgos:**
- Sin Flutter local no se validó formato, análisis ni pruebas.
- La fuente de datos es temporal; no es solución final.
- Discrepancia detectada: `9c42257` (PR #3) eliminó el AppShell y `app.dart` quedó en la pantalla de fundación; `9a9cd2f` no reconectó dashboard/calendario. Corresponde a Carlos.

**Pendiente:**
- Iván: aprobar/publicar contratos y repositorios.
- Carlos: adaptador `CatalogsStore` sobre repositorios y composición en la navegación.
- Ejecutar CI y corregir formato si hiciera falta.

**Próximo paso:** revisar CI del PR y, tras el contrato de Iván, sustituir los fixtures por los repositorios reales.

## 2026-12-16 | Sesión 7 | Catálogos: cierre de interfaz y cobertura (Nelson)
**Rama:** feat/nelson-catalogs (commits locales; sin push ni PR).

**Objetivo:** completar lo que faltaba del módulo antes de entregarlo: estados de
carga/error reales, confirmación al desactivar, accesibilidad del menú y pruebas
de los flujos que no estaban cubiertos.

**Cambios:**
- `CatalogsPage`: `CatalogLoadingState` se usa mientras el flujo no emite datos.
- `CatalogErrorState` ahora ofrece «Reintentar» y reabre el flujo (antes el
  parámetro `onRetry` existía pero no se usaba).
- Desactivar entradas y turnos pide confirmación; reactivar no.
- Menús de acciones con etiqueta de accesibilidad («Acciones de …»).
- Pruebas de widgets añadidas: grupo, tipo de actividad, edición de asignatura,
  desactivación/reactivación con confirmación, turno vacío, validación de horas
  y días, creación de turno con horas y días, edición y desactivación de turno.
- Pruebas del store añadidas: desactivar turno y emisiones de `watchEntries` /
  `watchShifts`.

**Archivos:** `lib/features/catalogs/catalogs_page.dart`; `test/features/catalogs/catalogs_page_test.dart`; `test/features/catalogs/in_memory_catalogs_store_test.dart`; `docs/features/catalogs.md`; esta bitácora; `docs/project-state.md`; `CHANGELOG.md`.

**Pruebas:** 31 casos escritos (14 validadores, 6 store, 11 widgets). **NO
ejecutados**: el entorno no tiene Flutter/Dart y no se descargó nada por
indicación del usuario. No se afirma que compilen ni que pasen.

**Riesgos:**
- El formato (`dart format`) puede requerir ajustes: no se pudo ejecutar.
- La prueba de creación de turno usa el selector de hora en modo texto con
  formato de 24 h; si cambia el idioma/entorno, puede necesitar ajuste.
- Persistencia real y navegación siguen pendientes de otros módulos.

**Pendiente:**
- Push de la rama y PR (los commits locales ya están creados).
- Ejecutar `flutter pub get`, `dart format lib test`, `flutter analyze` y
  `flutter test` (CI o compañero con Flutter).
- Iván: publicar repositorios; Carlos: adaptador y navegación.
