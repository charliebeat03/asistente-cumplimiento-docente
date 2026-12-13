# Estado actual del proyecto DocenTrack

> Documento de continuidad. Distinguir trabajo realizado de trabajo planificado.

## Última actualización
2026-12-12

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
- Base Flutter inicial: pubspec, análisis estático, .gitignore, main, tema y app root.
- Estados y política central del plazo de tres horas.
- Pruebas unitarias iniciales escritas para límite, tardanza y vencimiento.
- Propuesta de contratos de persistencia para revisión de Iván.
- Estructura modular y guía de inicio independiente para Iván, Jorge y Nelson.
- PR #1 integrado mediante squash. Commit: 07d1ad35eb5d9848f5b0218853f4214d9be428ba.
- Workflow GitHub Actions agregado: formato, análisis y pruebas.
- Ramas de trabajo creadas desde main: feat/ivan-persistence, feat/jorge-ui-calendar y feat/nelson-catalogs.

## No verificado todavía
- Flutter/Dart no están instalados en el entorno de edición usado.
- No se ejecutó flutter pub get, dart format, flutter analyze ni flutter test localmente.
- No se ha generado APK ni probado en Android.
- La plataforma Android debe generarse con Flutter CLI en un entorno Flutter.
- El workflow CI todavía no tiene una ejecución verificada.
- Versiones definitivas de SDK y dependencias pendientes de validar.

## Inicio de trabajo autorizado
- Iván: revisar contratos y comenzar persistencia en lib/core/database y lib/data.
- Jorge: dashboard/calendario en lib/features/dashboard y lib/features/schedule; fixtures iniciales permitidos.
- Nelson: formularios y validaciones de catálogos en lib/features/catalogs; fixtures iniciales permitidos.
- Cada uno dispone de una rama de trabajo desde main. No modificar archivos compartidos ni trabajar directamente en main.

## Próximos pasos de Carlos
1. Revisar respuesta de Iván y aprobar contratos definitivos.
2. Generar la plataforma Android con Flutter CLI cuando haya entorno SDK.
3. Implementar navegación y composición de dependencias.
4. Coordinar notificaciones, ubicación, evidencia, historial y estadísticas.
5. Revisar PR y ejecutar validación global cuando los módulos estén listos.

## Riesgos y decisiones pendientes
- Confirmar versiones Flutter/Dart y dependencias.
- Confirmar versión mínima Android mediante pruebas.
- Iván debe validar contratos definitivos.
- Definir UX cuando GPS no esté disponible o se deniegue permiso.
- Definir transferencia offline entre profesores.
