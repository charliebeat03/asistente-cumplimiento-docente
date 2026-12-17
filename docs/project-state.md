# Estado actual del proyecto DocenTrack

> Documento de continuidad. Distinguir trabajo realizado de trabajo planificado.

## Última actualización
2026-12-17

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
- Navegación raíz Material 3: Inicio, Calendario, Catálogos e Historial.
- AppShell desacoplado mediante páginas inyectadas, IndexedStack y placeholders explícitos.
- Pruebas de widgets de navegación.
- PR #1 integrado mediante squash.
- PR #2 integrado mediante squash. Commit: 6672c087995ef9035ee828dd9860196ece6658fe.
- CI de PR #2 completó correctamente formato, análisis y pruebas.
- PR #5 (Jorge) y PR #7 (Iván) integrados mediante squash.

## Build Android
- GitHub Actions genera temporalmente la plataforma Android, compila el APK release y publica el artefacto `docentrack-android-apk`.
- La carpeta `android/` no se incorpora todavía al repositorio mediante el workflow actual.

## Validación conocida
- PR #2: GitHub Actions completó correctamente formato, análisis y flutter test.
- El PR #7 completó formato, análisis, pruebas y compilación APK en CI sobre el commit de código `2e420c6` (run #49940102600). Una ejecución posterior falló únicamente en Gradle por HTTP 429 de Maven Central; se reintentó y la integración tiene una nueva ejecución CI en curso.
- El APK se verificó como paquete Android y ZIP íntegro, pero no se ha instalado ni probado en dispositivo/emulador.
- No se ha ejecutado Flutter localmente en el entorno de edición.
- La compatibilidad mínima Android API 26 continúa siendo objetivo preliminar, pendiente de confirmar con el scaffold y pruebas reales.

## Entregas del equipo
- Iván: capa base SQLite/Drift integrada (PR #7).
- Jorge: dashboard y calendario integrados (PR #5), todavía con fixtures.
- Nelson: módulo de catálogos en revisión en PR #6, todavía con `InMemoryCatalogsStore`.
- Cada integrante trabaja en su rama y entrega mediante PR; no editar `main` directamente.

## Próximos pasos de Carlos
1. Integrar el PR #6 de Nelson tras revisión y conectar `CatalogsStore` con los repositorios reales.
2. Componer una única instancia de `AppDatabase` y los repositorios en `lib/app`.
3. Conectar Dashboard y Calendario a `TeachingActivityRepository`.
4. Invocar `refreshExpiredUnconfirmed` al iniciar/reanudar la app.
5. Persistir la declaración explícita del resultado (ejecutada/no ejecutada) con historial.
6. Instalar el APK y probar el flujo completo en un dispositivo/emulador Android.

## Riesgos y decisiones pendientes
- Confirmar versiones Flutter/Dart y dependencias.
- Confirmar versión mínima Android mediante pruebas.
- Diseñar y probar futuras migraciones SQLite; el esquema actual es v1.
- La capa de persistencia aún no está conectada a la composición raíz ni a las pantallas.
- Definir UX cuando GPS no esté disponible o se deniegue permiso.
- Definir transferencia offline entre profesores.


## Integración de Iván — PR #7
- PR #7 integrado mediante squash en `main` el 2026-12-17.
- Commit de integración: `f4390e312f0989bf661e7e8646c4c119fceb4b1b`.
- Incluye SQLite/Drift, esquema v1, modelos de dominio, repositorios de catálogos y actividades, transacciones, evidencias, historial y pruebas.
- La capa se encuentra integrada como código, pero todavía no está conectada a la navegación ni a las pantallas.
- El PR se marcó listo para revisión antes de integrarlo.


## 2026-12-17 | Cierre de validación del APK
- GitHub Actions #49940102600 terminó con conclusión `success`.
- Formato Dart, `flutter analyze`, `flutter test`, generación de plataforma Android, compilación release APK y subida del artefacto finalizaron correctamente.
- Artefacto `docentrack-android-apk` descargado: contiene `app-release.apk` de 48,421,762 bytes. El archivo fue reconocido como paquete Android y superó `unzip -t` sin errores.
- SHA-256 del APK: `e7cfcf68ff60492430b7bff74c718910be9ab336a4d14b99dd18eb8b71de3431`.
- No se ha realizado instalación ni prueba funcional en dispositivo/emulador.
- Posteriormente, PR #7 se marcó listo para revisión y se integró en `main`; véase la sección de integración de Iván.
