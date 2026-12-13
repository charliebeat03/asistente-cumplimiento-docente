# Estado actual del proyecto DocenTrack

> Documento de continuidad. Distinguir trabajo realizado de trabajo planificado.

## Última actualización
2026-12-13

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
- Workflow GitHub Actions agregado.
- PR #1 integrado mediante squash.
- Ramas iniciales de trabajo para Iván, Jorge y Nelson.

## Trabajo en curso en feat/carlos-app-shell
- Navegación raíz Material 3 con Inicio, Calendario, Catálogos e Historial.
- Composición por widgets inyectados para no acoplar la raíz a las features.
- Placeholders explícitos hasta integrar los módulos de cada compañero.
- Pruebas de widgets para destino inicial, navegación y destino inicial configurable.
- Ajuste del CI: Flutter fijado a 3.50.3 y análisis con información no fatal.

## Validación conocida
- GitHub Actions pudo instalar Flutter 3.50.3, resolver dependencias y pasar formato.
- El análisis estático falló por dos avisos informativos deprecados en los imports Material de lib/app/app.dart y lib/app/app_theme.dart. El paso de pruebas se omitió por ese fallo.
- Se ajustó el workflow para que los avisos informativos no detengan el pipeline. El cambio está en la rama de trabajo y debe verificarse en CI.
- No hay todavía APK ni prueba en dispositivo.
- No se ha ejecutado Flutter localmente en el entorno de edición.

## Inicio de trabajo autorizado
- Iván: revisar contratos y comenzar persistencia en lib/core/database y lib/data.
- Jorge: dashboard/calendario en lib/features/dashboard y lib/features/schedule; fixtures iniciales permitidos.
- Nelson: formularios y validaciones de catálogos en lib/features/catalogs; fixtures iniciales permitidos.
- Cada uno dispone de rama de trabajo desde main. No modificar archivos compartidos ni trabajar directamente en main.

## Próximos pasos de Carlos
1. Integrar esta navegación después de revisar CI y pruebas.
2. Generar la plataforma Android con Flutter CLI cuando haya entorno SDK.
3. Sustituir placeholders por las pantallas reales de los módulos integrados.
4. Implementar composición de dependencias, notificaciones, ubicación, evidencia, historial y estadísticas.
5. Revisar PR y ejecutar validación global.

## Riesgos y decisiones pendientes
- La nueva versión de Flutter emite avisos de deprecación sobre imports Material; se debe decidir migración de SDK/imports sin sacrificar compatibilidad.
- Confirmar versiones Flutter/Dart y dependencias.
- Confirmar versión mínima Android mediante pruebas.
- Iván debe validar contratos definitivos.
- Definir UX cuando GPS no esté disponible o se deniegue permiso.
- Definir transferencia offline entre profesores.
