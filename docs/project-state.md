# Estado actual del proyecto DocenTrack

> Documento de continuidad. Distinguir trabajo realizado de trabajo planificado.

## Última actualización
2026-12-15

## Identidad y decisiones
- Aplicación: DocenTrack.
- Repositorio: https://github.com/charliebeat03/asistente-cumplimiento-docente
- Rama principal: main.
- Flutter + Dart, Android, offline-first.
- SQLite local; Drift pendiente de validación e implementación.
- Notificaciones locales; GPS al confirmar; foto opcional.
- Turnos configurables y sin backend obligatorio.
- El vencimiento sin confirmación produce awaitingOnTimeConfirmation / «Sin confirmar en plazo», nunca «No ejecutada».
- Una declaración posterior de que no se ejecutó puede marcar «No ejecutada»; una declaración de ejecución se clasifica por la hora real de registro.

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
- PR #3 integrado mediante squash. Commit: 9c42257e87b3e5c86a5cd5351ca9c267fb9cd28c.
- PR #3 amplió CI para generar Android, compilar APK release y publicar artefacto.
- Ejecución CI 49647295008 completada correctamente: formato, análisis, pruebas, scaffold Android, APK release y subida de artefacto.
- Artefacto docentrack-android-apk disponible, 20,679,306 bytes, expira 2026-12-29 21:09 UTC.
- No se ha confirmado instalación/prueba en dispositivo real o emulador.
- Ramas de Iván, Jorge y Nelson actualizadas por fast-forward al main de PR #3 el 2026-12-15.

## Trabajo en curso en feat/carlos-outcome-policy
- Se amplía la política de dominio para clasificar la declaración posterior del profesor: no ejecutada o ejecutada y notificada dentro/fuera de plazo.
- Pruebas nuevas escritas; pendientes de CI.

## Validación conocida
- PR #2: GitHub Actions completó correctamente formato, análisis y flutter test.
- PR #3: GitHub Actions completó correctamente formato, análisis, flutter test, generación temporal de Android y build release APK.
- No se ha ejecutado Flutter localmente en el entorno de edición.
- Compatibilidad mínima Android API 26 continúa siendo objetivo preliminar, pendiente de confirmar con pruebas en dispositivos.
- El APK es un artefacto de CI, no una prueba de instalación ni de funcionamiento en dispositivo.

## Inicio de trabajo autorizado
- Iván: persistencia en lib/core/database y lib/data; validar contratos y Drift.
- Jorge: dashboard/calendario en lib/features/dashboard y lib/features/schedule; fixtures iniciales permitidos.
- Nelson: formularios y validaciones en lib/features/catalogs; fixtures iniciales permitidos.
- Cada uno trabaja en su rama y abre PR. No editar main directamente.

## Próximos pasos de Carlos
1. Integrar la clasificación explícita del resultado declarado por el profesor.
2. Decidir si incorporar de forma persistente la carpeta Android al repositorio.
3. Revisar contratos y avances de Iván antes de conectar módulos.
4. Coordinar composición de dependencias y módulos transversales.
5. Sustituir placeholders por pantallas reales después de integrar los PR.
6. Descargar e instalar el APK en un dispositivo Android para pruebas reales.

## Riesgos y decisiones pendientes
- Confirmar versiones Flutter/Dart y dependencias.
- Confirmar versión mínima Android mediante pruebas.
- Iván debe validar contratos definitivos y estrategia de migraciones.
- Definir UX cuando GPS no esté disponible o se deniegue permiso.
- Definir transferencia offline entre profesores.
