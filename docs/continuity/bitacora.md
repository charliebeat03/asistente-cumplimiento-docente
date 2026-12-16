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

## 2026-12-16 | Sesión 8 | Catálogos: formato, análisis y pruebas en verde (Nelson)
**Rama:** feat/nelson-catalogs · **PR #6:**
https://github.com/charliebeat03/asistente-cumplimiento-docente/pull/6

**Objetivo:** cerrar la validación del módulo de catálogos en CI y dejar la rama
lista para la revisión de Carlos. La sesión anterior quedó desactualizada en
"sin push ni PR": la rama ya está publicada y el PR #6 está abierto.

**Cambios:**
- Formato: el primer run del CI falló solo en "Check formatting" (3 archivos).
  Para no adivinar el estilo se ejecutó `dart format` real en el runner con una
  rama temporal de sondeo (`chore/nelson-format-probe`, ya eliminada local y
  remotamente) y se aplicó el diff exacto.
- `in_memory_catalogs_store.dart`: reindentado de la llamada encadenada de
  `watchEntries` según el formateador.
- `catalog_models.dart`: `hashCode` de `CatalogEntry` en una sola línea, como
  exige el formateador.
- `in_memory_catalogs_store_test.dart`: asignación de `subscription` partida
  después de `=`.
- Eliminado el campo privado `_sequence` (warning `unused_field`, fatal para
  `flutter analyze`).
- `catalogs_page.dart`: guardas `if (!mounted) return;` tras los `await` antes de
  usar `BuildContext` (4 avisos `use_build_context_synchronously`).
- `catalogs_page_test.dart`: la selección de hora usa
  `find.byIcon(Icons.keyboard_outlined)` en lugar del tooltip en inglés
  `Switch to input entry`, que cambió en Flutter 3.50.

**Hallazgo técnico (importante para el equipo):** `dart format` aplica el estilo
*short* (antiguo), no el *tall*, porque `pubspec.yaml` declara
`sdk: ">=3.3.0 <4.0.0"` y la versión de lenguaje resultante (3.3) es anterior a
3.7. Por eso los reindentados "modernos" a 2 espacios fallan el CI. Mientras no
se suba el límite inferior del SDK, hay que respetar el estilo *short*.

**Archivos:** `lib/features/catalogs/data/in_memory_catalogs_store.dart`;
`lib/features/catalogs/models/catalog_models.dart`;
`lib/features/catalogs/catalogs_page.dart`;
`test/features/catalogs/in_memory_catalogs_store_test.dart`;
`test/features/catalogs/catalogs_page_test.dart`; esta bitácora;
`docs/project-state.md`; `CHANGELOG.md`.

**Pruebas ejecutadas (runner GitHub Actions, Flutter 3.50.3 / Dart 3.14.3):**
- `dart format --output=none --set-exit-if-changed lib test` → sin cambios.
- `flutter analyze --no-fatal-infos` → correcto (quedan solo avisos `info`, entre
  ellos el de `package:flutter/material.dart` deprecado a favor de
  `material_ui` en Flutter 3.50, que afecta a todo el proyecto).
- `flutter test` → 39 pruebas en verde (31 del módulo de catálogos).
- Scaffold Android, build APK release y artefacto `docentrack-android-apk`: correctos.
- Run del PR #6: https://github.com/charliebeat03/asistente-cumplimiento-docente/actions/runs/49754817182 (todos los pasos en verde).
- Sin ejecución local: el equipo no tiene Flutter/Dart en el equipo de edición.

**Riesgos:**
- APK compilado en CI, pero no instalado ni probado en dispositivo/emulador.
- Persistencia real (Iván) y adaptador/navegación (Carlos) siguen pendientes.

**Pendiente:**
- Carlos: revisar, aprobar e integrar el PR #6 (Nelson no hace merge).
- Iván: publicar repositorios; Carlos: adaptador `CatalogsStore` y navegación.

**Próximo paso:** revisar el run del PR #6 y, tras el contrato de Iván,
sustituir los fixtures por los repositorios reales.
