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


## 2026-12-17 | Sesión 6 | Persistencia inicial (Iván David)
**Rama:** `feat/ivan-persistence`  
**PR:** https://github.com/charliebeat03/asistente-cumplimiento-docente/pull/7 (borrador)

- Sincronizada la rama con `main` mediante fast-forward; no había commits propios por encima del ancestro común.
- Añadidas dependencias Drift, path, path_provider y uuid.
- Implementada conexión SQLite en isolate de fondo, esquema v1 y migración inicial.
- Añadidas tablas para catálogos, turnos, actividades, evidencias e historial, con claves foráneas e índices.
- Añadidos modelos de dominio y repositorios locales separados.
- La confirmación calcula su clasificación con `ConfirmationPolicy` y guarda evidencia, estado y evento de historial en una transacción.
- Añadido proceso explícito para pasar a `awaitingOnTimeConfirmation` tras vencer tres horas sin evidencia; no marca `notExecuted`.
- Añadidas pruebas de esquema, integridad, catálogos, límite temporal, tardanza, vencimiento y rollback.
- Actualizados modelo de datos, contratos y guía de implementación.
- CI del PR #7 estaba en cola al cerrar esta sesión; no se declara formato, análisis ni pruebas como aprobados.
- Pendiente: revisión de Carlos, integración de PR #6 de Nelson y adaptador de composición; conexión de dashboard/calendario y pruebas Android reales.


### Verificación posterior de CI
- El callback de configuración SQLite se ejecuta en `NativeDatabase.setup`; el ejecutor Drift se abre explícitamente con `QueryExecutorUser`.
- En la ejecución CI #49940102600 (commit de código `2e420c6`): formato, análisis estático y pruebas automatizadas pasaron; generación de plataforma Android también pasó.
- El ensamblado del APK release estaba en curso al actualizar esta bitácora.


## 2026-12-17 | Cierre de validación del APK
- GitHub Actions #49940102600 terminó con conclusión `success`.
- Formato Dart, `flutter analyze`, `flutter test`, generación de plataforma Android, compilación release APK y subida del artefacto finalizaron correctamente.
- Artefacto `docentrack-android-apk` descargado: contiene `app-release.apk` de 48,421,762 bytes. El archivo fue reconocido como paquete Android y superó `unzip -t` sin errores.
- SHA-256 del APK: `e7cfcf68ff60492430b7bff74c718910be9ab336a4d14b99dd18eb8b71de3431`.
- No se ha realizado instalación ni prueba funcional en dispositivo/emulador.
- En ese momento, PR #7 continuaba como borrador por revisión e integración. Posteriormente se marcó listo y se integró en `main` mediante squash.


## 2026-12-17 | Sesión 7 | Revisión e integración de persistencia (Carlos)
**PR:** https://github.com/charliebeat03/asistente-cumplimiento-docente/pull/7  
**Rama:** `feat/ivan-persistence`

- Revisados los 17 archivos del cambio: esquema SQLite v1, apertura en isolate, modelos, repositorios, contratos, pruebas y documentación.
- Comparación con `main`: la rama no estaba detrás y no se detectaron conflictos de historial.
- CI #49940102600 completó correctamente formato, `flutter analyze`, `flutter test`, generación Android, APK release y publicación del artefacto sobre el commit de código `2e420c6`.
- Una ejecución posterior sobre el HEAD final falló únicamente al descargar dependencias Kotlin desde Maven Central por HTTP 429. Formato, análisis y pruebas sí pasaron; se reintentó el job fallido.
- PR #7 se marcó listo para revisión y se integró mediante squash.
- Commit de integración en `main`: `f4390e312f0989bf661e7e8646c4c119fceb4b1b`.
- No se afirma instalación ni prueba funcional en dispositivo/emulador.
- Pendiente: componer `AppDatabase` y repositorios en la raíz, adaptar `CatalogsStore` de Nelson, conectar Dashboard/Calendario, ejecutar el vencimiento al iniciar/reanudar y persistir la declaración explícita del resultado.
- CI posterior al merge en `main` quedó en curso al registrar esta entrada.


## 2026-12-17 | Sesión 8 | Revisión de Nelson y estado de integraciones
- Confirmado PR #6 de Nelson: `feat/nelson-catalogs`, 15 archivos, 2.257 adiciones y 1 eliminación.
- Revisados pantalla de catálogos, contratos de datos, modelos, validadores, formularios de entradas y turnos, estados de UI y pruebas.
- CI #49755516577 terminó `success`; no se detectaron incompatibilidades de contrato con los repositorios de Iván.
- PR #6 se marcó listo para revisión. GitHub reportó `mergeable=false`; la rama tiene 9 commits por delante y 4 por detrás de `main`. No se fusionó para evitar perder cambios recientes.
- PR #4 también se marcó listo para revisión; GitHub reportó `mergeable=false`, con 2 commits por delante y 5 por detrás de `main`.
- Se actualizó `docs/project-state.md` con el estado real y el orden seguro de próximos pasos.
- Pendiente: sincronizar/resolver PR #4 y PR #6 sobre `main`, ejecutar CI de los heads actualizados y solo entonces integrar. Después, implementar adaptador `CatalogsStore`, composición de dependencias, conexión de pantallas y pruebas en Android.


## 2026-12-17 | Sesión 9 | Integración final y APK (Carlos)
**PR:** https://github.com/charliebeat03/asistente-cumplimiento-docente/pull/8  
**Rama:** `integration/docentrack-complete`

- Se creó una rama nueva desde el HEAD actualizado de `main` para evitar las divergencias de PR #4 y PR #6.
- Se integraron en esa rama los cambios de navegación y política de declaración explícita de PR #4, y los 15 archivos del módulo de catálogos de Nelson (PR #6).
- Se implementó `SqliteCatalogsStore`, adaptador entre el puerto de Nelson y los cuatro repositorios SQLite/Drift de Iván.
- Se compuso una única instancia de `AppDatabase`, repositorios y `CatalogsStore` en la raíz de la aplicación.
- Dashboard y Calendario dejaron de depender de fixtures y leen el repositorio de actividades.
- Al iniciar y reanudar la app se ejecuta `refreshExpiredUnconfirmed`.
- Se añadió `recordReportedOutcome`: la declaración explícita del profesor se persiste transaccionalmente junto al evento de historial. Se mantiene la regla de que el vencimiento automático nunca equivale a `notExecuted`.
- Se añadieron pruebas para el adaptador SQLite, la declaración tardía/no ejecutada y los nuevos widgets. Tras corregir formato, expectativas de timestamp y scroll en tests, CI pasó.
- CI #49972653710 terminó `success`: formato Dart, `flutter analyze`, pruebas automatizadas, generación de plataforma Android, APK release y subida del artefacto.
- PR #8 integrado mediante squash en `main`: `e739f929ed4ec22e1f0b82ed4393b5a95e64db76`.
- Artefacto `docentrack-android-apk`, ID `17078807967`, disponible hasta 2026-12-31. ZIP de 26,894,825 bytes; SHA-256 `69d8eda8bb6e3119e37145ea90a7c183e422f811b627568bf5eab599fccd4b0e`.
- Los PR #4 y #6 quedaron supersedidos por PR #8 y se cerraron sin una segunda fusión.
- Pendiente real: instalar el APK y probar en Android; completar formulario de creación/edición de actividades, pantalla de historial y captura GPS/foto de evidencia. No afirmar que estas partes están terminadas.

- Descargado el artefacto y extraído `app-release.apk` como `DocenTrack.apk`: 56,959,870 bytes. Verificación `unzip -t`: sin errores. SHA-256 APK: `ad902eed7296bd7074895fa9bf9bffaadf82ab5b5c9dfa5029f3189e849b3bba`.


## 2026-12-17 | Sesión 10 | APK verificado y siguiente iteración de UI
- El PR #8 ya está integrado en `main`; los PR #4 y #6 quedaron cerrados sin fusión directa porque su funcionalidad fue absorbida por la integración final.
- El CI #49972653710 terminó `success` y publicó `docentrack-android-apk` (artefacto 17078807967).
- APK descargado y extraído: 56,959,870 bytes; `unzip -t` sin errores; SHA-256 `ad902eed7296bd7074895fa9bf9bffaadf82ab5b5c9dfa5029f3189e849b3bba`.
- CI de `main` #49973422321 también terminó `success`.
- Se confirmó que el formulario de actividad, la pantalla de historial y la captura de evidencia aún faltan; no se presentan como terminados.
- Próxima iteración: crear formulario conectado a `CatalogsStore` y `TeachingActivityRepository`, reemplazar placeholder de Historial y validar mediante CI antes de integrar.


## 2026-12-17 | Sesión 11 | Formulario, historial y evidencias
- Verificado que el workflow #50078073869 de PR #9 terminó `success`: formato, análisis, pruebas Flutter, generación de Android, compilación release y subida de artefacto.
- PR #9 integrado en `main` mediante squash: `3665c33cf1a056783c7c494c8a3102cdd2493a3d`.
- Descargado el artefacto #17126539273. APK: 57,845,382 bytes; `unzip -t` correcto; SHA-256 `076b283eaf34eac6770e9536b26a76cc38dfa5fa2405f72a21ef469df836e783`.
- Rama `feat/activity-edit-evidence` y PR #10 creados para edición de actividades y captura de evidencia.
- La edición reutiliza el formulario de alta y llama al método `update` del repositorio, conservando estado y fecha de creación.
- La confirmación de ejecución ahora solicita ubicación GPS y registra coordenadas, precisión y hora de captura. La fotografía se puede tomar con cámara o elegir de galería y se copia al almacenamiento privado de la app; solo la ruta se guarda en SQLite.
- La declaración explícita de no ejecución continúa usando `recordReportedOutcome`, sin GPS y sin cambios a la regla de tres horas.
- Se actualizaron README y documentos de continuidad para reflejar lo integrado y lo que aún falta.
- Pendiente: CI/revisión de PR #10, pruebas de permisos y captura en dispositivo real, revisar notificaciones locales y validar persistencia al reiniciar la app.


## 2026-12-17 | Sesión 12 | Evidencia, identidad y APK release integrado
- Se corrigió `tool/configure_android_branding.py`: la configuración Gradle inserta correctamente `coreLibraryDesugaring` y establece `minSdk = 26`.
- CI #50091681309 del PR #10 terminó `success` en todos los pasos, incluida la compilación y subida del APK release.
- APK descargado del artefacto #17135270648 y extraído localmente: 60,586,228 bytes. `file` lo reconoce como paquete Android; `unzip -t` finalizó sin errores.
- SHA-256 del APK: `64ce2f557d3c537e1b15c15319579558fe13f3a2c2e7fea2a5caf535c6c06fd5`.
- PR #10 integrado mediante squash en `main`: `9ddc828f9e8902666694bba06a22ed6b0834a928`.
- Se actualizaron README, estado del proyecto y esta bitácora con funcionalidades, build, hash y validaciones.
- CI de `main` #50094078214 estaba en cola al cerrar esta actualización.
- Pendiente de validación humana: instalar APK en Android 8.0+ y probar alta/edición, GPS, cámara, recordatorios, reinicio, historial, estadísticas y backup/restore. No se afirma que estas pruebas físicas se hayan realizado.


## 17-12-2026 | Corrección de tarjetas de Estadísticas
- Incidencia reportada mediante captura: las etiquetas inferiores de las tarjetas de estadísticas se dibujaban cortadas por el límite de cada bloque.
- Causa localizada: cuadrícula con proporción fija y `Column` con `Spacer`, que dejaban espacio insuficiente para etiquetas y tamaños de texto del dispositivo.
- Solución aplicada en `main`: altura explícita de 142 dp, distribución vertical natural, etiquetas multilínea y eliminación del `Spacer`.
- Commit: `12315236aa8bf118b85c8470760b3351f82f2da7`.
- Próximo paso: validar análisis, pruebas y compilación release en GitHub Actions; entregar el APK de esta compilación y solicitar prueba en el teléfono.


## 2026-12-20 | Sesión 13 | Auditoría estática y correcciones (Iván)
**PR:** https://github.com/charliebeat03/asistente-cumplimiento-docente/pull/11  
**Rama:** `fix/ivan-auditoria-pr7` (base `main` @ `2d35bc9`)

- Objetivo: auditar `main` (incluye lo integrado en PR #7) y corregir defectos con pruebas asociadas.
- Cambios en propiedad de Iván (`lib/data/**`): `recordConfirmation` rechaza con `StateError` confirmar una actividad que ya tiene evidencia o que está cancelada o en estado definitivo (`completedOnTime`, `completedLate`, `notExecuted`).
- Cambios en módulos de coordinación de Carlos y del calendario de Jorge (requieren revisión/aprobación de sus dueños antes de integrar):
  - `activity_form_page.dart`: al editar se conserva `plannedEnd`; un fallo de notificaciones ya no presenta como fallido un guardado ya persistido; los errores se capturan como `Object` (incluye `StateError`).
  - `activity_evidence_page.dart`: la foto copiada se elimina si la confirmación falla; un fallo al cancelar el recordatorio no oculta el éxito.
  - `schedule_page.dart`: el diálogo de motivo de cancelación es un `StatefulWidget` dueño de su `TextEditingController`; cancelar o declarar «no ejecutada» también cancela recordatorios locales.
  - `data_transfer_service.dart`: `importJson` cuenta solo filas realmente insertadas (`runUpdate` → `changes()`; `runInsert` devolvía `last_insert_rowid`) y borra la foto restaurada si la fila se ignora.
- Pruebas nuevas (8): confirmación duplicada, de cancelada y de declarada no ejecutada rechazadas; límite exacto de 3 h no vence; actividad ya confirmada no vence; edición conserva `plannedEnd`; cancelación desde calendario con motivo auditado; importación duplicada devuelve 0.
- CI #161 falló en `Run tests` (70 aprobadas, 2 fallidas, ambas pruebas nuevas: `importJson` usaba `runInsert` y una prueba de widget tocaba un botón fuera de pantalla). Correcciones en commits `df268f9` y `0952496`.
- CI #162 terminó `success` sobre `0952496`: formato (48 archivos, 0 cambios), `flutter analyze --no-fatal-infos` (66 avisos informativos, sin errores), `flutter test` (72 pruebas aprobadas, 0 fallidas), generación Android, APK release y artefacto.
- Limitación: no se ejecutó Flutter localmente (sin SDK en el entorno); la validación es la de GitHub Actions. No se instaló ni probó el APK en dispositivo/emulador.
- PR #11 abierto contra `main`, `mergeable=true`, sin integrar. Pendiente: revisión de Carlos y Jorge para los archivos fuera de la propiedad de Iván; después, integrar y validar en Android real.
