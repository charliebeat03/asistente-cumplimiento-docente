# Estado actual del proyecto DocenTrack

> Documento de continuidad. Distinguir trabajo realizado de trabajo planificado.

## Última actualización
2026-12-12

## Identidad
- Aplicación: DocenTrack.
- Repositorio: https://github.com/charliebeat03/asistente-cumplimiento-docente
- Rama principal: main.
- Objetivo: aplicación Android offline-first para planificar afectaciones y confirmar ejecución dentro de tres horas, con GPS y foto opcional.

## Decisiones vigentes
- Flutter + Dart, Android.
- SQLite local y Drift como capa de acceso seleccionada/propuesta.
- Funciones esenciales sin Internet.
- Notificaciones locales.
- GPS al confirmar; foto opcional.
- Turnos configurables.
- Sin backend obligatorio.
- El vencimiento sin confirmación produce awaitingOnTimeConfirmation / «Sin confirmar en plazo», nunca «No ejecutada».

## Hecho en GitHub
- Documentación funcional, técnica y académica.
- Sistema multiagente, siete skills, prompt general y asignaciones.
- Rama feat/carlos-foundation creada desde el último main verificado.
- Base Flutter inicial: pubspec, análisis, .gitignore, main, tema y app root.
- Regla de dominio de tres horas y pruebas unitarias iniciales.
- Propuesta de contratos de persistencia para revisión de Iván.
- Guía de estructura y arranque independiente para los módulos.

## No verificado todavía
- Flutter/Dart no están instalados en el entorno de edición usado.
- No se ejecutó flutter pub get, dart format, flutter analyze ni flutter test.
- No se ha generado APK ni probado en Android.
- La plataforma Android debe generarse con Flutter CLI en un entorno Flutter.
- Versiones definitivas de SDK y dependencias pendientes de validar.

## Próximos pasos
1. Revisar e integrar la base de Carlos.
2. Iván revisa contratos y publica modelo/repositorios definitivos.
3. Jorge y Nelson comienzan con fixtures/validaciones y conectan APIs al confirmarse.
4. Generar plataforma Android mediante Flutter CLI y fijar versiones reales.
5. Integrar navegación y dependencias.
6. Implementar servicios Android, historial y estadísticas.
7. Ejecutar análisis, pruebas, build e instalación en dispositivo.

## Riesgos
- Confirmar versiones Flutter/Dart y dependencias.
- Confirmar versión mínima Android mediante pruebas.
- Iván debe validar contratos definitivos.
- Definir UX cuando GPS no esté disponible o se deniegue permiso.
- Definir transferencia offline entre profesores.
