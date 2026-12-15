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
- CI posterior completó correctamente formato, análisis y pruebas.
- PR #2 integrado mediante squash en main: 6672c087995ef9035ee828dd9860196ece6658fe.
- No se afirma prueba en dispositivo.

## 2026-12-15 | Sesión 5 | Build Android en CI (Carlos)
- Rama: feat/carlos-android-ci-build.
- Workflow genera la plataforma Android temporalmente en el runner, compila APK release y publica artefacto docentrack-android-apk durante 14 días.
- CI run 49647295008 completado con éxito en todos los pasos, incluyendo build release y upload artifact.
- Artefacto disponible: 20,679,306 bytes; expiración 2026-12-29 21:09 UTC.
- PR #3 integrado mediante squash en main: 9c42257e87b3e5c86a5cd5351ca9c267fb9cd28c.
- Se actualizaron por fast-forward las ramas de Iván, Jorge y Nelson.
- La carpeta android/ sigue generándose temporalmente en CI, no está versionada en el repositorio.

## 2026-12-15 | Sesión 6 | Política de declaración posterior (Carlos)
- Rama: feat/carlos-outcome-policy.
- Se añade API pura para clasificar el resultado declarado por el profesor.
- Si declara que no se ejecutó, se marca No ejecutada por decisión explícita, no por vencimiento automático.
- Si declara que se ejecutó, la clasificación en plazo/fuera de plazo usa reportedAt, la hora real de registro.
- Añadidas pruebas unitarias para ambos resultados y para declaración en plazo.
- CI pendiente.
