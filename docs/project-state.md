# Estado actual del proyecto DocenTrack

> Documento de continuidad. Distinguir trabajo realizado de trabajo planificado.

## Última actualización
2026-12-16

## Identidad y decisiones
- Aplicación: DocenTrack.
- Repositorio: https://github.com/charliebeat03/asistente-cumplimiento-docente
- Rama principal: main.
- Flutter + Dart, Android, offline-first.
- SQLite local; Drift pendiente de validación e implementación.
- Notificaciones locales; GPS al confirmar; foto opcional.
- Turnos configurables y sin backend obligatorio.
- El vencimiento sin confirmación produce awaitingOnTimeConfirmation / «Sin confirmar en plazo», nunca «No ejecutada».

## Hecho e integrado en main
- Documentación funcional, técnica y académica.
- Sistema multiagente, siete skills, prompt general y asignaciones.
- Base Flutter inicial: pubspec, análisis estático, .gitignore, main y tema.
- Estados y política central del plazo de tres horas, con pruebas unitarias.
- Propuesta de contratos de persistencia para revisión de Iván.
- Workflow GitHub Actions para formato, análisis y pruebas.
- Navegación raíz Material 3: Inicio, Calendario, Catálogos e Historial.
- AppShell desacoplado mediante páginas inyectadas, IndexedStack y placeholders explícitos.
- Pruebas de widgets de navegación.
- PR #1 integrado mediante squash.
- PR #2 integrado mediante squash. Commit: 6672c087995ef9035ee828dd9860196ece6658fe.
- CI de PR #2 completó correctamente formato, análisis y pruebas.
- Ramas de Iván, Jorge y Nelson actualizadas por fast-forward al nuevo main el 2026-12-15.

## Trabajo en curso en feat/carlos-android-ci-build
- Extensión del workflow para generar temporalmente la plataforma Android en el runner.
- Compilación release APK y publicación como artefacto descargable de GitHub Actions.
- La generación Android es temporal en CI; no crea todavía la carpeta android/ en el repositorio.
- Validación de build y artefacto pendiente de la ejecución CI de esta PR.

## En revisión: PR #6 (feat/nelson-catalogs)
- Módulo de catálogos: pantalla con cuatro pestañas, formularios y validaciones.
- Puerto `CatalogsStore` y fuente temporal `InMemoryCatalogsStore` (fixtures permitidos) en `lib/features/catalogs`.
- Interfaz cerrada: carga/error con reintento, confirmación al desactivar y menús accesibles.
- 31 pruebas del módulo (14 validadores, 6 store, 11 widgets); 39 en total del repositorio.
- PR #6 abierto para revisión de Carlos: https://github.com/charliebeat03/asistente-cumplimiento-docente/pull/6
- CI verificada en el runner con Flutter 3.50.3: `dart format` correcto, `flutter analyze` correcto, 39 pruebas en verde, scaffold Android generado y APK release compilado y publicado como artefacto `docentrack-android-apk` (run 49754817182).
- Contrato definitivo de Iván aún no disponible; integración real bloqueada hasta acordarlo.
- Observación para el líder: la navegación raíz no está presente en el código actual (ver bitácora 2026-12-16). No se modificó porque pertenece a `lib/app`.
- Regla de formato del repositorio: con `sdk: ">=3.3.0 <4.0.0"` el formateador usa el estilo *short*; no aplicar reindentados del estilo *tall*.

## Validación conocida
- PR #2: GitHub Actions completó correctamente formato, análisis y flutter test.
- No hay todavía build APK confirmado ni prueba en dispositivo.
- No se ha ejecutado Flutter localmente en el entorno de edición.
- La compatibilidad mínima Android API 26 continúa siendo objetivo preliminar, pendiente de confirmar con el scaffold y pruebas reales.

## Inicio de trabajo autorizado
- Iván: persistencia en lib/core/database y lib/data; validar contratos y Drift.
- Jorge: dashboard/calendario en lib/features/dashboard y lib/features/schedule; fixtures iniciales permitidos.
- Nelson: formularios y validaciones en lib/features/catalogs; fixtures iniciales permitidos.
- Cada uno trabaja en su rama y abre PR. No editar main directamente.

## Próximos pasos de Carlos
1. Validar el workflow de APK y descargar el artefacto si el build pasa.
2. Decidir cómo incorporar de forma persistente la carpeta Android al repositorio.
3. Revisar contratos y avances de Iván antes de conectar módulos.
4. Coordinar composición de dependencias y módulos transversales.
5. Sustituir placeholders por las pantallas reales después de integrar sus PR.
6. Probar instalación y comportamiento en emulador o dispositivo Android.

## Riesgos y decisiones pendientes
- Confirmar versiones Flutter/Dart y dependencias.
- Confirmar versión mínima Android mediante pruebas.
- Iván debe validar contratos definitivos y estrategia de migraciones.
- Definir UX cuando GPS no esté disponible o se deniegue permiso.
- Definir transferencia offline entre profesores.
