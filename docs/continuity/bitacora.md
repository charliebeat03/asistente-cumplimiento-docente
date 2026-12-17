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
