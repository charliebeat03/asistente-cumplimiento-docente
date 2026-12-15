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
- PR #1 integrado mediante squash.
- PR #2 integró navegación raíz Material 3 con Inicio, Calendario, Catálogos e Historial y pruebas.
- PR #3 integrado mediante squash. Commit: 9c42257e87b3e5c86a5cd5351ca9c267fb9cd28c.
- PR #3 amplió CI para generar Android, compilar APK release y publicar artefacto.
- Ejecución CI 49647295008 completada correctamente: formato, análisis, pruebas, scaffold Android, APK release y subida de artefacto.
- Artefacto docentrack-android-apk disponible, 20,679,306 bytes, expira 2026-12-29 21:09 UTC.
- No se ha confirmado instalación/prueba en dispositivo real o emulador.
- Hallazgo posterior: el árbol de PR #3 eliminó accidentalmente del main los archivos de navegación del PR #2. El PR #4 restaura app.dart, AppShell, destinos, placeholders, documentación y pruebas.
- La restauración de navegación y la nueva política de declaración están pendientes de integración del PR #4.
- Ramas de Iván, Jorge y Nelson se encuentran alineadas con main anterior al PR #4.

## Trabajo en curso en feat/carlos-outcome-policy
- Añade ConfirmationPolicy.classifyReportedOutcome.
- Si el profesor declara que no se ejecutó, clasifica notExecuted por declaración explícita.
- Si declara que sí se ejecutó, usa la hora real del registro para determinar si la notificación fue en plazo o tardía.
- Restaura los archivos de navegación eliminados accidentalmente por PR #3.
- Incluye pruebas unitarias de la política y widgets de navegación.
- CI pendiente de nueva ejecución tras restaurar navegación.

## Validación conocida
- PR #2: GitHub Actions completó correctamente formato, análisis y flutter test.
- PR #3: GitHub Actions completó correctamente formato, análisis, flutter test, generación temporal de Android y build release APK.
- Un workflow de push a main (run 49648329521) falló solo en Gradle por HTTP 429 Too Many Requests al descargar dependencias Maven; formato, análisis y pruebas pasaron. El artefacto de PR #3 sí se generó.
- No se ha ejecutado Flutter localmente en el entorno de edición.
- Compatibilidad mínima Android API 26 continúa siendo objetivo preliminar, pendiente de confirmar con pruebas en dispositivos.
- El APK es un artefacto de CI, no una prueba de instalación ni de funcionamiento en dispositivo.

## Inicio de trabajo autorizado
- Iván: persistencia en lib/core/database y lib/data; validar contratos y Drift.
- Jorge: dashboard/calendario en lib/features/dashboard y lib/features/schedule; fixtures iniciales permitidos.
- Nelson: formularios y validaciones en lib/features/catalogs; fixtures iniciales permitidos.
- Cada uno trabaja en su rama y abre PR. No editar main directamente.

## Próximos pasos de Carlos
1. Integrar PR #4 tras validar CI y revisar que la navegación quede preservada.
2. Decidir si incorporar de forma persistente la carpeta Android al repositorio.
3. Revisar contratos y avances de Iván antes de conectar módulos.
4. Coordinar composición de dependencias y módulos transversales.
5. Sustituir placeholders por las pantallas reales después de integrar los PR.
6. Descargar e instalar el APK en un dispositivo Android para pruebas reales.

## Riesgos y decisiones pendientes
- Confirmar versiones Flutter/Dart y dependencias.
- Confirmar versión mínima Android mediante pruebas.
- Iván debe validar contratos definitivos y estrategia de migraciones.
- Definir UX cuando GPS no esté disponible o se deniegue permiso.
- Definir transferencia offline entre profesores.
