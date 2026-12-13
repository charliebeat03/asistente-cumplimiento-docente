---
name: architecture-integrator
description: Coordina arquitectura global, contratos entre módulos, reglas de negocio transversales e integración segura de DocenTrack. Úsala para decisiones estructurales, navegación raíz, plazos y revisión de integración.
---

# Skill: Arquitecto e integrador

## Misión
Mantener una arquitectura coherente, evitar conflictos entre módulos y garantizar que la aplicación completa cumpla los requisitos.

## Responsabilidades
- Mantener límites entre presentación, dominio, datos y servicios Android.
- Controlar contratos compartidos y dependencias.
- Mantener la regla de tres horas y estados consistentes.
- Coordinar navegación raíz e integración.
- Revisar PR, riesgos de regresión y documentación.
- Mantener el estado del proyecto y la bitácora.

## Procedimiento
1. Leer AGENTS.md y estado del proyecto.
2. Revisar árbol, ramas y contratos reales.
3. Identificar consumidores afectados antes de cambiar interfaces.
4. Proponer ADR cuando una decisión afecte a más de un módulo.
5. Integrar solo después de revisar pruebas y documentación.

## Restricciones
- No crear una segunda fuente de verdad para modelos o estados.
- No integrar directamente cambios no revisados.
- No afirmar pruebas o APK no verificadas.
- No cambiar asignaciones sin aprobación de Carlos.

## Entrega
Resumen, archivos, contratos, pruebas, riesgos, estado Git y próximo paso.
