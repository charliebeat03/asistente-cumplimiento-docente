# Estado actual del proyecto DocenTrack

> Documento de continuidad. Actualizar al finalizar cada sesión de trabajo. Distinguir siempre trabajo realizado de trabajo planificado.

## Última actualización
2026-12-12

## Identidad y objetivo
- Aplicación: DocenTrack.
- Repositorio: https://github.com/charliebeat03/asistente-cumplimiento-docente
- Rama principal: `main`.
- Objetivo: aplicación Android offline-first para planificar afectaciones docentes y confirmar su ejecución dentro de tres horas desde el inicio, con GPS y fotografía opcional.

## Equipo y asignaciones
Consultar `docs/teamwork/asignaciones.md`. Carlos lidera e integra; Iván trabaja persistencia; Jorge UI/calendario; Nelson catálogos guiados.

## Decisiones vigentes
- Flutter + Dart, Android.
- SQLite local y Drift como capa de acceso seleccionada/propuesta.
- Funciones esenciales sin Internet.
- Notificaciones locales.
- GPS al confirmar; foto opcional.
- Turnos configurables.
- Sin backend obligatorio.
- Si vence el plazo sin confirmación: SIN_CONFIRMAR_EN_PLAZO, no NO_EJECUTADA.

## Hecho y verificado
- Repositorio público verificado y rama main identificada.
- Iteración 1: README, requisitos, arquitectura, modelo de datos, organización, plan de iteraciones, decisiones y changelog publicados.
- Iteración 2 documental: sistema de agentes, skills, asignaciones, guía de contribución, prompt de equipo y sistema de continuidad añadidos.
- La estructura de código Flutter todavía no está implementada.
- No hay APK ni pruebas de ejecución Android verificadas.

## Completado en la sesión actual
- Sistema multiagente publicado en main: AGENTS.md y guía de coordinación.
- Siete skills especializadas publicadas en .agents/skills/.
- Matriz de asignaciones y límites de carpetas publicada.
- Prompt general para los cuatro integrantes publicado.
- README, organización, plan, decisiones y changelog enlazados con el flujo multiagente.
- Árbol recursivo de GitHub consultado después de los commits y confirma la presencia de los archivos.

## En curso
- Preparación de la primera implementación Flutter y contratos de datos.

## Próximos pasos
1. Carlos revisa y acepta la guía de agentes y las asignaciones.
2. Inicializar proyecto Flutter y fijar versión de SDK/dependencias.
3. Acordar con Iván los contratos de modelos/repositorios antes de que Jorge y Nelson dependan de ellos.
4. Crear estructura base y navegación mínima.
5. Implementar persistencia local y luego integrar catálogos/calendario.
6. Incorporar servicios Android, historial, estadísticas e intercambio.
7. Ejecutar pruebas y generar APK instalable.

## Riesgos y decisiones pendientes
- Confirmar versiones Flutter/Dart y dependencias.
- Confirmar versión mínima Android mediante compatibilidad real.
- Definir contrato definitivo de repositorios y estados.
- Definir comportamiento UX si el GPS no está disponible o el permiso se deniega.
- Definir estrategia de transferencia offline entre profesores.
- No se han confirmado los nombres completos de Iván David, Jorge Alejandro y Nelson Guillermo.

## Protocolo para retomar en un chat nuevo
1. Abrir el repositorio y leer `AGENTS.md`.
2. Leer este documento y la bitácora.
3. Consultar los últimos commits y el estado real de las ramas.
4. Identificar integrante y skill asignada.
5. Continuar desde el primer pendiente no completado, sin repetir tareas ya verificadas.
6. Antes de terminar, actualizar este documento y la bitácora.

## Registro de verificación
- Documentos iniciales comprobados mediante lectura desde GitHub.
- Los archivos de agentes se publican en la iteración actual; comprobarlos después de cada actualización.
