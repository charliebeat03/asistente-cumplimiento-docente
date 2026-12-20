# Estado actual del proyecto DocenTrack

> Documento de continuidad. Distinguir trabajo realizado de trabajo planificado.

## Última actualización
2026-12-20

## Identidad y decisiones
- Aplicación: DocenTrack.
- Repositorio: https://github.com/charliebeat03/asistente-cumplimiento-docente
- Rama principal: main.
- Flutter + Dart, Android, offline-first.
- SQLite local mediante Drift; primera capa de persistencia integrada en main (esquema v1, modelos y repositorios).
- Notificaciones locales; GPS al confirmar; foto opcional.
- Turnos configurables y sin backend obligatorio.
- El vencimiento sin confirmación produce awaitingOnTimeConfirmation / «Sin confirmar en plazo», nunca «No ejecutada».

## Hecho e integrado en main
- Documentación funcional, técnica y académica.
- Sistema multiagente, siete skills, prompt general y asignaciones.
- Base Flutter inicial: pubspec, análisis estático, .gitignore, main y tema.
- Estados y política central del plazo de tres horas, con pruebas unitarias.
- Persistencia SQLite/Drift integrada mediante PR #7: esquema v1, modelos, repositorios, transacciones, evidencias e historial.
- Workflow GitHub Actions para formato, análisis y pruebas.
- PR #1 integrado mediante squash.
- PR #2 integró inicialmente navegación Material 3 y pruebas, pero PR #3 eliminó accidentalmente esos archivos al integrarse.
- PR #3 integró el workflow de compilación APK; el APK se generó en CI, pero la navegación quedó ausente en `main`.
- PR #4 (restauración de navegación y política de declaración explícita) quedó integrado mediante PR #8.
- PR #5 (Jorge), PR #7 (Iván) y PR #8 (integración final) integrados mediante squash.

## Build Android
- GitHub Actions genera temporalmente la plataforma Android, compila el APK release y publica el artefacto `docentrack-android-apk`.
- La carpeta `android/` no se incorpora todavía al repositorio mediante el workflow actual.

## Validación conocida
- PR #2: GitHub Actions completó correctamente formato, análisis y flutter test.
- El PR #7 completó formato, análisis, pruebas y compilación APK en CI (run #49940102600). La integración final PR #8 completó formato, análisis, todas las pruebas, generación Android, APK release y subida del artefacto (run #49972653710).
- El APK se verificó como paquete Android y ZIP íntegro, pero no se ha instalado ni probado en dispositivo/emulador.
- No se ha ejecutado Flutter localmente en el entorno de edición.
- La compatibilidad mínima Android API 26 continúa siendo objetivo preliminar, pendiente de confirmar con el scaffold y pruebas reales.

## Entregas del equipo
- Iván: capa base SQLite/Drift integrada (PR #7).
- Jorge: dashboard y calendario integrados (PR #5); ahora consumen el repositorio SQLite a través de la composición de la app.
- Nelson: módulo de catálogos integrado (PR #8); `CatalogsStore` está adaptado a SQLite mediante `SqliteCatalogsStore`.
- Cada integrante trabaja en su rama y entrega mediante PR; no editar `main` directamente.

## Próximos pasos de Carlos
1. Instalar el APK en un Android real/emulador y comprobar apertura, persistencia tras reinicio y navegación.
2. Completar la creación/edición de actividades desde la interfaz; el repositorio ya permite crear y actualizar, pero falta el formulario de actividad.
3. Sustituir el destino Historial placeholder por una pantalla conectada a `watchHistory`.
4. Completar captura de evidencia de confirmación (GPS, precisión y foto opcional) y probar permisos/ausencia de ubicación.
5. Confirmar compatibilidad mínima Android y documentar resultados de prueba.

## Riesgos y decisiones pendientes
- Confirmar versiones Flutter/Dart y dependencias.
- Confirmar versión mínima Android mediante pruebas.
- Diseñar y probar futuras migraciones SQLite; el esquema actual es v1.
- La creación/edición de actividades desde la UI y la pantalla de historial siguen pendientes.
- La captura de GPS/foto aún no está conectada a la pantalla de declaración de resultado.
- Definir UX cuando GPS no esté disponible o se deniegue permiso.
- Definir transferencia offline entre profesores.


## Integración de Iván — PR #7
- PR #7 integrado mediante squash en `main` el 2026-12-17.
- Commit de integración: `f4390e312f0989bf661e7e8646c4c119fceb4b1b`.
- Incluye SQLite/Drift, esquema v1, modelos de dominio, repositorios de catálogos y actividades, transacciones, evidencias, historial y pruebas.
- La capa SQLite/Drift quedó conectada a la composición de la aplicación mediante PR #8; Dashboard, Calendario y Catálogos consumen repositorios locales.
- El PR se marcó listo para revisión antes de integrarlo.


## 2026-12-17 | Cierre de validación del APK
- GitHub Actions #49940102600 terminó con conclusión `success`.
- Formato Dart, `flutter analyze`, `flutter test`, generación de plataforma Android, compilación release APK y subida del artefacto finalizaron correctamente.
- Artefacto `docentrack-android-apk` descargado: contiene `app-release.apk` de 48,421,762 bytes. El archivo fue reconocido como paquete Android y superó `unzip -t` sin errores.
- SHA-256 del APK: `e7cfcf68ff60492430b7bff74c718910be9ab336a4d14b99dd18eb8b71de3431`.
- No se ha realizado instalación ni prueba funcional en dispositivo/emulador.
- Posteriormente, PR #7 se marcó listo para revisión y se integró en `main`; véase la sección de integración de Iván.


## Revisión histórica de entregas — 2026-12-17 (supersedida por PR #8)
- Nelson publicó el PR #6 (`feat/nelson-catalogs`) y se revisaron su UI, modelos, validadores, formularios y pruebas.
- PR #6 no se fusionó directamente porque su rama divergía de `main`; el código del módulo fue incorporado y adaptado en la rama de integración final.
- PR #4 tampoco se fusionó directamente; su navegación y política de declaración explícita fueron integradas en PR #8.
- El estado actual y la integración efectiva se describen en la sección siguiente.


## Integración final de módulos — PR #8
- PR #8 integrado mediante squash en `main` el 2026-12-17.
- Commit de integración: `e739f929ed4ec22e1f0b82ed4393b5a95e64db76`.
- Incluye la restauración de navegación AppShell, el módulo de catálogos de Nelson, la política de declaración explícita y la composición de dependencias.
- `SqliteCatalogsStore` conecta el puerto de Nelson con `SubjectRepository`, `GroupRepository`, `ActivityTypeRepository` y `TeachingShiftRepository` de Iván.
- Dashboard y Calendario leen actividades desde `TeachingActivityRepository`; la app abre una única instancia de `AppDatabase` y refresca vencimientos al iniciar y al reanudar.
- `recordReportedOutcome` guarda el resultado explícito, estado y evento de historial dentro de una transacción. El vencimiento por sí solo continúa sin marcar `notExecuted`.
- CI #49972653710 terminó `success`: formato, análisis, pruebas, generación de plataforma Android, compilación APK release y subida del artefacto.
- Artefacto: `docentrack-android-apk`, ID `17078807967`, disponible hasta 2026-12-31. ZIP: 26,894,825 bytes; SHA-256 del ZIP `69d8eda8bb6e3119e37145ea90a7c183e422f811b627568bf5eab599fccd4b0e`.
- El APK no se ha instalado ni probado en dispositivo real/emulador.

- APK extraído del artefacto y verificado localmente: `DocenTrack.apk`, 56,959,870 bytes; `unzip -t` terminó sin errores. SHA-256: `ad902eed7296bd7074895fa9bf9bffaadf82ab5b5c9dfa5029f3189e849b3bba`.


## Estado posterior a la primera compilación integrada
- El APK del PR #8 fue descargado y extraído; el archivo `app-release.apk` contiene `AndroidManifest.xml`, `classes.dex`, recursos Flutter y bibliotecas nativas.
- Integridad ZIP: `unzip -t` sin errores. Tamaño APK: 56,959,870 bytes.
- SHA-256 APK: `ad902eed7296bd7074895fa9bf9bffaadf82ab5b5c9dfa5029f3189e849b3bba`.
- CI de `main` #49973422321, sobre `20c9685c8bdedd3c1ad4b36adfbce24d211b3299`, terminó `success`.
- La verificación de archivo no sustituye la instalación y prueba funcional en Android real/emulador.
- Pendiente de implementación: formulario de alta/edición de actividades, pantalla funcional de historial y captura de evidencia GPS/foto. Pendiente de validación: instalación, persistencia tras reinicio, permisos y compatibilidad mínima.


## Estado actualizado — 2026-12-17 (posterior a PR #9 y durante PR #10)
- PR #9 quedó integrado en main mediante squash: `3665c33cf1a056783c7c494c8a3102cdd2493a3d`.
- PR #9 añadió formulario de creación conectado a catálogos/SQLite y pantalla funcional de Historial.
- Workflow #50078073869 terminó `success`: formato, análisis, pruebas, generación Android, compilación release y subida del APK.
- APK de PR #9: 57,845,382 bytes; ZIP del artefacto íntegro; SHA-256 APK `076b283eaf34eac6770e9536b26a76cc38dfa5fa2405f72a21ef469df836e783`.
- PR #10 está abierto en `feat/activity-edit-evidence`: formulario de edición, captura GPS al confirmar ejecución y foto opcional persistida dentro del directorio privado de la app.
- En PR #10, la ubicación es obligatoria para una confirmación de ejecución porque el esquema de evidencia requiere latitud/longitud; la foto es opcional. La declaración explícita de no ejecución no requiere GPS.
- Pendiente de CI y revisión de PR #10; permisos y comportamiento de GPS/cámara deben validarse en Android real/emulador.
- La carpeta `android/` se genera temporalmente en CI. La instalación y prueba de persistencia tras cerrar/reabrir todavía no se han realizado.
- La compatibilidad mínima Android 8.0/API 26 sigue pendiente de verificación práctica.


## Cierre de PR #10 — 2026-12-17
- PR #10 integrado mediante squash en `main`: commit `9ddc828f9e8902666694bba06a22ed6b0834a928`.
- Se integraron edición de actividades, evidencia de ejecución (GPS obligatorio y fotografía opcional), estadísticas mensuales, exportación/importación JSON, recordatorios locales, cancelación con motivo e identidad visual Material 3.
- Se configuró identidad Android: icono adaptativo, nombre DocenTrack, pantalla inicial, permisos de ubicación/notificaciones y mínimo API 26 (Android 8.0).
- Corrección del script Android: inserción fiable de la dependencia de desugaring y ajuste de minSdk.
- CI del PR #10 #50091681309 terminó `success`: formato, análisis estático, pruebas Flutter, generación de plataforma, branding y APK release.
- Artefacto `docentrack-android-apk`, ID `17135270648`, ZIP de 28,521,832 bytes.
- APK extraído: 60,586,228 bytes. `file` lo reconoce como Android package; `unzip -t` sin errores.
- SHA-256 APK: `64ce2f557d3c537e1b15c15319579558fe13f3a2c2e7fea2a5caf535c6c06fd5`.
- CI de `main` tras el merge: run #50094078214, en cola al registrar esta nota.
- No se ha realizado instalación ni prueba funcional en dispositivo físico/emulador. Quedan por validar GPS, cámara, notificaciones, reinicio/persistencia y exportación/importación en Android.


## Corrección visual de Estadísticas (17-12-2026)
- Se corrigió el recorte vertical de las etiquetas de las seis tarjetas de indicadores.
- La cuadrícula usa una altura mínima explícita por tarjeta y el contenido ya no depende de `Spacer` para posicionar el texto.
- Las etiquetas pueden ocupar hasta dos líneas y se respeta el escalado de texto, evitando que «Registradas», «En plazo», «Fuera de plazo», «No ejecutadas», «Pendientes» y «Total ejecutadas» queden fuera de los límites.
- Cambio en `lib/features/statistics/statistics_page.dart`; pendiente validar el APK corregido en dispositivo Android real.


## Auditoría estática y correcciones — PR #11 (2026-12-20)
- Rama `fix/ivan-auditoria-pr7` (base `2d35bc9`), PR #11 abierto contra `main`; no integrado todavía. `mergeable=true`.
- Persistencia (propiedad de Iván): `recordConfirmation` rechaza con `StateError` actividades con evidencia previa, canceladas o con estado definitivo, sin duplicar evidencias ni sobrescribir cierres.
- Formulario de actividad y evidencia: editar conserva `plannedEnd`; los fallos de notificaciones posteriores a la escritura ya no reportan el guardado como fallido; los errores `StateError` se capturan; se limpia la foto copiada si la confirmación falla.
- Calendario (propiedad de Jorge): el diálogo de motivo de cancelación es `StatefulWidget` dueño de su controlador; cancelar o declarar «no ejecutada» cancela los recordatorios locales pendientes.
- Copias JSON: `importJson` cuenta solo filas insertadas de verdad (`runUpdate`/`changes()`), no las ignoradas por duplicado, y elimina la foto restaurada de una fila ignorada.
- Validación: CI #161 falló en pruebas por dos pruebas nuevas (corregidas en `df268f9` y `0952496`). CI #162 terminó `success` sobre `0952496`: formato (48 archivos, 0 cambios), `flutter analyze --no-fatal-infos` (66 avisos informativos, 0 errores), `flutter test` (72 pruebas aprobadas), generación Android, APK release y artefacto.
- Limitación: sin SDK de Flutter local; la verificación es exclusivamente la de GitHub Actions. No se instaló ni probó el APK en dispositivo/emulador.
- Revisión pendiente: los cambios en `lib/features/activity/**`, `lib/features/data_transfer/**` (coordinación de Carlos) y `lib/features/schedule/**` (Jorge) están en la rama de Iván y requieren aprobación de sus dueños antes de integrar.
- Próximo paso: revisión de dueños y fusión de PR #11; después, descargar el APK release y validar en Android real/emulador.
