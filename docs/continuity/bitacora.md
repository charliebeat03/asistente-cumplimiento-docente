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
