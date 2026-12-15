# Compilación Android y APK de pruebas

## Objetivo
Permitir que el equipo obtenga un APK instalable desde GitHub Actions sin exigir que todos tengan Flutter/Android SDK configurados localmente.

## Flujo del CI
1. Instala Flutter 3.50.3.
2. Resuelve dependencias.
3. Ejecuta formato, análisis y pruebas.
4. Genera la plataforma Android dentro del runner con `flutter create --platforms=android --org com.docentrack --project-name docentrack --no-pub .`.
5. Compila con `flutter build apk --release`.
6. Publica `build/app/outputs/flutter-apk/app-release.apk` como artefacto `docentrack-android-apk` durante 14 días.

## Limitación actual
La carpeta `android/` se genera en el entorno efímero de GitHub Actions. No queda guardada en el repositorio. El APK sirve para instalar y probar, pero no sustituye la incorporación del scaffold Android al código fuente.

## Incorporación persistente pendiente
Después de validar el primer build, se decidirá si:
- se genera y revisa la carpeta Android con Flutter CLI y se integra en una PR; o
- se mantiene generación en CI y se documenta el comando para que cada entorno regenere la plataforma.

No cambiar el applicationId ni los valores Gradle sin registrar la decisión.

## Descarga del APK
Cuando el workflow termine correctamente:
1. Abrir la ejecución de GitHub Actions asociada al PR o commit.
2. Ir a Artifacts.
3. Descargar `docentrack-android-apk`.
4. Extraer el APK e instalarlo en Android habilitando la instalación desde esa fuente cuando el sistema lo solicite.

El artefacto expira a los 14 días y debe descargarse antes.
